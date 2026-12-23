import 'package:flutter_tts/flutter_tts.dart';

/// One installed system voice, independent of the platform TTS plugin.
class SpeechVoice {
  const SpeechVoice({
    required this.name,
    required this.locale,
    this.quality = '',
    this.identifier = '',
    this.isLocal = true,
  });

  final String name;
  final String locale;
  final String quality;
  final String identifier;
  final bool isLocal;

  String get key => '$name|$locale';

  /// Higher is better. Platforms use different names for the same idea:
  /// Apple says premium/enhanced, Android says very high/high, and the web
  /// adapter derives a quality hint from the voice name.
  int get qualityRank {
    switch (quality.toLowerCase()) {
      case 'premium':
      case 'very high':
      case 'neural':
      case 'natural':
        return 4;
      case 'enhanced':
      case 'high':
        return 3;
      case 'normal':
      case 'default':
      case 'unknown':
      case '':
        return 2;
      case 'low':
      case 'very low':
        return 1;
      default:
        return 2;
    }
  }
}

/// Minimal text-to-speech boundary.
///
/// Keeping this interface small makes the reading experience testable and
/// lets the web build use its own browser SpeechSynthesis implementation.
abstract interface class SpeechService {
  /// Called on the platform thread when speech finishes or fails.
  set onComplete(void Function()? callback);

  /// Locally installed voices usable for [languageCode], best quality first.
  Future<List<SpeechVoice>> getVoices(String languageCode);

  Future<void> speak(
    String text, {
    required double rate,
    required String languageCode,
    SpeechVoice? voice,
  });
  Future<void> pause();
  Future<void> resume();
  Future<void> stop();
}

/// On-device TTS using the platform engines:
/// AVSpeechSynthesizer (iOS/macOS), Android TextToSpeech, SAPI (Windows).
class DeviceSpeechService implements SpeechService {
  final FlutterTts _tts = FlutterTts();
  void Function()? _onComplete;
  bool _configured = false;
  String? _lastText;
  double _lastRate = 1.0;
  String _lastLanguageCode = 'pt';
  SpeechVoice? _lastVoice;
  final Map<String, List<SpeechVoice>> _voiceCache = {};

  @override
  set onComplete(void Function()? callback) {
    _onComplete = callback;
  }

  Future<void> _configure() async {
    if (_configured) return;
    _configured = true;
    await _tts.awaitSpeakCompletion(false);
    await _tts.setPitch(1.0);
    await _tts.setVolume(1.0);
    _tts.setCompletionHandler(() {
      _onComplete?.call();
    });
    _tts.setErrorHandler((_) {
      _onComplete?.call();
    });
  }

  static String _primaryLocale(String languageCode) => switch (languageCode) {
    'pt' => 'pt-PT',
    'en' => 'en-GB',
    'fr' => 'fr-FR',
    'es' => 'es-ES',
    'de' => 'de-DE',
    'lb' => 'lb-LU',
    _ => 'en-GB',
  };

  static String _fallbackLocale(String languageCode) => switch (languageCode) {
    'pt' => 'pt-BR',
    'en' => 'en-US',
    'fr' => 'fr-CA',
    'es' => 'es-MX',
    'de' => 'de-AT',
    'lb' => 'de-DE',
    _ => 'en-US',
  };

  Future<void> _applyLanguage(String languageCode) async {
    final primary = _primaryLocale(languageCode);
    final fallback = _fallbackLocale(languageCode);
    try {
      final available = await _tts.isLanguageAvailable(primary);
      if (available == true) {
        await _tts.setLanguage(primary);
        return;
      }
    } catch (_) {
      // Some desktop engines reject language probing; try the fallback.
    }
    try {
      await _tts.setLanguage(fallback);
    } catch (_) {
      // The default system voice remains usable if no locale matches.
    }
  }

  List<SpeechVoice> _parseVoices(dynamic raw) {
    if (raw is! List) return const [];
    final voices = <SpeechVoice>[];
    for (final item in raw) {
      if (item is! Map) continue;
      final name = item['name']?.toString() ?? '';
      final locale = item['locale']?.toString() ?? '';
      if (name.isEmpty || locale.isEmpty) continue;
      voices.add(
        SpeechVoice(
          name: name,
          locale: locale,
          quality: item['quality']?.toString() ?? '',
          identifier: item['identifier']?.toString() ?? '',
          isLocal: (item['network_required']?.toString() ?? '0') != '1',
        ),
      );
    }
    return voices;
  }

  @override
  Future<List<SpeechVoice>> getVoices(String languageCode) async {
    final cached = _voiceCache[languageCode];
    if (cached != null) return cached;
    await _configure();
    try {
      final all = _parseVoices(await _tts.getVoices);
      final language = languageCode.toLowerCase();
      final primary = all
          .where(
            (voice) =>
                voice.isLocal &&
                voice.locale.toLowerCase().startsWith('$language-'),
          )
          .toList();
      final matches = primary.isNotEmpty
          ? primary
          : all
                .where(
                  (voice) =>
                      voice.isLocal &&
                      language == 'lb' &&
                      voice.locale.toLowerCase().startsWith('de-'),
                )
                .toList();
      matches.sort((a, b) {
        final quality = b.qualityRank.compareTo(a.qualityRank);
        if (quality != 0) return quality;
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });
      _voiceCache[languageCode] = matches;
      return matches;
    } catch (_) {
      return const [];
    }
  }

  Future<void> _applyVoice(String languageCode, SpeechVoice? voice) async {
    try {
      final voices = voice == null
          ? await getVoices(languageCode)
          : const <SpeechVoice>[];
      final preferred = voice ?? (voices.isEmpty ? null : voices.first);
      if (preferred == null) return;
      await _tts.setVoice({'name': preferred.name, 'locale': preferred.locale});
    } catch (_) {
      // Text still plays with the language-selected default voice.
    }
  }

  /// flutter_tts normalises "normal speed" to 0.5 on native platforms
  /// (Android multiplies by two internally). The user preference is a
  /// 1.0-based multiplier, so convert it here.
  double _engineRate(double rate) => (rate * 0.5).clamp(0.1, 1.5).toDouble();

  @override
  Future<void> speak(
    String text, {
    required double rate,
    required String languageCode,
    SpeechVoice? voice,
  }) async {
    await _configure();
    _lastText = text;
    _lastRate = rate;
    _lastLanguageCode = languageCode;
    _lastVoice = voice;
    await _tts.stop();
    await _applyLanguage(languageCode);
    await _applyVoice(languageCode, voice);
    await _tts.setSpeechRate(_engineRate(rate));
    await _tts.speak(text);
  }

  @override
  Future<void> pause() => _tts.pause();

  @override
  Future<void> resume() async {
    // flutter_tts exposes pause() but no resume(), so we restart the current
    // utterance on the native engine. The UI keeps the position at the top of
    // the article; true mid-utterance resumption would require a custom
    // platform channel wrapper and is tracked in the roadmap.
    final text = _lastText;
    if (text == null) return;
    await _applyLanguage(_lastLanguageCode);
    await _applyVoice(_lastLanguageCode, _lastVoice);
    await _tts.setSpeechRate(_engineRate(_lastRate));
    await _tts.speak(text);
  }

  @override
  Future<void> stop() => _tts.stop();
}
