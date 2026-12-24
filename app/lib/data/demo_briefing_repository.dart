import '../domain/briefing_repository.dart';
import '../domain/models.dart';
import '../l10n/farol_strings.dart';

/// Offline sample content used by the open-source demo.
///
/// Every source, story and fact-check below is fictional and uses reserved
/// `.example` domains. The texts are translated in `lib/l10n/` for pt, en, fr,
/// es, de and lb. Never present this data as real news.
class DemoBriefingRepository implements BriefingRepository {
  DemoBriefingRepository({DateTime? now}) : _now = now ?? DateTime.now();

  final DateTime _now;

  @override
  Future<BriefingSnapshot> fetchToday(String languageCode) async {
    // A tiny delay makes the loading state visible and mirrors a network call.
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final now = _now;
    final s = FarolStrings(languageCode);

    const atlas = NewsSource(
      id: 'atlas',
      name: 'Jornal do Atlântico',
      domain: 'jornaldoatlantico.example',
      reputation: 88,
      countryCode: 'PT',
    );
    const nexo = NewsSource(
      id: 'nexo',
      name: 'Nexo Tecnologia',
      domain: 'nexotec.example',
      reputation: 74,
      countryCode: 'PT',
    );
    const eco = NewsSource(
      id: 'economia',
      name: 'Economia em Foco',
      domain: 'economiaemfoco.example',
      reputation: 82,
      countryCode: 'PT',
    );
    const horizonte = NewsSource(
      id: 'horizonte',
      name: 'Rádio Horizonte',
      domain: 'radiohorizonte.example',
      reputation: 79,
      countryCode: 'PT',
    );
    const ciencia = NewsSource(
      id: 'ciencia',
      name: 'Caderno Ciência',
      domain: 'cadernociencia.example',
      reputation: 81,
      countryCode: 'PT',
    );
    const viral = NewsSource(
      id: 'viral',
      name: 'Voz Viral',
      domain: 'vozviral.example',
      reputation: 22,
      countryCode: 'PT',
    );
    const gazeta = NewsSource(
      id: 'gazeta',
      name: 'Gazeta Cultural',
      domain: 'gazetacultural.example',
      reputation: 70,
      countryCode: 'PT',
    );

    Iterable<EvidenceItem> evidence(String prefix) sync* {
      for (final n in [1, 2, 3]) {
        final label = s.t('$prefix.e$n.label');
        final detail = s.t('$prefix.e$n.detail');
        if (label != '$prefix.e$n.label') {
          yield EvidenceItem(label: label, detail: detail);
        }
      }
    }

    return BriefingSnapshot(
      isDemo: true,
      stories: [
        Story(
          id: 'energia-europa',
          title: s.t('energia.title'),
          summary: s.t('energia.summary'),
          url: 'https://example.org/farol/demo/energia-europa',
          source: atlas,
          publishedAt: now.subtract(const Duration(hours: 2)),
          topics: const ['Mundo', 'Economia', 'Ambiente'],
          readingMinutes: 4,
          verification: VerificationReport(
            risk: RiskLevel.low,
            status: FactCheckStatus.verified,
            summary: s.t('energia.verification'),
            evidence: evidence('energia').toList(),
            checkedAt: now.subtract(const Duration(hours: 1)),
            corroboratingSources: 5,
          ),
        ),
        Story(
          id: 'app-resumos-ia',
          title: s.t('app.title'),
          summary: s.t('app.summary'),
          url: 'https://example.org/farol/demo/app-resumos-ia',
          source: nexo,
          publishedAt: now.subtract(const Duration(hours: 3)),
          topics: const ['Tecnologia'],
          readingMinutes: 3,
          verification: VerificationReport(
            risk: RiskLevel.uncertain,
            status: FactCheckStatus.unverified,
            summary: s.t('app.verification'),
            evidence: evidence('app').toList(),
            checkedAt: now.subtract(const Duration(hours: 2)),
            corroboratingSources: 1,
          ),
        ),
        Story(
          id: 'inflacao-zona-euro',
          title: s.t('inflacao.title'),
          summary: s.t('inflacao.summary'),
          url: 'https://example.org/farol/demo/inflacao-zona-euro',
          source: eco,
          publishedAt: now.subtract(const Duration(hours: 5)),
          topics: const ['Economia', 'Mundo'],
          readingMinutes: 3,
          verification: VerificationReport(
            risk: RiskLevel.low,
            status: FactCheckStatus.verified,
            summary: s.t('inflacao.verification'),
            evidence: evidence('inflacao').toList(),
            checkedAt: now.subtract(const Duration(hours: 4)),
            corroboratingSources: 4,
            factCheckUrl: 'https://example.org/farol/demo/factcheck/inflacao',
          ),
        ),
        Story(
          id: 'gelo-artico-viral',
          title: s.t('gelo.title'),
          summary: s.t('gelo.summary'),
          url: 'https://example.org/farol/demo/gelo-artico-viral',
          source: viral,
          publishedAt: now.subtract(const Duration(hours: 1)),
          topics: const ['Ambiente', 'Ciência'],
          readingMinutes: 2,
          verification: VerificationReport(
            risk: RiskLevel.high,
            status: FactCheckStatus.disputed,
            summary: s.t('gelo.verification'),
            evidence: evidence('gelo').toList(),
            checkedAt: now.subtract(const Duration(minutes: 25)),
            corroboratingSources: 0,
            factCheckUrl: 'https://example.org/farol/demo/factcheck/artico',
          ),
        ),
        Story(
          id: 'sono-memoria',
          title: s.t('sono.title'),
          summary: s.t('sono.summary'),
          url: 'https://example.org/farol/demo/sono-memoria',
          source: ciencia,
          publishedAt: now.subtract(const Duration(hours: 7)),
          topics: const ['Ciência'],
          readingMinutes: 5,
          verification: VerificationReport(
            risk: RiskLevel.uncertain,
            status: FactCheckStatus.unverified,
            summary: s.t('sono.verification'),
            evidence: evidence('sono').toList(),
            checkedAt: now.subtract(const Duration(hours: 6)),
            corroboratingSources: 1,
          ),
        ),
        Story(
          id: 'festival-cinema',
          title: s.t('festival.title'),
          summary: s.t('festival.summary'),
          url: 'https://example.org/farol/demo/festival-cinema',
          source: gazeta,
          publishedAt: now.subtract(const Duration(hours: 9)),
          topics: const ['Cultura'],
          readingMinutes: 2,
          verification: VerificationReport(
            risk: RiskLevel.low,
            status: FactCheckStatus.verified,
            summary: s.t('festival.verification'),
            evidence: evidence('festival').toList(),
            checkedAt: now.subtract(const Duration(hours: 8)),
            corroboratingSources: 2,
          ),
        ),
        Story(
          id: 'cimeira-clima-rumores',
          title: s.t('cimeira.title'),
          summary: s.t('cimeira.summary'),
          url: 'https://example.org/farol/demo/cimeira-clima-rumores',
          source: horizonte,
          publishedAt: now.subtract(const Duration(hours: 4)),
          topics: const ['Mundo', 'Ambiente'],
          readingMinutes: 3,
          verification: VerificationReport(
            risk: RiskLevel.uncertain,
            status: FactCheckStatus.unverified,
            summary: s.t('cimeira.verification'),
            evidence: evidence('cimeira').toList(),
            checkedAt: now.subtract(const Duration(hours: 3)),
            corroboratingSources: 1,
          ),
        ),
      ],
    );
  }
}
