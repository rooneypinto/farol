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
/// actually pause. Resume restarts from the beginning in that fallback,
/// matching the native service.
class WebSpeechService implements SpeechService {
  void Function()? _onComplete;
  web.SpeechSynthesisUtterance? _utterance;
  int _generation = 0;
  bool _paused = false;
  bool _restartOnResume = false;
  String? _lastText;
  double _lastRate = 1.0;
  String _lastLanguageCode = 'pt';
  SpeechVoice? _lastVoice;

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

  String _qualityHint(web.SpeechSynthesisVoice voice) {
    final name = '${voice.name} ${voice.voiceURI}'.toLowerCase();
    if (name.contains('premium')) return 'premium';
    if (name.contains('natural') ||
        name.contains('neural') ||
        name.contains('siri')) {
      return 'neural';
    }
    if (name.contains('enhanced')) return 'enhanced';
    if (name.contains('google') || name.contains('microsoft')) return 'high';
    return 'default';
  }

  List<SpeechVoice> _buildVoices(String languageCode) {
    final all = _synth.getVoices().toDart;
    final local = all.where((voice) => voice.localService).toList();
    final code = languageCode.toLowerCase();
    var matching = local
        .where((voice) => voice.lang.toLowerCase().startsWith('$code-'))
        .toList();
    if (matching.isEmpty && code == 'lb') {
      matching = local
          .where((voice) => voice.lang.toLowerCase().startsWith('de-'))
          .toList();
    }
    final voices = matching
        .map(
          (voice) => SpeechVoice(
            name: voice.name,
            locale: voice.lang,
            quality: _qualityHint(voice),
            identifier: voice.voiceURI,
            isLocal: voice.localService,
          ),
        )
        .toList();
    voices.sort((a, b) {
      final quality = b.qualityRank.compareTo(a.qualityRank);
      if (quality != 0) return quality;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return voices;
  }

  Future<void> _ensureVoicesLoaded() async {
    final synth = _synth;
    if (synth.getVoices().length > 0) return;
    final completer = Completer<void>();
    late final JSFunction listener;
    Timer? timer;
    void finish() {
      if (!completer.isCompleted) completer.complete();
    }

    listener = ((web.Event _) => finish()).toJS;
    synth.addEventListener('voiceschanged', listener);
    timer = Timer(const Duration(milliseconds: 1200), finish);
    await completer.future;
    timer.cancel();
    synth.removeEventListener('voiceschanged', listener);
  }

  @override
  Future<List<SpeechVoice>> getVoices(String languageCode) async {
    await _ensureVoicesLoaded();
    return _buildVoices(languageCode);
  }

  void _applyVoice(
    web.SpeechSynthesisUtterance utterance,
    String languageCode,
    SpeechVoice? preferred,
  ) {
    try {
      final all = _synth.getVoices().toDart;
      web.SpeechSynthesisVoice? chosen;
      if (preferred != null) {
        for (final voice in all) {
          if (voice.name == preferred.name && voice.lang == preferred.locale) {
            chosen = voice;
            break;
          }
        }
      }
      if (chosen == null) {
        final best = _buildVoices(languageCode);
        if (best.isNotEmpty) {
          for (final voice in all) {
            if (voice.name == best.first.name &&
                voice.lang == best.first.locale) {
              chosen = voice;
              break;
            }
          }
        }
      }
      if (chosen != null) {
        utterance.voice = chosen;
        utterance.lang = chosen.lang;
        return;
      }
    } catch (_) {
      // Some embedded webviews hide the voice list. Setting lang still lets
      // the browser choose its default voice below.
    }
    utterance.lang = _primaryLocale(languageCode);
  }

  void _start(
    String text,
    double rate,
    String languageCode,
    SpeechVoice? voice,
  ) {
    final generation = ++_generation;
    final utterance = web.SpeechSynthesisUtterance(text);
    _utterance = utterance;
    utterance.rate = rate;
    utterance.pitch = 1;
    utterance.volume = 1;
    _applyVoice(utterance, languageCode, voice);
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
    SpeechVoice? voice,
  }) async {
    _lastText = text;
    _lastRate = rate;
    _lastLanguageCode = languageCode;
    _lastVoice = voice;
    _paused = false;
    _restartOnResume = false;
    _start(text, rate, languageCode, voice);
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
      if (text != null) {
        _start(text, _lastRate, _lastLanguageCode, _lastVoice);
      }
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
