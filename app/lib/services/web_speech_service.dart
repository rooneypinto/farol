import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'speech_service.dart';

SpeechService createSpeechService() => WebSpeechService();

/// SpeechSynthesis implementation for the web build.
///
/// The flutter_tts web adapter ignores pause/stop when its internal state is
/// out of sync with the browser (notably when WebKit does not emit onStart).
/// This service calls the browser API directly, and falls back to cancelling
/// and restarting the utterance when an engine reports pause but does not
/// actually pause. Resume restarts from the beginning, matching the native
/// service, because no cross-browser mid-utterance resume contract exists.
class WebSpeechService implements SpeechService {
  void Function()? _onComplete;
  web.SpeechSynthesisUtterance? _utterance;
  int _generation = 0;
  bool _paused = false;
  bool _restartOnResume = false;
  String? _lastText;
  double _lastRate = 0.5;
  String _lastLanguageCode = 'pt';

  web.SpeechSynthesis get _synth => web.window.speechSynthesis;

  @override
  set onComplete(void Function()? callback) {
    _onComplete = callback;
  }

  String _primaryLocale(String languageCode) => switch (languageCode) {
    'pt' => 'pt-PT',
    'en' => 'en-GB',
    'fr' => 'fr-FR',
    'es' => 'es-ES',
    'de' => 'de-DE',
    'lb' => 'lb-LU',
    _ => 'en-GB',
  };

  String _fallbackLocale(String languageCode) => switch (languageCode) {
    'pt' => 'pt-BR',
    'en' => 'en-US',
    'fr' => 'fr-CA',
    'es' => 'es-MX',
    'de' => 'de-AT',
    'lb' => 'de-DE',
    _ => 'en-US',
  };

  web.SpeechSynthesisVoice? _findVoice(
    List<web.SpeechSynthesisVoice> voices,
    String locale,
  ) {
    final normalized = locale.toLowerCase();
    final prefix = normalized.split('-').first;
    web.SpeechSynthesisVoice? prefixMatch;
    for (final voice in voices) {
      final lang = voice.lang.toLowerCase();
      if (lang == normalized) return voice;
      if (lang.startsWith('$prefix-') || lang == prefix) {
        prefixMatch ??= voice;
      }
    }
    return prefixMatch;
  }

  void _applyLanguage(
    web.SpeechSynthesisUtterance utterance,
    String languageCode,
  ) {
    final primary = _primaryLocale(languageCode);
    try {
      final voices = _synth.getVoices().toDart;
      final voice =
          _findVoice(voices, primary) ??
          _findVoice(voices, _fallbackLocale(languageCode));
      if (voice != null) {
        utterance.voice = voice;
        utterance.lang = voice.lang;
        return;
      }
    } catch (_) {
      // Some embedded webviews hide the voice list. Setting lang still lets
      // the browser choose its default voice below.
    }
    utterance.lang = primary;
  }

  void _start(String text, double rate, String languageCode) {
    final generation = ++_generation;
    final utterance = web.SpeechSynthesisUtterance(text);
    _utterance = utterance;
    utterance.rate = rate;
    utterance.pitch = 1;
    utterance.volume = 1;
    _applyLanguage(utterance, languageCode);
    utterance.onend = ((web.Event _) {
      if (generation != _generation) return;
      _utterance = null;
      _paused = false;
      _onComplete?.call();
    }).toJS;
    utterance.onerror = ((web.Event _) {
      if (generation != _generation) return;
      _utterance = null;
      _paused = false;
      _onComplete?.call();
    }).toJS;

    final synth = _synth;
    synth.cancel();
    if (synth.paused) synth.resume();
    synth.speak(utterance);
  }

  @override
  Future<void> speak(
    String text, {
    required double rate,
    required String languageCode,
  }) async {
    _lastText = text;
    _lastRate = rate;
    _lastLanguageCode = languageCode;
    _paused = false;
    _restartOnResume = false;
    _start(text, rate, languageCode);
  }

  @override
  Future<void> pause() async {
    if (_utterance == null) return;
    _paused = true;
    final synth = _synth;
    synth.pause();
    // WebKit can report paused=true while continuing to speak. If the engine
    // did not really pause, cancel so the user gets an immediate pause and
    // resume can restart the utterance.
    await Future<void>.delayed(const Duration(milliseconds: 120));
    if (!_paused || _utterance == null) return;
    if (!synth.paused) {
      _generation++;
      _utterance = null;
      _restartOnResume = true;
      synth.cancel();
    }
  }

  @override
  Future<void> resume() async {
    if (!_paused) return;
    _paused = false;
    if (_restartOnResume) {
      _restartOnResume = false;
      final text = _lastText;
      if (text != null) _start(text, _lastRate, _lastLanguageCode);
    } else {
      _synth.resume();
    }
  }

  @override
  Future<void> stop() async {
    _generation++;
    _paused = false;
    _restartOnResume = false;
    _utterance = null;
    _synth.cancel();
  }
}
