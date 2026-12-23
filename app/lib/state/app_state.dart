import 'dart:async';

import 'package:url_launcher/url_launcher.dart';

import '../core/material.dart';
import '../data/preferences_store.dart';
import '../domain/briefing_rank.dart';
import '../domain/briefing_repository.dart';
import '../domain/models.dart';
import '../domain/user_preferences.dart';
import '../services/speech_service.dart';

/// Application state and use cases.
///
/// Deliberately kept small: the UI listens to this object, and all ranking,
/// persistence and speech calls go through it.
class FarolAppState extends ChangeNotifier {
  FarolAppState({
    required this.repository,
    required this.store,
    required this.speech,
  }) {
    speech.onComplete = _handleSpeechComplete;
  }

  static const String briefingVoiceId = 'daily-briefing';

  final BriefingRepository repository;
  final PreferencesStore store;
  final SpeechService speech;

  UserPreferences preferences = UserPreferences.defaults();
  List<Story> allStories = const [];
  bool isDemoMode = true;
  bool isLoading = true;
  String? errorMessage;

  /// Story id (or [briefingVoiceId]) currently being read aloud.
  String? speakingId;
  bool speechPaused = false;

  bool _initialized = false;
  bool _disposed = false;

  /// A calm briefing: the feed is capped even if the API returns more.
  static const int maxBriefingStories = 20;

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    try {
      preferences = await store.load();
      final snapshot = await repository.fetchToday();
      allStories = snapshot.stories;
      isDemoMode = snapshot.isDemo;
      errorMessage = null;
    } catch (error) {
      errorMessage = 'Não foi possível carregar o briefing. ($error)';
    } finally {
      isLoading = false;
      _notify();
    }
  }

  Future<void> retry() async {
    isLoading = true;
    errorMessage = null;
    _notify();
    try {
      final snapshot = await repository.fetchToday();
      allStories = snapshot.stories;
      isDemoMode = snapshot.isDemo;
      errorMessage = null;
    } catch (error) {
      errorMessage = 'Não foi possível carregar o briefing. ($error)';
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

  /// Canonical topics shown in the preferences screen.
  List<String> get allTopics {
    final topics = <String>{};
    for (final story in allStories) {
      topics.addAll(story.topics);
    }
    final list = topics.toList()..sort();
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

  Future<void> setThemeMode(ThemeMode mode) async {
    _updatePreferences(preferences.copyWith(themeMode: mode));
    await _persist();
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
    final buffer = StringBuffer(
      'Bom dia. Este é o seu briefing Farol de hoje, com '
      '${top.length} notícias em destaque.',
    );
    for (var i = 0; i < top.length; i++) {
      final story = top[i];
      buffer.write(
        ' ${i + 1}. ${story.title}. ${story.summary} '
        'Fonte: ${story.source.name}.',
      );
    }
    buffer.write(' Fim do briefing. Bom dia e boas leituras.');
    await _startSpeaking(briefingVoiceId, buffer.toString());
  }

  Future<void> speakStory(Story story) async {
    if (isSpeakingStory(story.id)) {
      await toggleSpeechPause();
      return;
    }
    final buffer = StringBuffer(
      '${story.title}. ${story.summary} '
      'Notícia de ${story.source.name}. '
      '${story.verification.summary}',
    );
    await _startSpeaking(story.id, buffer.toString());
  }

  Future<void> _startSpeaking(String id, String text) async {
    await speech.stop();
    speakingId = id;
    speechPaused = false;
    _notify();
    try {
      await speech.speak(text, rate: preferences.speechRate);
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
    speech.onComplete = null;
    unawaited(speech.stop());
    super.dispose();
  }
}
