/// Core domain models for Farol.
///
/// The app intentionally keeps these types free of Flutter and storage
/// concerns so a future API client and the current demo repository can both
/// produce the same objects.
library;

/// How risky a story looks based on the evidence currently available.
///
/// This is a *signal*, not a verdict. See `docs/TRUST_MODEL.md`.
///
/// [unassessed] is used by M1 live feeds until the trust pipeline exists.
enum RiskLevel { low, uncertain, high, unassessed }

/// The state of independent verification for a story or its main claim.
enum FactCheckStatus { verified, unverified, disputed, opinion }

/// A publisher or feed that a story came from.
class NewsSource {
  const NewsSource({
    required this.id,
    required this.name,
    required this.domain,
    required this.reputation,
    this.countryCode,
  });

  factory NewsSource.fromJson(Map<String, dynamic> json) {
    return NewsSource(
      id: json['id'] as String,
      name: json['name'] as String,
      domain: json['domain'] as String,
      reputation: (json['reputation'] as num?)?.toInt(),
      countryCode: json['countryCode'] as String?,
    );
  }

  final String id;
  final String name;
  final String domain;

  /// Curated reputation score between 0 and 100 (0 unknown, 100 excellent).
  /// Null means the source has not been assessed yet (M1 live feeds).
  final int? reputation;

  /// ISO 3166-1 alpha-2 country code for the publisher's editorial country.
  /// Older snapshots and local test fixtures may omit it.
  final String? countryCode;
}

/// A single traceable reason behind a [VerificationReport].
class EvidenceItem {
  const EvidenceItem({required this.label, required this.detail, this.url});

  factory EvidenceItem.fromJson(Map<String, dynamic> json) {
    return EvidenceItem(
      label: json['label'] as String,
      detail: json['detail'] as String,
      url: json['url'] as String?,
    );
  }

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

  factory VerificationReport.fromJson(Map<String, dynamic> json) {
    final rawEvidence = json['evidence'];
    return VerificationReport(
      risk: RiskLevel.values.firstWhere(
        (value) => value.name == json['risk'],
        orElse: () => RiskLevel.unassessed,
      ),
      status: FactCheckStatus.values.firstWhere(
        (value) => value.name == json['status'],
        orElse: () => FactCheckStatus.unverified,
      ),
      summary: json['summary'] as String? ?? '',
      evidence: rawEvidence is List
          ? rawEvidence
                .whereType<Map<String, dynamic>>()
                .map(EvidenceItem.fromJson)
                .toList()
          : const [],
      checkedAt: DateTime.parse(json['checkedAt'] as String),
      corroboratingSources:
          (json['corroboratingSources'] as num?)?.toInt() ?? 0,
      factCheckUrl: json['factCheckUrl'] as String?,
    );
  }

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

  factory Story.fromJson(Map<String, dynamic> json) {
    return Story(
      id: json['id'] as String,
      title: json['title'] as String,
      summary: json['summary'] as String? ?? '',
      url: json['url'] as String,
      source: NewsSource.fromJson(json['source'] as Map<String, dynamic>),
      publishedAt: DateTime.parse(json['publishedAt'] as String),
      topics: (json['topics'] as List?)?.cast<String>() ?? const [],
      readingMinutes: (json['readingMinutes'] as num?)?.toInt() ?? 1,
      isOpinion: json['isOpinion'] == true,
      verification: VerificationReport.fromJson(
        json['verification'] as Map<String, dynamic>,
      ),
    );
  }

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
