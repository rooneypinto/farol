import 'models.dart';
import 'user_preferences.dart';

/// Deterministic, explainable ranking for the demo briefing.
///
/// The first production version will live on the server and may use
/// embeddings, but the client keeps the same rules visible in one place so
/// the demo is predictable and testable.
class BriefingRank {
  const BriefingRank._();

  static List<Story> rank(
    List<Story> stories,
    UserPreferences preferences, {
    DateTime? now,
  }) {
    final reference = now ?? DateTime.now();
    final filtered = stories.where((story) {
      if (preferences.mutedSourceIds.contains(story.source.id)) return false;
      if (preferences.topics.isEmpty) return true;
      return story.topics.any(preferences.topics.contains);
    }).toList();

    filtered.sort((a, b) {
      final scoreCompare = _score(
        b,
        preferences,
        reference,
      ).compareTo(_score(a, preferences, reference));
      if (scoreCompare != 0) return scoreCompare;
      return b.publishedAt.compareTo(a.publishedAt);
    });
    return filtered;
  }

  static double score(
    Story story,
    UserPreferences preferences, {
    DateTime? now,
  }) {
    return _score(story, preferences, now ?? DateTime.now());
  }

  static double _score(Story story, UserPreferences preferences, DateTime now) {
    var value = 0.0;

    // 1. Topic affinity: each selected topic the story covers adds weight.
    value +=
        story.topics.where(preferences.topics.contains).length.clamp(0, 3) *
        2.0;

    // 2. Evidence: well-corroborated stories are preferred. High-risk stories
    //    are not promoted by the ranking, though they remain visible.
    switch (story.verification.risk) {
      case RiskLevel.low:
        value += 2.0;
      case RiskLevel.uncertain:
        value += 0.5;
      case RiskLevel.high:
        value -= 2.0;
      case RiskLevel.unassessed:
        // M1 live stories have no trust assessment yet; stay neutral.
        value += 0.0;
    }
    value += story.verification.corroboratingSources.clamp(0, 8) * 0.25;

    // 3. Freshness: stories lose weight linearly over 24 hours.
    final hoursOld =
        now.difference(story.publishedAt).inMinutes.clamp(0, 24 * 60) / 60.0;
    value += (1 - hoursOld / 24) * 1.5;

    return value;
  }
}
