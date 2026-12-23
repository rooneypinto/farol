import 'package:flutter/material.dart';

import 'app.dart';
import 'data/demo_briefing_repository.dart';
import 'data/preferences_store.dart';
import 'services/speech_service.dart';
import 'state/app_state.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final state = FarolAppState(
    repository: DemoBriefingRepository(),
    store: SharedPreferencesStore(),
    speech: DeviceSpeechService(),
  );
  runApp(FarolApp(state: state));
}
