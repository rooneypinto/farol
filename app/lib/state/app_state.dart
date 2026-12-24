import 'dart:async';

import 'package:url_launcher/url_launcher.dart';

import '../core/material.dart';
import '../data/preferences_store.dart';
import '../domain/briefing_rank.dart';
import '../domain/briefing_repository.dart';
import '../domain/models.dart';
import '../domain/user_preferences.dart';
import '../domain/weather.dart';
import '../l10n/farol_strings.dart';
import '../services/speech_service.dart';
import '../services/weather_service.dart';

/// Application state and use cases.
///
/// Deliberately kept small: the UI listens to this object, and all ranking,
/// persistence and speech calls go through it.
class FarolAppState extends ChangeNotifier {
  FarolAppState({
    required this.repository,
    required this.store,
    required this.speech,
    this.weather,
  }) {
    speech.onComplete = _handleSpeechComplete;
  }

  static const String briefingVoiceId = 'daily-briefing';

  final BriefingRepository repository;
  final PreferencesStore store;
  final SpeechService speech;

  /// Optional in tests; the production composition enables Open-Meteo.
  final WeatherService? weather;

  UserPreferences preferences = UserPreferences.defaults();
  List<Story> allStories = const [];
  bool isDemoMode = true;
  bool isLoading = true;
  bool isSwitchingLanguage = false;
  bool isLoadingVoices = false;
  String? errorMessage;
  List<SpeechVoice> availableVoices = const [];
  WeatherReport? weatherReport;
  bool isLoadingWeather = false;
  bool weatherFailed = false;
  int _weatherRequest = 0;

  bool get weatherEnabled => weather != null;

  /// Story id (or [briefingVoiceId]) currently being read aloud.
  String? speakingId;
  bool speechPaused = false;

  bool _initialized = false;
  bool _disposed = false;

  /// A calm briefing: the feed is capped even if the API returns more.
  static const int maxBriefingStories = 20;

  /// Explicit preference, or the device language when it is one of the six
  /// supported languages; otherwise European Portuguese.
  String get languageCode {
    final explicit = preferences.languageCode;
    if (explicit != null && FarolStrings.supportedCodes.contains(explicit)) {
      return explicit;
    }
    final system = WidgetsBinding
        .instance
        .platformDispatcher
        .locale
        .languageCode
        .toLowerCase();
    return FarolStrings.supportedCodes.contains(system) ? system : 'pt';
  }

