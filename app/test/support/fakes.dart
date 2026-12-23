import 'package:farol/services/speech_service.dart';

class FakeSpeechService implements SpeechService {
  void Function()? _onComplete;
  String? lastText;
  double? lastRate;
  String? lastLanguageCode;
  bool stopped = false;
  int pauses = 0;
  int resumes = 0;

  @override
  set onComplete(void Function()? callback) {
    _onComplete = callback;
  }

  @override
  Future<void> speak(
    String text, {
    required double rate,
    required String languageCode,
  }) async {
    lastText = text;
    lastRate = rate;
    lastLanguageCode = languageCode;
  }

  @override
  Future<void> pause() async {
    pauses++;
  }

  @override
  Future<void> resume() async {
    resumes++;
  }

  @override
  Future<void> stop() async {
    stopped = true;
  }

  void complete() {
    _onComplete?.call();
  }
}
