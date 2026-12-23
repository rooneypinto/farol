/// Core domain models for Farol.
///
/// The app intentionally keeps these types free of Flutter and storage
/// concerns so a future API client and the current demo repository can both
/// produce the same objects.
library;

/// How risky a story looks based on the evidence currently available.
///
/// This is a *signal*, not a verdict. See `docs/TRUST_MODEL.md`.
enum RiskLevel { low, uncertain, high }

/// The state of independent verification for a story or its main claim.
enum FactCheckStatus { verified, unverified, disputed, opinion }

/// A publisher or feed that a story came from.
class NewsSource {
  const NewsSource({
    required this.id,
    required this.name,
    required this.domain,
    required this.reputation,
  });

  final String id;
  final String name;
  final String domain;

  /// Curated reputation score between 0 and 100 (0 unknown, 100 excellent).
  final int reputation;
}

/// A single traceable reason behind a [VerificationReport].
class EvidenceItem {
  const EvidenceItem({required this.label, required this.detail, this.url});

  final String label;
  final String detail;
  final String? url;
}

/// Explainable trust assessment attached to a [Story].
class VerificationReport {
  const VerificationReport({
    required this.risk,
    required this.status,
    required this.summary,
    required this.evidence,
    required this.checkedAt,
    required this.corroboratingSources,
    this.factCheckUrl,
  });

  final RiskLevel risk;
  final FactCheckStatus status;
  final String summary;
  final List<EvidenceItem> evidence;
  final DateTime checkedAt;

  /// Number of independent outlets reporting the same story or claim.
  final int corroboratingSources;

  /// Link to an external fact-check when one exists.
  final String? factCheckUrl;
}

/// One article in the daily briefing.
class Story {
  const Story({
    required this.id,
    required this.title,
    required this.summary,
    required this.url,
    required this.source,
    required this.publishedAt,
    required this.topics,
    required this.readingMinutes,
    required this.verification,
    this.isOpinion = false,
  });

  final String id;
  final String title;
  final String summary;
  final String url;
  final NewsSource source;
  final DateTime publishedAt;
  final List<String> topics;
  final int readingMinutes;
  final VerificationReport verification;
  final bool isOpinion;
}
