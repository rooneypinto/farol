import 'dart:convert';

import 'package:farol/data/api_briefing_repository.dart';
import 'package:farol/data/demo_briefing_repository.dart';
import 'package:farol/domain/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Map<String, dynamic> _briefingJson() => {
  'generatedAt': '2026-12-23T16:00:00+00:00',
  'isDemo': false,
  'stories': [
    {
      'id': 'story-1',
      'title': 'Acordo energético europeu avança',
      'summary': 'Resumo real de teste.',
      'url': 'https://example.org/story-1',
      'source': {
        'id': 'observador',
        'name': 'Observador',
        'domain': 'observador.pt',
        'countryCode': 'PT',
        'reputation': null,
      },
      'publishedAt': '2026-12-23T14:00:00+00:00',
      'topics': ['Economia', 'Tecnologia'],
      'readingMinutes': 3,
      'isOpinion': false,
      'verification': {
        'risk': 'unassessed',
        'status': 'unverified',
        'summary': 'Ainda não avaliada.',
        'evidence': [
          {
            'label': 'Fonte identificada',
            'detail': 'Observador (observador.pt)',
            'url': null,
          },
        ],
        'checkedAt': '2026-12-23T16:00:00+00:00',
        'corroboratingSources': 2,
        'factCheckUrl': null,
      },
    },
  ],
};

void main() {
  test(
    'parses API JSON including null reputation and unassessed risk',
    () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/v1/briefings/en/today');
        expect(request.url.queryParameters['limit'], '100');
        expect(request.headers['accept-language'], 'en');
        return http.Response.bytes(
          utf8.encode(jsonEncode(_briefingJson())),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });
      final repository = ApiBriefingRepository(
        baseUrl: 'http://127.0.0.1:8000',
        client: client,
      );

      final snapshot = await repository.fetchToday('en');

      expect(snapshot.isDemo, isFalse);
      expect(snapshot.stories, hasLength(1));
      final story = snapshot.stories.single;
      expect(story.title, 'Acordo energético europeu avança');
      expect(story.source.name, 'Observador');
      expect(story.source.countryCode, 'PT');
      expect(story.source.reputation, isNull);
      expect(story.topics, ['Economia', 'Tecnologia']);
      expect(story.publishedAt, DateTime.utc(2026, 12, 23, 14));
      expect(story.verification.risk, RiskLevel.unassessed);
      expect(story.verification.status, FactCheckStatus.unverified);
      expect(story.verification.corroboratingSources, 2);
      expect(story.verification.evidence.single.label, 'Fonte identificada');
    },
  );

  test('throws a BriefingApiException on non-200 responses', () async {
    final repository = ApiBriefingRepository(
      baseUrl: 'http://127.0.0.1:1',
      client: MockClient((_) async => http.Response('unavailable', 503)),
    );

    await expectLater(
      repository.fetchToday('en'),
      throwsA(isA<BriefingApiException>()),
    );
  });

  test('throws a BriefingApiException on invalid JSON', () async {
    final repository = ApiBriefingRepository(
      baseUrl: 'http://127.0.0.1:8000',
      client: MockClient((_) async => http.Response('not json', 200)),
    );

    await expectLater(
      repository.fetchToday('en'),
      throwsA(isA<BriefingApiException>()),
    );
  });

  test('falls back to demo data when the API fails', () async {
    final repository = FallbackBriefingRepository(
      primary: ApiBriefingRepository(
        baseUrl: 'http://127.0.0.1:1',
        client: MockClient((_) async => http.Response('down', 503)),
      ),
      fallback: DemoBriefingRepository(now: DateTime(2026, 12, 23, 9)),
    );

    final snapshot = await repository.fetchToday('en');

    expect(snapshot.isDemo, isTrue);
    expect(snapshot.stories, isNotEmpty);
  });
}
