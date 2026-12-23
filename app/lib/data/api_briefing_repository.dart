import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/briefing_repository.dart';
import '../domain/models.dart';

/// Error raised when the Farol API cannot be reached or returns bad data.
class BriefingApiException implements Exception {
  const BriefingApiException(this.message);

  final String message;

  @override
  String toString() => 'BriefingApiException: $message';
}

/// Fetches real stories from the Farol API (`GET /v1/briefings/today`).
class ApiBriefingRepository implements BriefingRepository {
  ApiBriefingRepository({required String baseUrl, http.Client? client})
    : _base = Uri.parse(baseUrl.endsWith('/') ? baseUrl : '$baseUrl/'),
      _client = client ?? http.Client();

  final Uri _base;
  final http.Client _client;

  @override
  Future<BriefingSnapshot> fetchToday(String languageCode) async {
    final code = languageCode.split('-').first.toLowerCase();
    final uri = _base
        .resolve('v1/briefings/$code/today')
        .replace(queryParameters: const {'limit': '100'});

    late http.Response response;
    try {
      response = await _client
          .get(
            uri,
            headers: {
              'Accept': 'application/json',
              'Accept-Language': languageCode,
            },
          )
          .timeout(const Duration(seconds: 12));
    } on Exception catch (error) {
      throw BriefingApiException('Falha de rede: $error');
    }

    if (response.statusCode != 200) {
      throw BriefingApiException('A API respondeu ${response.statusCode}.');
    }

    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Esperava um objeto JSON.');
      }
      final rawStories = decoded['stories'];
      if (rawStories is! List) {
        throw const FormatException('Lista de histórias em falta.');
      }
      final stories = rawStories
          .whereType<Map<String, dynamic>>()
          .map(Story.fromJson)
          .toList();
      return BriefingSnapshot(
        stories: stories,
        isDemo: decoded['isDemo'] == true,
      );
    } on BriefingApiException {
      rethrow;
    } catch (error) {
      throw BriefingApiException('Resposta inválida: $error');
    }
  }

  void close() {
    _client.close();
  }
}

/// Tries the real API first and falls back to bundled demo content when the
/// server is unreachable. The returned snapshot's [BriefingSnapshot.isDemo]
/// flag keeps the UI honest about which source is being shown.
class FallbackBriefingRepository implements BriefingRepository {
  const FallbackBriefingRepository({
    required this.primary,
    required this.fallback,
  });

  final BriefingRepository primary;
  final BriefingRepository fallback;

  @override
  Future<BriefingSnapshot> fetchToday(String languageCode) async {
    try {
      return await primary.fetchToday(languageCode);
    } catch (_) {
      return await fallback.fetchToday(languageCode);
    }
  }
}
