import 'package:flutter_tts/flutter_tts.dart';

/// Minimal text-to-speech boundary.
///
/// Keeping this interface small makes the reading experience testable and
/// lets a cloud voice implementation replace the on-device engine later.
abstract interface class SpeechService {
  /// Called on the platform thread when speech finishes or fails.
  set onComplete(void Function()? callback);

  Future<void> speak(
    String text, {
    required double rate,
    required String languageCode,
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
  double _lastRate = 0.5;
  String _lastLanguageCode = 'pt';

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

  Future<void> _applyLanguage(String languageCode) async {
    final primary = switch (languageCode) {
      'pt' => 'pt-PT',
      'en' => 'en-GB',
      'fr' => 'fr-FR',
      'es' => 'es-ES',
      'de' => 'de-DE',
      'lb' => 'lb-LU',
      _ => 'en-GB',
    };
    final fallback = switch (languageCode) {
      'pt' => 'pt-BR',
      'en' => 'en-US',
      'fr' => 'fr-CA',
      'es' => 'es-MX',
      'de' => 'de-AT',
      'lb' => 'de-DE',
      _ => 'en-US',
    };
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

  @override
  Future<void> speak(
    String text, {
    required double rate,
    required String languageCode,
  }) async {
    await _configure();
    _lastText = text;
    _lastRate = rate;
    _lastLanguageCode = languageCode;
    await _tts.stop();
    await _applyLanguage(languageCode);
    await _tts.setSpeechRate(rate);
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
    await _tts.setSpeechRate(_lastRate);
    await _tts.speak(text);
  }

  @override
  Future<void> stop() => _tts.stop();
}
