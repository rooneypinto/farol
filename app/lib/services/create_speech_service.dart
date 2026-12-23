import 'speech_service.dart';
import 'speech_service_platform_stub.dart'
    if (dart.library.js_interop) 'web_speech_service.dart'
    as platform;

/// Uses the browser SpeechSynthesis API on the web and flutter_tts natively.
SpeechService createSpeechService() => platform.createSpeechService();
