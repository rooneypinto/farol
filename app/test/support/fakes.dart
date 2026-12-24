import 'package:farol/domain/weather.dart';
import 'package:farol/services/speech_service.dart';
import 'package:farol/services/weather_service.dart';

class FakeSpeechService implements SpeechService {
  void Function()? _onComplete;
  String? lastText;
  double? lastRate;
  String? lastLanguageCode;
  SpeechVoice? lastVoice;
  List<SpeechVoice> voices = const [];
  bool stopped = false;
  int pauses = 0;
  int resumes = 0;

  @override
  set onComplete(void Function()? callback) {
    _onComplete = callback;
  }

  @override
  Future<List<SpeechVoice>> getVoices(String languageCode) async => voices;

  @override
  Future<void> speak(
    String text, {
    required double rate,
    required String languageCode,
    SpeechVoice? voice,
  }) async {
    lastText = text;
    lastRate = rate;
    lastLanguageCode = languageCode;
    lastVoice = voice;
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

class FakeWeatherService implements WeatherService {
  FakeWeatherService(this.report);

  WeatherReport? report;
  bool fail = false;
  int fetchCount = 0;

  @override
  Future<WeatherReport> fetch() async {
    fetchCount++;
    if (fail) throw const WeatherServiceException('No weather');
    return report!;
  }

  @override
  void close() {}
}

/// Deterministic weather fixture for state and widget tests.
WeatherReport sampleWeatherReport({DateTime? now}) {
  final base = now ?? DateTime(2026, 12, 24);
  WeatherDay day(
    int offset, {
    required int code,
    required double maxC,
    required double minC,
    required double apparentMaxC,
    required double apparentMinC,
    double precipitation = 0,
    double snowfall = 0,
    double gust = 35,
    double humidityMin = 60,
  }) {
    return WeatherDay(
      date: DateTime(base.year, base.month, base.day + offset),
      weatherCode: code,
      maxC: maxC,
      minC: minC,
      apparentMaxC: apparentMaxC,
      apparentMinC: apparentMinC,
      humidityMin: humidityMin,
      precipitationMm: precipitation,
      precipitationProbability: 15,
      snowfallCm: snowfall,
      windGustKph: gust,
    );
  }

  return WeatherReport(
    location: const WeatherLocation(
      city: 'Luxemburgo',
      country: 'Luxembourg',
      countryCode: 'LU',
      latitude: 49.61,
      longitude: 6.13,
    ),
    fetchedAt: base,
    temperatureC: 18.3,
    apparentC: 17.1,
    humidityPercent: 78,
    pressureHpa: 1018,
    windKph: 14,
    windGustKph: 32,
    windDirectionDegrees: 220,
    weatherCode: 2,
    isDay: true,
    pressureTrend3h: -2.1,
    days: [
      day(0, code: 2, maxC: 21, minC: 12, apparentMaxC: 22, apparentMinC: 10),
      day(
        1,
        code: 61,
        maxC: 18,
        minC: 9,
        apparentMaxC: 35,
        apparentMinC: 9,
        precipitation: 35,
      ),
      day(
        2,
        code: 71,
        maxC: 4,
        minC: -2,
        apparentMaxC: 2,
        apparentMinC: -11,
        snowfall: 6,
      ),
      day(3, code: 3, maxC: 9, minC: 3, apparentMaxC: 8, apparentMinC: 2),
      day(4, code: 0, maxC: 12, minC: 4, apparentMaxC: 11, apparentMinC: 3),
    ],
    risks: const [
      WeatherRisk(kind: WeatherRiskKind.heat, level: 1),
      WeatherRisk(kind: WeatherRiskKind.cold, level: 0),
      WeatherRisk(kind: WeatherRiskKind.snow, level: 0),
      WeatherRisk(kind: WeatherRiskKind.flood, level: 1),
      WeatherRisk(kind: WeatherRiskKind.storm, level: 2),
      WeatherRisk(kind: WeatherRiskKind.wind, level: 1),
    ],
    fireRisk: 1,
    pollenLevel: 2,
    pollenMax: 35,
    europeanAqi: 42,
    pm25: 12.5,
  );
}
