/// Local weather display models. Values are metric; formatting/conversion to
/// Fahrenheit lives in the UI layer so the source data stays unambiguous.
library;

enum WeatherCondition {
  clear,
  mostlyClear,
  partlyCloudy,
  overcast,
  fog,
  drizzle,
  rain,
  snow,
  thunderstorm,
  unknown,
}

WeatherCondition weatherConditionFromCode(int code) {
  if (code == 0) return WeatherCondition.clear;
  if (code == 1) return WeatherCondition.mostlyClear;
  if (code == 2) return WeatherCondition.partlyCloudy;
  if (code == 3) return WeatherCondition.overcast;
  if (code == 45 || code == 48) return WeatherCondition.fog;
  if (code == 51 || code == 53 || code == 55 || code == 56 || code == 57) {
    return WeatherCondition.drizzle;
  }
  if (code == 61 ||
      code == 63 ||
      code == 65 ||
      code == 66 ||
      code == 67 ||
      code == 80 ||
      code == 81 ||
      code == 82) {
    return WeatherCondition.rain;
  }
  if (code == 71 ||
      code == 73 ||
      code == 75 ||
      code == 77 ||
      code == 85 ||
      code == 86) {
    return WeatherCondition.snow;
  }
  if (code == 95 || code == 96 || code == 99) {
    return WeatherCondition.thunderstorm;
  }
  return WeatherCondition.unknown;
}

enum WeatherRiskKind { heat, cold, snow, flood, storm, wind }

class WeatherLocation {
  const WeatherLocation({
    required this.city,
    required this.country,
    required this.countryCode,
    required this.latitude,
    required this.longitude,
  });

  final String city;
  final String country;
  final String countryCode;
  final double latitude;
  final double longitude;
}

class WeatherDay {
  const WeatherDay({
    required this.date,
    required this.weatherCode,
    required this.maxC,
    required this.minC,
    required this.apparentMaxC,
    required this.apparentMinC,
    required this.humidityMin,
    required this.precipitationMm,
    required this.precipitationProbability,
    required this.snowfallCm,
    required this.windGustKph,
  });

  final DateTime date;
  final int weatherCode;
  final double maxC;
  final double minC;
  final double apparentMaxC;
  final double apparentMinC;
  final double humidityMin;
  final double precipitationMm;
  final double precipitationProbability;
  final double snowfallCm;
  final double windGustKph;
}

class WeatherRisk {
  const WeatherRisk({required this.kind, required this.level});

  final WeatherRiskKind kind;

  /// 0 = no signal, 1 = watch, 2 = warning.
  final int level;
}

class WeatherReport {
  const WeatherReport({
    required this.location,
    required this.fetchedAt,
    required this.temperatureC,
    required this.apparentC,
    required this.humidityPercent,
    required this.pressureHpa,
    required this.windKph,
    required this.windGustKph,
    required this.windDirectionDegrees,
    required this.weatherCode,
    required this.isDay,
    required this.days,
    required this.risks,
    required this.fireRisk,
    required this.pollenLevel,
    this.pressureTrend3h,
    this.pollenMax,
    this.europeanAqi,
    this.pm25,
  });

  final WeatherLocation location;
  final DateTime fetchedAt;
  final double temperatureC;
  final double apparentC;
  final double humidityPercent;
  final double pressureHpa;
  final double windKph;
  final double windGustKph;
  final int windDirectionDegrees;
  final int weatherCode;
  final bool isDay;
  final List<WeatherDay> days;

  /// Display-ready indicators derived from the forecast. These are not
  /// official weather warnings.
  final List<WeatherRisk> risks;

  /// 0 = low, 1 = moderate, 2 = high, 3 = very high.
  final int fireRisk;

  /// 0 = low, 1 = moderate, 2 = high, 3 = very high; null when the pollen
  /// model does not cover this location.
  final int? pollenLevel;

  final double? pressureTrend3h;
  final double? pollenMax;
  final int? europeanAqi;
  final double? pm25;

  WeatherCondition get condition => weatherConditionFromCode(weatherCode);

  int? get airQualityLevel {
    final aqi = europeanAqi;
    if (aqi == null) return null;
    if (aqi <= 20) return 0;
    if (aqi <= 40) return 1;
    if (aqi <= 60) return 2;
    if (aqi <= 80) return 3;
    if (aqi <= 100) return 4;
    return 5;
  }
}
