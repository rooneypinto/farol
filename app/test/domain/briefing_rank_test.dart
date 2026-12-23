import 'package:farol/domain/briefing_rank.dart';
import 'package:farol/domain/models.dart';
import 'package:farol/domain/user_preferences.dart';
import 'package:flutter_test/flutter_test.dart';

Story _story({
  required String id,
  required String topic,
  required RiskLevel risk,
  required DateTime publishedAt,
  int corroboration = 0,
  String sourceId = 'source',
}) {
  return Story(
    id: id,
    title: 'História $id',
    summary: 'Resumo',
    url: 'https://example.org/$id',
    source: NewsSource(
      id: sourceId,
      name: 'Fonte $sourceId',
      domain: '$sourceId.example',
      reputation: 50,
    ),
    publishedAt: publishedAt,
    topics: [topic],
    readingMinutes: 2,
    verification: VerificationReport(
      risk: risk,
      status: risk == RiskLevel.low
          ? FactCheckStatus.verified
          : FactCheckStatus.unverified,
      summary: 'Resumo da verificação',
      evidence: const [],
      checkedAt: publishedAt,
      corroboratingSources: corroboration,
    ),
  );
}

void main() {
  final now = DateTime(2026, 12, 23, 10);

  test('filters out muted sources and unselected topics', () {
    final preferences = UserPreferences.defaults().copyWith(
      topics: {'Tecnologia'},
      mutedSourceIds: {'blocked'},
    );
    final stories = [
      _story(
        id: 'kept',
        topic: 'Tecnologia',
        risk: RiskLevel.low,
        publishedAt: now,
      ),
      _story(
        id: 'other-topic',
        topic: 'Cultura',
        risk: RiskLevel.low,
        publishedAt: now,
      ),
      _story(
        id: 'muted',
        topic: 'Tecnologia',
        risk: RiskLevel.low,
        publishedAt: now,
        sourceId: 'blocked',
      ),
    ];

    final ranked = BriefingRank.rank(stories, preferences, now: now);

    expect(ranked.map((story) => story.id), ['kept']);
  });

  test('prefers corroborated, lower-risk stories over high-risk ones', () {
    final preferences = UserPreferences.defaults().copyWith(
      topics: {'Tecnologia'},
    );
    final stories = [
      _story(
        id: 'risky',
        topic: 'Tecnologia',
        risk: RiskLevel.high,
        publishedAt: now,
      ),
      _story(
        id: 'solid',
        topic: 'Tecnologia',
        risk: RiskLevel.low,
        publishedAt: now,
        corroboration: 5,
      ),
    ];

    final ranked = BriefingRank.rank(stories, preferences, now: now);

    expect(ranked.map((story) => story.id), ['solid', 'risky']);
  });

  test('breaks equal scores by recency', () {
    final preferences = UserPreferences.defaults().copyWith(
      topics: {'Tecnologia'},
    );
    final stories = [
      _story(
        id: 'old',
        topic: 'Tecnologia',
        risk: RiskLevel.uncertain,
        publishedAt: now.subtract(const Duration(hours: 10)),
      ),
      _story(
        id: 'new',
        topic: 'Tecnologia',
        risk: RiskLevel.uncertain,
        publishedAt: now,
      ),
    ];

    final ranked = BriefingRank.rank(stories, preferences, now: now);

    expect(ranked.map((story) => story.id), ['new', 'old']);
  });

  test('scores are higher for selected topics', () {
    final story = _story(
      id: 'story',
      topic: 'Ciência',
      risk: RiskLevel.low,
      publishedAt: now,
    );
    final muted = UserPreferences.defaults().copyWith(topics: {});
    final selected = UserPreferences.defaults().copyWith(topics: {'Ciência'});

    expect(
      BriefingRank.score(story, selected, now: now),
      greaterThan(BriefingRank.score(story, muted, now: now)),
    );
  });
}
