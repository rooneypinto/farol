import 'core/material.dart';

import 'app.dart';
import 'data/api_briefing_repository.dart';
import 'data/demo_briefing_repository.dart';
import 'data/preferences_store.dart';
import 'domain/briefing_repository.dart';
import 'services/create_speech_service.dart';
import 'services/weather_service.dart';
import 'state/app_state.dart';

/// Build with `--dart-define=FAROL_API_BASE_URL=http://127.0.0.1:8000` to use
/// the real Farol API. Without it the app runs on bundled demo stories.
const String _apiBaseUrl = String.fromEnvironment('FAROL_API_BASE_URL');

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final BriefingRepository repository = _apiBaseUrl.trim().isEmpty
      ? DemoBriefingRepository()
      : FallbackBriefingRepository(
          primary: ApiBriefingRepository(baseUrl: _apiBaseUrl),
          fallback: DemoBriefingRepository(),
        );
  final state = FarolAppState(
    repository: repository,
    store: SharedPreferencesStore(),
    speech: createSpeechService(),
    weather: OpenMeteoWeatherService(),
  );
  runApp(FarolApp(state: state));
}
