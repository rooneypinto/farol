import 'dart:convert';

import 'package:farol/domain/weather.dart';
import 'package:farol/services/weather_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Map<String, dynamic> _weatherPayload() {
  final hourlyTimes = [
    for (var hour = 0; hour <= 10; hour++)
      '2026-12-24T${hour.toString().padLeft(2, '0')}:00',
  ];
  final pressure = [1010.0, 1010.0, 1010.0, 1010.0, 1010.0, 1010.0, 1010.0];
  pressure.addAll([1015.0, 1016.0, 1017.0, 1020.0]);
  return {
    'current': {
      'time': '2026-12-24T10:15',
      'temperature_2m': 18.3,
      'apparent_temperature': 17.1,
      'relative_humidity_2m': 78,
      'pressure_msl': 1020.0,
      'wind_speed_10m': 14.0,
      'wind_gusts_10m': 32.0,
      'wind_direction_10m': 220,
      'weather_code': 2,
      'is_day': 1,
    },
    'hourly': {
      'time': hourlyTimes,
      'pressure_msl': pressure,
      'cape': [0, 100, 200, 0, 0, 0, 0, 0, 0, 0, 0],
    },
    'daily': {
      'time': [
        '2026-12-23',
        '2026-12-24',
        '2026-12-25',
        '2026-12-26',
        '2026-12-27',
        '2026-12-28',
      ],
      'weather_code': [3, 2, 96, 73, 3, 0],
      'temperature_2m_max': [8, 30, 34, 4, 9, 12],
      'temperature_2m_min': [2, 10, 12, -2, 3, 4],
      'apparent_temperature_max': [8, 30, 33, 2, 8, 11],
      'apparent_temperature_min': [1, 10, 12, -11, 2, 3],
      'relative_humidity_2m_min': [70, 20, 50, 60, 65, 70],
      'precipitation_sum': [0, 0, 35, 0, 0, 0],
      'snowfall_sum': [0, 0, 0, 6, 0, 0],
      'precipitation_probability_max': [10, 0, 80, 20, 10, 0],
      'wind_gusts_10m_max': [30, 55, 65, 30, 20, 20],
    },
  };
}

Map<String, dynamic> _airPayload() => {
  'current': {
    'european_aqi': 55,
    'pm2_5': 12.5,
    'alder_pollen': 0.0,
    'birch_pollen': 55.0,
    'grass_pollen': 2.0,
    'mugwort_pollen': 0.0,
    'olive_pollen': 0.0,
    'ragweed_pollen': 0.0,
  },
};

void main() {
  test('parses weather, air quality, pollen and derived risks', () async {
    final requests = <Uri>[];
    final client = MockClient((request) async {
      requests.add(request.url);
      if (request.url.host == 'ipapi.co') {
        return http.Response(
          jsonEncode({
            'city': 'Luxemburgo',
            'country_name': 'Luxembourg',
            'country_code': 'LU',
            'latitude': 49.61,
            'longitude': 6.13,
          }),
          200,
        );
      }
      if (request.url.host == 'api.open-meteo.com') {
        return http.Response(jsonEncode(_weatherPayload()), 200);
      }
      return http.Response(jsonEncode(_airPayload()), 200);
    });
    final service = OpenMeteoWeatherService(client: client);

    final report = await service.fetch();

    expect(report.location.city, 'Luxemburgo');
    expect(report.location.countryCode, 'LU');
    expect(report.temperatureC, 18.3);
    expect(report.apparentC, 17.1);
    expect(report.weatherCode, 2);
    expect(report.condition, WeatherCondition.partlyCloudy);
    expect(report.days, hasLength(5));
    expect(report.days.first.date, DateTime(2026, 12, 24));
    expect(report.pressureTrend3h, 5.0);
    expect(report.europeanAqi, 55);
    expect(report.airQualityLevel, 2);
    expect(report.pollenMax, 55);
    expect(report.pollenLevel, 2);
    expect(report.fireRisk, 3);

    final risks = {for (final risk in report.risks) risk.kind: risk.level};
    expect(risks[WeatherRiskKind.heat], 1);
    expect(risks[WeatherRiskKind.cold], 2);
    expect(risks[WeatherRiskKind.snow], 2);
    expect(risks[WeatherRiskKind.flood], 1);
    expect(risks[WeatherRiskKind.storm], 2);
    expect(risks[WeatherRiskKind.wind], 1);
    expect(requests, hasLength(3));
    final weatherRequest = requests.firstWhere(
      (uri) => uri.host == 'api.open-meteo.com',
    );
    expect(weatherRequest.queryParameters['past_days'], '1');
    expect(weatherRequest.queryParameters['forecast_days'], '5');
    service.close();
  });

  test('falls back to another IP provider after a rate limit', () async {
    final client = MockClient((request) async {
      if (request.url.host == 'ipapi.co') {
        return http.Response('rate limited', 429);
      }
      if (request.url.host == 'get.geojs.io') {
        return http.Response(
          jsonEncode({
            'city': 'Luxembourg',
            'country': 'Luxembourg',
            'country_code': 'LU',
            'latitude': '49.61',
            'longitude': '6.13',
          }),
          200,
        );
      }
      if (request.url.host == 'api.open-meteo.com') {
        return http.Response(jsonEncode(_weatherPayload()), 200);
      }
      return http.Response(jsonEncode(_airPayload()), 200);
    });
    final service = OpenMeteoWeatherService(client: client);

    final report = await service.fetch();

    expect(report.location.city, 'Luxembourg');
    expect(report.location.countryCode, 'LU');
    expect(report.temperatureC, 18.3);
    service.close();
  });

  test(
    'turns network and provider errors into WeatherServiceException',
    () async {
      final client = MockClient((_) async => http.Response('busy', 503));
      final service = OpenMeteoWeatherService(client: client);

      await expectLater(
        service.fetch(),
        throwsA(isA<WeatherServiceException>()),
      );
      service.close();
    },
  );
}
