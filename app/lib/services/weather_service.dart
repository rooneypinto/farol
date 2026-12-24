import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;

import '../domain/weather.dart';

abstract interface class WeatherService {
  Future<WeatherReport> fetch();
  void close();
}

class WeatherServiceException implements Exception {
  const WeatherServiceException(this.message);

  final String message;

  @override
  String toString() => 'WeatherServiceException: $message';
}

/// Weather data from Open-Meteo, with a city-level location derived from the
/// public IP address. No device location permission is requested and the
/// approximate location is held only for this session.
class OpenMeteoWeatherService implements WeatherService {
  OpenMeteoWeatherService({
    http.Client? client,
    this.timeout = const Duration(seconds: 18),
    DateTime Function()? clock,
  }) : _client = client ?? http.Client(),
       _clock = clock ?? DateTime.now;

  final http.Client _client;
  final Duration timeout;
  final DateTime Function() _clock;
  WeatherLocation? _cachedLocation;

  static const String _userAgent =
      'Farol/0.6 (+https://github.com/rooneypinto/farol; weather)';

  @override
  Future<WeatherReport> fetch() async {
    final location = await _fetchLocation();
    final weatherUrl = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': _coordinate(location.latitude),
      'longitude': _coordinate(location.longitude),
      'current':
          'temperature_2m,apparent_temperature,relative_humidity_2m,'
          'pressure_msl,wind_speed_10m,wind_gusts_10m,wind_direction_10m,'
          'weather_code,is_day',
      'hourly': 'pressure_msl,cape',
      'daily':
          'weather_code,temperature_2m_max,temperature_2m_min,'
          'apparent_temperature_max,apparent_temperature_min,'
          'relative_humidity_2m_min,precipitation_sum,snowfall_sum,'
          'precipitation_probability_max,wind_gusts_10m_max',
      'timezone': 'auto',
      'past_days': '1',
      'forecast_days': '5',
    });
    final airUrl =
        Uri.https('air-quality-api.open-meteo.com', '/v1/air-quality', {
          'latitude': _coordinate(location.latitude),
          'longitude': _coordinate(location.longitude),
          'current':
              'european_aqi,pm2_5,alder_pollen,birch_pollen,grass_pollen,'
              'mugwort_pollen,olive_pollen,ragweed_pollen',
          'timezone': 'auto',
        });
    final payloads = await Future.wait([
      _getJson(weatherUrl),
      _getJson(airUrl),
    ]);
    return _parseReport(location, payloads[0], payloads[1]);
  }

  static String _coordinate(double value) => value.toStringAsFixed(4);

  Future<Map<String, dynamic>> _getJson(
    Uri uri, {
    Duration? requestTimeout,
  }) async {
    final response = await _client
        .get(uri, headers: {'User-Agent': _userAgent})
        .timeout(requestTimeout ?? timeout);
    if (response.statusCode != 200) {
      throw WeatherServiceException(
        'HTTP ${response.statusCode} for ${uri.host}',
      );
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map) {
      throw const WeatherServiceException('Unexpected weather response');
    }
    return decoded.cast<String, dynamic>();
  }

  Future<WeatherLocation> _fetchLocation() async {
    final cached = _cachedLocation;
    if (cached != null) return cached;
    final providers = <Future<WeatherLocation?> Function()>[
      _locationFromIpApi,
      _locationFromGeoJs,
      _locationFromIpInfo,
      _locationFromIpWho,
    ];
    for (final provider in providers) {
      try {
        final location = await provider();
        if (location != null) {
          _cachedLocation = location;
          return location;
        }
      } catch (_) {
        // Try the next public, key-free approximation provider.
      }
    }
    throw const WeatherServiceException('Approximate location unavailable');
  }

  Future<WeatherLocation?> _locationFromIpApi() async {
    final json = await _getJson(
      Uri.https('ipapi.co', '/json/'),
      requestTimeout: const Duration(seconds: 8),
    );
    return _locationFromJson(
      json,
      latitude: _number(json['latitude']),
      longitude: _number(json['longitude']),
      countryCode: json['country_code'],
      country: json['country_name'],
      city: json['city'],
      region: json['region'],
    );
  }

  Future<WeatherLocation?> _locationFromGeoJs() async {
    final json = await _getJson(
      Uri.https('get.geojs.io', '/v1/ip/geo.json'),
      requestTimeout: const Duration(seconds: 8),
    );
    return _locationFromJson(
      json,
      latitude: _number(json['latitude']),
      longitude: _number(json['longitude']),
      countryCode: json['country_code'],
      country: json['country'],
      city: json['city'],
      region: json['region'],
    );
  }

  Future<WeatherLocation?> _locationFromIpInfo() async {
    final json = await _getJson(
      Uri.https('ipinfo.io', '/json'),
      requestTimeout: const Duration(seconds: 8),
    );
    final loc = (json['loc'] ?? '').toString().split(',');
    return _locationFromJson(
      json,
      latitude: loc.length == 2 ? _number(loc[0]) : null,
      longitude: loc.length == 2 ? _number(loc[1]) : null,
      countryCode: json['country'],
      country: json['country'],
      city: json['city'],
      region: json['region'],
    );
  }

  Future<WeatherLocation?> _locationFromIpWho() async {
    final json = await _getJson(
      Uri.https('ipwho.is', '/'),
      requestTimeout: const Duration(seconds: 8),
    );
    if (json['success'] == false) return null;
    return _locationFromJson(
      json,
      latitude: _number(json['latitude']),
      longitude: _number(json['longitude']),
      countryCode: json['country_code'],
      country: json['country'],
      city: json['city'],
      region: json['region'],
    );
  }

  WeatherLocation? _locationFromJson(
    Map<String, dynamic> json, {
    required double? latitude,
    required double? longitude,
    required dynamic countryCode,
    required dynamic country,
    required dynamic city,
    required dynamic region,
  }) {
    if (latitude == null || longitude == null) return null;
    final cityText = (city ?? region ?? '').toString().trim();
    return WeatherLocation(
      city: cityText.isEmpty ? '—' : cityText,
      country: (country ?? '').toString().trim(),
      countryCode: (countryCode ?? '').toString().trim().toUpperCase(),
      latitude: latitude,
      longitude: longitude,
    );
  }

  WeatherReport _parseReport(
    WeatherLocation location,
    Map<String, dynamic> weather,
    Map<String, dynamic> air,
  ) {
    final current = _map(weather['current']);
    final daily = _map(weather['daily']);
    final hourly = _map(weather['hourly']);
    final currentTime = current['time']?.toString();

    final temperature = _requiredNumber(
      current['temperature_2m'],
      'temperature',
    );
    final apparent = _requiredNumber(
      current['apparent_temperature'],
      'apparent temperature',
    );
    final humidity = _requiredNumber(
      current['relative_humidity_2m'],
      'relative humidity',
    );
    final pressure = _requiredNumber(current['pressure_msl'], 'pressure');
    final wind = _requiredNumber(current['wind_speed_10m'], 'wind');
    final gust = _requiredNumber(current['wind_gusts_10m'], 'wind gust');
    final windDirection = _int(current['wind_direction_10m']);
    final code = _int(current['weather_code']);
    final isDay = _int(current['is_day']) == 1;

    final dailyTimes = _strings(daily['time']);
    final dailyCodes = _list(daily['weather_code']);
    final dailyMax = _list(daily['temperature_2m_max']);
    final dailyMin = _list(daily['temperature_2m_min']);
    final dailyApparentMax = _list(daily['apparent_temperature_max']);
    final dailyApparentMin = _list(daily['apparent_temperature_min']);
    final dailyHumidityMin = _list(daily['relative_humidity_2m_min']);
    final dailyPrecip = _list(daily['precipitation_sum']);
    final dailyProbability = _list(daily['precipitation_probability_max']);
    final dailySnow = _list(daily['snowfall_sum']);
    final dailyGusts = _list(daily['wind_gusts_10m_max']);

    // past_days=1 prepends yesterday's daily row. Keep today plus four days.
    final firstFuture = math.max(0, dailyTimes.length - 5);
    final days = <WeatherDay>[];
    for (var i = firstFuture; i < dailyTimes.length; i++) {
      final date = DateTime.tryParse(dailyTimes[i]);
      if (date == null) continue;
      days.add(
        WeatherDay(
          date: date,
          weatherCode: _intAt(dailyCodes, i),
          maxC: _doubleAt(dailyMax, i),
          minC: _doubleAt(dailyMin, i),
          apparentMaxC: _doubleAt(dailyApparentMax, i),
          apparentMinC: _doubleAt(dailyApparentMin, i),
          humidityMin: _doubleAt(dailyHumidityMin, i, 50),
          precipitationMm: _doubleAt(dailyPrecip, i),
          precipitationProbability: _doubleAt(dailyProbability, i),
          snowfallCm: _doubleAt(dailySnow, i),
          windGustKph: _doubleAt(dailyGusts, i),
        ),
      );
    }
    if (days.isEmpty) {
      throw const WeatherServiceException('No daily forecast returned');
    }

    final hourlyTimes = _strings(hourly['time']);
    final hourlyPressure = _list(hourly['pressure_msl']);
    var currentIndex = currentTime == null
        ? -1
        : hourlyTimes.indexOf(currentTime);
    if (currentIndex < 0 && currentTime != null) {
      // Current values can arrive on a 15-minute interval while hourly
      // values stay on the hour. Fall back to the latest hour not after now.
      final now = DateTime.tryParse(currentTime);
      if (now != null) {
        for (var i = 0; i < hourlyTimes.length; i++) {
          final time = DateTime.tryParse(hourlyTimes[i]);
          if (time != null && !time.isAfter(now)) currentIndex = i;
        }
      }
    }
    double? pressureTrend;
    if (currentIndex >= 3) {
      final previous = _numberAt(hourlyPressure, currentIndex - 3);
      if (previous != null) pressureTrend = pressure - previous;
    }

    // Only use CAPE from today onwards for the storm indicator.
    final todayStart = days.first.date;
    var maxCape = 0.0;
    final cape = _list(hourly['cape']);
    for (var i = 0; i < hourlyTimes.length; i++) {
      final time = DateTime.tryParse(hourlyTimes[i]);
      if (time == null || time.isBefore(todayStart)) continue;
      final value = _numberAt(cape, i);
      if (value != null && value > maxCape) maxCape = value;
    }

    final airCurrent = _map(air['current']);
    final aqi = _number(airCurrent['european_aqi'])?.round();
    final pollenValues = [
      'alder_pollen',
      'birch_pollen',
      'grass_pollen',
      'mugwort_pollen',
      'olive_pollen',
      'ragweed_pollen',
    ].map((key) => _number(airCurrent[key])).whereType<double>();
    final pollenMax = pollenValues.isEmpty
        ? null
        : pollenValues.reduce(math.max);
    final pollenLevel = _pollenLevel(pollenMax);

    return WeatherReport(
      location: location,
      fetchedAt: _clock(),
      temperatureC: temperature,
      apparentC: apparent,
      humidityPercent: humidity,
      pressureHpa: pressure,
      windKph: wind,
      windGustKph: gust,
      windDirectionDegrees: windDirection,
      weatherCode: code,
      isDay: isDay,
      days: days,
      pressureTrend3h: pressureTrend,
      risks: _risks(days, maxCape),
      fireRisk: _fireRisk(days.first),
      pollenLevel: pollenLevel,
      pollenMax: pollenMax,
      europeanAqi: aqi,
      pm25: _number(airCurrent['pm2_5']),
    );
  }

  List<WeatherRisk> _risks(List<WeatherDay> days, double maxCape) {
    var heat = 0;
    var cold = 0;
    var snow = 0;
    var flood = 0;
    var storm = 0;
    var wind = 0;
    for (final day in days) {
      if (day.apparentMaxC >= 32) heat = math.max(heat, 1);
      if (day.apparentMaxC >= 38) heat = 2;
      if (day.apparentMinC <= 0) cold = math.max(cold, 1);
      if (day.apparentMinC <= -10) cold = 2;
      if (day.snowfallCm >= 1) snow = math.max(snow, 1);
      if (day.snowfallCm >= 5) snow = 2;
      if (day.precipitationMm >= 30) flood = math.max(flood, 1);
      if (day.precipitationMm >= 50) flood = 2;
      if (day.weatherCode >= 95) storm = math.max(storm, 1);
      if (day.weatherCode >= 96) storm = 2;
      if (day.windGustKph >= 60) wind = math.max(wind, 1);
      if (day.windGustKph >= 90) wind = 2;
    }
    if (maxCape >= 1500 && storm == 0) storm = 1;
    return [
      WeatherRisk(kind: WeatherRiskKind.heat, level: heat),
      WeatherRisk(kind: WeatherRiskKind.cold, level: cold),
      WeatherRisk(kind: WeatherRiskKind.snow, level: snow),
      WeatherRisk(kind: WeatherRiskKind.flood, level: flood),
      WeatherRisk(kind: WeatherRiskKind.storm, level: storm),
      WeatherRisk(kind: WeatherRiskKind.wind, level: wind),
    ];
  }

  int? _pollenLevel(double? pollenMax) {
    if (pollenMax == null) return null;
    final value = pollenMax;
    if (value < 10) return 0;
    if (value < 50) return 1;
    if (value < 100) return 2;
    return 3;
  }

  int _fireRisk(WeatherDay day) {
    var score = 0;
    if (day.maxC >= 25) score++;
    if (day.maxC >= 30) score++;
    if (day.humidityMin <= 45) score++;
    if (day.humidityMin <= 30) score++;
    if (day.windGustKph >= 30) score++;
    if (day.windGustKph >= 50) score++;
    if (day.precipitationMm < 1) score++;
    if (day.precipitationMm >= 5) score = 0;
    if (score <= 1) return 0;
    if (score <= 3) return 1;
    if (score <= 5) return 2;
    return 3;
  }

  static Map<String, dynamic> _map(dynamic value) =>
      value is Map ? value.cast<String, dynamic>() : const {};
  static List<dynamic> _list(dynamic value) => value is List ? value : const [];
  static List<String> _strings(dynamic value) =>
      value is List ? value.map((e) => '$e').toList() : const [];
  static double? _number(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  static double _doubleAt(dynamic list, int index, [double fallback = 0]) {
    if (list is List && index < list.length) {
      return _number(list[index]) ?? fallback;
    }
    return fallback;
  }

  static double? _numberAt(dynamic list, int index) {
    if (list is List && index >= 0 && index < list.length) {
      return _number(list[index]);
    }
    return null;
  }

  static int _intAt(dynamic list, int index) {
    if (list is List && index < list.length) {
      final value = list[index];
      if (value is num) return value.round();
    }
    return 0;
  }

  static int _int(dynamic value) => value is num ? value.round() : 0;
  static double _requiredNumber(dynamic value, String label) {
    final number = _number(value);
    if (number == null) {
      throw WeatherServiceException('Missing $label');
    }
    return number;
  }

  @override
  void close() => _client.close();
}