  String _errorText(Object error) {
    return FarolStrings(
      languageCode,
    ).t('error_load_message', {'error': '$error'});
  }

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    try {
      preferences = await store.load();
      final snapshot = await repository.fetchToday(languageCode);
      allStories = snapshot.stories;
      isDemoMode = snapshot.isDemo;
      errorMessage = null;
    } catch (error) {
      errorMessage = _errorText(error);
    } finally {
      isLoading = false;
      _notify();
    }
    await Future.wait([_loadVoices(), _loadWeather()]);
  }

  Future<void> retry() async {
    isLoading = true;
    errorMessage = null;
    _notify();
    try {
      final snapshot = await repository.fetchToday(languageCode);
      allStories = snapshot.stories;
      isDemoMode = snapshot.isDemo;
      errorMessage = null;
    } catch (error) {
      errorMessage = _errorText(error);
    } finally {
      isLoading = false;
      _notify();
    }
  }

  /// Stories allowed by the current preferences, ranked for today.
  List<Story> get stories => BriefingRank.rank(
    allStories,
    preferences,
  ).take(maxBriefingStories).toList();

  /// Sum of the estimated reading times of the visible briefing.
  int get totalReadingMinutes =>
      stories.fold<int>(0, (total, story) => total + story.readingMinutes);

  /// Distinct sources available in the demo feed, sorted by name.
  List<NewsSource> get sources {
    final byId = <String, NewsSource>{};
    for (final story in allStories) {
      byId[story.source.id] = story.source;
    }
    final list = byId.values.toList()..sort((a, b) => a.name.compareTo(b.name));
    return list;
  }

  bool get isReadingBriefing => speakingId == briefingVoiceId;

  bool isSpeakingStory(String storyId) => speakingId == storyId;

  // --- Preferences ---------------------------------------------------------

  Future<void> toggleTopic(String topic) async {
    final topics = {...preferences.topics};
    if (!topics.add(topic)) topics.remove(topic);
    _updatePreferences(preferences.copyWith(topics: topics));
    await _persist();
  }

  Future<void> toggleSource(String sourceId) async {
    final muted = {...preferences.mutedSourceIds};
    if (!muted.add(sourceId)) muted.remove(sourceId);
    _updatePreferences(preferences.copyWith(mutedSourceIds: muted));
    await _persist();
  }

  Future<void> setSpeechRate(double rate) async {
    _updatePreferences(preferences.copyWith(speechRate: rate));
    await _persist();
  }

  Future<void> setVoice(SpeechVoice? voice) async {
    _updatePreferences(
      preferences.copyWith(
        voiceName: voice?.name,
        voiceLocale: voice?.locale,
        clearVoice: voice == null,
      ),
    );
    await _persist();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _updatePreferences(preferences.copyWith(themeMode: mode));
    await _persist();
  }

  Future<void> setWeatherFahrenheit(bool value) async {
    if (preferences.useFahrenheit == value) return;
    _updatePreferences(preferences.copyWith(useFahrenheit: value));
    await _persist();
  }

  Future<void> refreshWeather() => _loadWeather();

  Future<void> _loadWeather() async {
    final service = weather;
    if (service == null) return;
    final request = ++_weatherRequest;
    isLoadingWeather = true;
    weatherFailed = false;
    _notify();
    try {
      final report = await service.fetch();
      if (request != _weatherRequest || _disposed) return;
      weatherReport = report;
    } catch (_) {
      if (request != _weatherRequest || _disposed) return;
      weatherFailed = true;
    } finally {
      if (request == _weatherRequest) {
        isLoadingWeather = false;
        _notify();
      }
    }
  }

  Future<void> setLanguage(String code) async {
    if (!FarolStrings.supportedCodes.contains(code)) return;
    if (preferences.languageCode == code) return;
    await stopSpeech();
    isSwitchingLanguage = true;
    availableVoices = const [];
    _updatePreferences(preferences.copyWith(languageCode: code));
    await _persist();
    try {
      final snapshot = await repository.fetchToday(languageCode);
      if (preferences.languageCode != code) return;
      allStories = snapshot.stories;
      isDemoMode = snapshot.isDemo;
      errorMessage = null;
    } catch (error) {
      if (preferences.languageCode != code) return;
      errorMessage = _errorText(error);
      allStories = const [];
    } finally {
      if (preferences.languageCode == code) isSwitchingLanguage = false;
    }
    _notify();
    await _loadVoices();
  }

  Future<void> _loadVoices() async {
    final code = languageCode;
    isLoadingVoices = true;
    _notify();
    try {
      final voices = await speech.getVoices(code);
      if (languageCode != code) return;
      availableVoices = voices;
    } catch (_) {
      if (languageCode == code) availableVoices = const [];
    } finally {
      if (languageCode == code) isLoadingVoices = false;
      _notify();
    }
  }

  SpeechVoice? _preferredVoiceFor(String code) {
    final name = preferences.voiceName;
    final locale = preferences.voiceLocale;
    if (name == null || locale == null) return null;
    for (final voice in availableVoices) {
      if (voice.name == name && voice.locale == locale) return voice;
    }
    if (locale.toLowerCase().startsWith('${code.toLowerCase()}-')) {
      return SpeechVoice(name: name, locale: locale);
    }
    return null;
  }

  void _updatePreferences(UserPreferences next) {
    preferences = next;
    _notify();
  }

  Future<void> _persist() async {
    try {
      await store.save(preferences);
    } catch (_) {
      // Persistence failure should not break the current session; the user
      // keeps the in-memory preference until the next successful save.
    }
  }

  // --- Speech --------------------------------------------------------------

  Future<void> readBriefing() async {
    if (isReadingBriefing) {
      await stopSpeech();
      return;
    }
    final top = stories.take(3).toList();
    if (top.isEmpty) return;
    final strings = FarolStrings(languageCode);
    final buffer = StringBuffer(
      strings.t('tts_briefing_intro', {
        'greeting': strings.greeting(DateTime.now()),
        'count': '${top.length}',
      }),
    );
    for (var i = 0; i < top.length; i++) {
      final story = top[i];
      buffer.write(
        ' ${i + 1}. ${story.title}. ${story.summary} '
        '${strings.t('tts_source', {'source': strings.sourceLabel(story.source)})}',
      );
    }
    buffer.write(' ${strings.t('tts_outro')}');
    await _startSpeaking(briefingVoiceId, buffer.toString());
  }

  Future<void> speakStory(Story story) async {
    if (isSpeakingStory(story.id)) {
      await toggleSpeechPause();
      return;
    }
    final strings = FarolStrings(languageCode);
    final needsLiveCopy =
        !isDemoMode &&
        story.verification.risk == RiskLevel.unassessed &&
        story.verification.status == FactCheckStatus.unverified;
    final verification = needsLiveCopy
        ? strings.t('live_verification_summary')
        : story.verification.summary;
    final buffer = StringBuffer(
      '${story.title}. ${story.summary} '
      '${strings.t('tts_article_source', {'source': strings.sourceLabel(story.source)})} '
      '$verification',
    );
    await _startSpeaking(story.id, buffer.toString());
  }

  Future<void> _startSpeaking(String id, String text) async {
    await speech.stop();
    speakingId = id;
    speechPaused = false;
    _notify();
    try {
      await speech.speak(
        text,
        rate: preferences.speechRate,
        languageCode: languageCode,
        voice: _preferredVoiceFor(languageCode),
      );
    } catch (_) {
      speakingId = null;
      speechPaused = false;
      _notify();
    }
  }

  Future<void> toggleSpeechPause() async {
    if (speakingId == null) return;
    if (speechPaused) {
      await speech.resume();
      speechPaused = false;
    } else {
      await speech.pause();
      speechPaused = true;
    }
    _notify();
  }

  Future<void> stopSpeech() async {
    if (speakingId == null) return;
    speakingId = null;
    speechPaused = false;
    _notify();
    await speech.stop();
  }

  void _handleSpeechComplete() {
    if (speakingId == null) return;
    speakingId = null;
    speechPaused = false;
    _notify();
  }

  // --- Links ---------------------------------------------------------------

  Future<bool> openExternal(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      return false;
    }
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  // --- Lifecycle -----------------------------------------------------------

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _weatherRequest++;
    speech.onComplete = null;
    unawaited(speech.stop());
    weather?.close();
    super.dispose();
  }
}
