import '../domain/briefing_repository.dart';
import '../domain/models.dart';

/// Offline sample content used by the open-source demo.
///
/// Every source, story and fact-check below is fictional and uses reserved
/// `.example` domains. The dates are generated relative to "now" so the demo
/// always looks like a fresh daily briefing. Never present this data as real
/// news.
class DemoBriefingRepository implements BriefingRepository {
  DemoBriefingRepository({DateTime? now}) : _now = now ?? DateTime.now();

  final DateTime _now;

  @override
  Future<BriefingSnapshot> fetchToday() async {
    // A tiny delay makes the loading state visible and mirrors a network call.
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final now = _now;

    const atlas = NewsSource(
      id: 'atlas',
      name: 'Jornal do Atlântico',
      domain: 'jornaldoatlantico.example',
      reputation: 88,
    );
    const nexo = NewsSource(
      id: 'nexo',
      name: 'Nexo Tecnologia',
      domain: 'nexotec.example',
      reputation: 74,
    );
    const eco = NewsSource(
      id: 'economia',
      name: 'Economia em Foco',
      domain: 'economiaemfoco.example',
      reputation: 82,
    );
    const horizonte = NewsSource(
      id: 'horizonte',
      name: 'Rádio Horizonte',
      domain: 'radiohorizonte.example',
      reputation: 79,
    );
    const ciencia = NewsSource(
      id: 'ciencia',
      name: 'Caderno Ciência',
      domain: 'cadernociencia.example',
      reputation: 81,
    );
    const viral = NewsSource(
      id: 'viral',
      name: 'Voz Viral',
      domain: 'vozviral.example',
      reputation: 22,
    );
    const gazeta = NewsSource(
      id: 'gazeta',
      name: 'Gazeta Cultural',
      domain: 'gazetacultural.example',
      reputation: 70,
    );

    return BriefingSnapshot(
      isDemo: true,
      stories: [
        Story(
          id: 'energia-europa',
          title: 'Europa fecha acordo para acelerar a energia limpa até 2040',
          summary:
              'Os Estados-membros chegaram a um entendimento sobre metas comuns e '
              'fundos para regiões ainda dependentes de combustíveis fósseis. O '
              'texto final segue agora para votação.',
          url: 'https://example.org/farol/demo/energia-europa',
          source: atlas,
          publishedAt: now.subtract(const Duration(hours: 2)),
          topics: const ['Mundo', 'Economia', 'Ambiente'],
          readingMinutes: 4,
          verification: VerificationReport(
            risk: RiskLevel.low,
            status: FactCheckStatus.verified,
            summary:
                'Os factos principais são confirmados por várias redações '
                'independentes e pelo documento oficial.',
            evidence: const [
              EvidenceItem(
                label: '5 redações independentes',
                detail:
                    'O acordo foi noticiado por cinco meios nacionais e '
                    'internacionais, incluindo duas agências de notícias.',
              ),
              EvidenceItem(
                label: 'Documento oficial',
                detail:
                    'O texto está publicado no site do Conselho da UE e o Farol '
                    'confirmou a ligação.',
              ),
              EvidenceItem(
                label: 'Sem contradição conhecida',
                detail:
                    'Não foi encontrada nenhuma verificação que contrarie os '
                    'factos principais.',
              ),
            ],
            checkedAt: now.subtract(const Duration(hours: 1)),
            corroboratingSources: 5,
          ),
        ),
        Story(
          id: 'app-resumos-ia',
          title:
              'App promete resumir notícias com IA e já soma um milhão de downloads',
          summary:
              'A empresa diz que a ferramenta condensa artigos em segundos. Os '
              'números de utilizadores e o funcionamento do modelo não foram '
              'confirmados de forma independente.',
          url: 'https://example.org/farol/demo/app-resumos-ia',
          source: nexo,
          publishedAt: now.subtract(const Duration(hours: 3)),
          topics: const ['Tecnologia'],
          readingMinutes: 3,
          verification: VerificationReport(
            risk: RiskLevel.uncertain,
            status: FactCheckStatus.unverified,
            summary:
                'A notícia baseia-se no comunicado da própria empresa. Não há '
                'confirmação independente nem metodologia pública.',
            evidence: const [
              EvidenceItem(
                label: 'Comunicação da empresa',
                detail:
                    'Os números vêm de um comunicado da empresa e não foram '
                    'confirmados por terceiros.',
              ),
              EvidenceItem(
                label: 'Sem metodologia pública',
                detail:
                    'A empresa não detalhou como os resumos são gerados nem como '
                    'os erros são corrigidos.',
              ),
              EvidenceItem(
                label: 'Fonte única',
                detail: 'Nenhuma outra redação confirmou os números até agora.',
              ),
            ],
            checkedAt: now.subtract(const Duration(hours: 2)),
            corroboratingSources: 1,
          ),
        ),
        Story(
          id: 'inflacao-zona-euro',
          title: 'Inflação na zona euro desce pelo terceiro mês consecutivo',
          summary:
              'A estimativa rápida do Eurostat aponta para uma descida '
              'influenciada pelos preços da energia e dos bens alimentares.',
          url: 'https://example.org/farol/demo/inflacao-zona-euro',
          source: eco,
          publishedAt: now.subtract(const Duration(hours: 5)),
          topics: const ['Economia', 'Mundo'],
          readingMinutes: 3,
          verification: VerificationReport(
            risk: RiskLevel.low,
            status: FactCheckStatus.verified,
            summary:
                'Os números coincidem com a publicação estatística oficial e '
                'com o relato de outras redações.',
            evidence: const [
              EvidenceItem(
                label: 'Dados oficiais',
                detail:
                    'A estimativa está publicada no portal de estatísticas da '
                    'União Europeia, ligado a partir da notícia original.',
              ),
              EvidenceItem(
                label: '4 redações independentes',
                detail:
                    'Quatro meios económicos noticiam os mesmos valores e o '
                    'mesmo período de referência.',
              ),
              EvidenceItem(
                label: 'Verificação disponível',
                detail:
                    'Uma agência de verificação confirmou os números e as '
                    'comparações usadas no título.',
              ),
            ],
            checkedAt: now.subtract(const Duration(hours: 4)),
            corroboratingSources: 4,
            factCheckUrl: 'https://example.org/farol/demo/factcheck/inflacao',
          ),
        ),
        Story(
          id: 'gelo-artico-viral',
          title:
              'Vídeo viral afirma que o gelo do Ártico desapareceu em 24 horas',
          summary:
              'Uma publicação muito partilhada usa imagens de satélite para '
              'defender que a calota polar derreteu de um dia para o outro. '
              'Especialistas e agências de verificação dizem que é falso.',
          url: 'https://example.org/farol/demo/gelo-artico-viral',
          source: viral,
          publishedAt: now.subtract(const Duration(hours: 1)),
          topics: const ['Ambiente', 'Ciência'],
          readingMinutes: 2,
          verification: VerificationReport(
            risk: RiskLevel.high,
            status: FactCheckStatus.disputed,
            summary:
                'A alegação central já foi desmentida. As imagens são antigas e '
                'o título usa linguagem sensacionalista.',
            evidence: const [
              EvidenceItem(
                label: 'Fact-check: falso',
                detail:
                    'Agências de verificação confirmaram que as imagens são de '
                    '2019 e mostram outra região do Ártico.',
              ),
              EvidenceItem(
                label: 'Sem corroboração',
                detail:
                    'Nenhuma redação credível publicou a mesma afirmação sobre '
                    'um desaparecimento em 24 horas.',
              ),
              EvidenceItem(
                label: 'Sinais de alarme',
                detail:
                    'O texto não indica autor nem data e usa linguagem '
                    'alarmista no título.',
              ),
            ],
            checkedAt: now.subtract(const Duration(minutes: 25)),
            corroboratingSources: 0,
            factCheckUrl: 'https://example.org/farol/demo/factcheck/artico',
          ),
        ),
        Story(
          id: 'sono-memoria',
          title:
              'Estudo sugere ligação entre sono irregular e perda de memória',
          summary:
              'Uma equipa de investigadores encontrou uma associação entre '
              'horários de sono irregulares e quebras de desempenho em testes '
              'de memória. O trabalho ainda não foi revisto por pares.',
          url: 'https://example.org/farol/demo/sono-memoria',
          source: ciencia,
          publishedAt: now.subtract(const Duration(hours: 7)),
          topics: const ['Ciência'],
          readingMinutes: 5,
          verification: VerificationReport(
            risk: RiskLevel.uncertain,
            status: FactCheckStatus.unverified,
            summary:
                'O estudo existe, mas está em pré-publicação e não estabelece '
                'uma relação de causa e efeito.',
            evidence: const [
              EvidenceItem(
                label: 'Pré-publicação',
                detail:
                    'O artigo ainda não foi revisto por pares; os autores '
                    'descrevem-no como exploratório.',
              ),
              EvidenceItem(
                label: 'Sem consenso',
                detail:
                    'Outros investigadores pedem cautela antes de generalizar '
                    'os resultados.',
              ),
              EvidenceItem(
                label: 'Fonte identificada',
                detail:
                    'O artigo científico está ligado a partir da notícia '
                    'original.',
              ),
            ],
            checkedAt: now.subtract(const Duration(hours: 6)),
            corroboratingSources: 1,
          ),
        ),
        Story(
          id: 'festival-cinema',
          title:
              'Festival de cinema anuncia programação dedicada a novos realizadores',
          summary:
              'A seleção inclui estreias de curtas-metragens de oito países e '
              'uma secção competitiva aberta a projetos estudantis.',
          url: 'https://example.org/farol/demo/festival-cinema',
          source: gazeta,
          publishedAt: now.subtract(const Duration(hours: 9)),
          topics: const ['Cultura'],
          readingMinutes: 2,
          verification: VerificationReport(
            risk: RiskLevel.low,
            status: FactCheckStatus.verified,
            summary:
                'A programação está publicada no site oficial do festival e foi '
                'confirmada por outros meios culturais.',
            evidence: const [
              EvidenceItem(
                label: 'Programação oficial',
                detail:
                    'A lista de filmes e as datas estão no site do festival, '
                    'ligado a partir da notícia original.',
              ),
              EvidenceItem(
                label: '2 redações independentes',
                detail:
                    'Dois meios culturais confirmaram a seleção e a abertura '
                    'da secção competitiva.',
              ),
            ],
            checkedAt: now.subtract(const Duration(hours: 8)),
            corroboratingSources: 2,
          ),
        ),
        Story(
          id: 'cimeira-clima-rumores',
          title:
              'Rumores sobre nova cimeira climática circulam sem confirmação oficial',
          summary:
              'Mensagens partilhadas em redes sociais falam de uma reunião de '
              'emergência na próxima semana, mas não há comunicado oficial que '
              'a confirme.',
          url: 'https://example.org/farol/demo/cimeira-clima-rumores',
          source: horizonte,
          publishedAt: now.subtract(const Duration(hours: 4)),
          topics: const ['Mundo', 'Ambiente'],
          readingMinutes: 3,
          verification: VerificationReport(
            risk: RiskLevel.uncertain,
            status: FactCheckStatus.unverified,
            summary:
                'As fontes oficiais consultadas não confirmam nem desmentem a '
                'reunião. A informação baseia-se em fontes secundárias.',
            evidence: const [
              EvidenceItem(
                label: 'Sem confirmação oficial',
                detail:
                    'Nem o gabinete de imprensa nem as organizações envolvidas '
                    'publicaram um comunicado sobre a suposta cimeira.',
              ),
              EvidenceItem(
                label: 'Fonte secundária',
                detail:
                    'A notícia cita uma mensagem partilhada em redes sociais, '
                    'sem identificar a origem original.',
              ),
            ],
            checkedAt: now.subtract(const Duration(hours: 3)),
            corroboratingSources: 1,
          ),
        ),
      ],
    );
  }
}
