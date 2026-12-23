<p align="center">
  <img src="./assets/preview.svg" alt="Farol — O seu briefing diário, com procedência, contexto e voz." width="100%" />
</p>

# Farol — O seu briefing diário, com procedência, contexto e voz

> **Uma app de briefing diário de notícias, gratuita, open-source e privada**
> para iOS, Android, macOS e Windows. Notícias reais de feeds RSS,
> procedência à vista, confiança explicável, voz nativa no dispositivo e uma
> interface calma — sem conta, anúncios ou tracking.

[![CI](https://github.com/rooneypinto/farol/actions/workflows/ci.yml/badge.svg)](https://github.com/rooneypinto/farol/actions/workflows/ci.yml)
[![Release v0.2.0](https://img.shields.io/badge/Release-v0.2.0-10b981.svg)](https://github.com/rooneypinto/farol/releases/latest)
[![Website](https://img.shields.io/badge/Website-Demonstra%C3%A7%C3%A3o%20interativa-8b5cf6?logo=githubpages&logoColor=white)](https://rooneypinto.github.io/farol/)
[![Plataformas](https://img.shields.io/badge/Plataformas-iOS%20%7C%20Android%20%7C%20macOS%20%7C%20Windows-5eead4.svg)](#arranque-r%C3%A1pido)
[![Flutter](https://img.shields.io/badge/Feito%20com-Flutter-0D5C55?logo=flutter&logoColor=white)](https://flutter.dev)
[![Privacidade: local-first](https://img.shields.io/badge/Privacidade-local--first-34d399.svg)](docs/PRIVACY.md)
[![Testes: 33](https://img.shields.io/badge/Testes-19%20Flutter%20%2B%2014%20API-0D5C55)](https://github.com/rooneypinto/farol/actions/workflows/ci.yml)
[![Stars](https://img.shields.io/github/stars/rooneypinto/farol?style=social)](https://github.com/rooneypinto/farol/stargazers)
[![Licença: MIT](https://img.shields.io/badge/Licen%C3%A7a-MIT-blue.svg)](LICENSE)

> *Feito com agentes de IA, supervisionado por [Rooney Pinto](https://github.com/rooneypinto).*

**Website & demonstração interativa:** [`https://rooneypinto.github.io/farol/`](https://rooneypinto.github.io/farol/) · **Código do site:** [`docs/index.html`](./docs/index.html) · **English:** [`README.md`](./README.md) · **Docs:** [Produto](docs/PRODUCT.md) · [Arquitetura](docs/ARCHITECTURE.md) · [Modelo de confiança](docs/TRUST_MODEL.md) · [Roteiro](ROADMAP.md)

O Farol é uma app de briefing diário de notícias, de código aberto: escolhe
um conjunto pequeno e calmo de histórias para o dia, mostra a origem de cada
uma, explica as evidências por trás de um sinal de risco — em vez de fingir
emitir veredictos de verdade — e lê o briefing em voz alta com a voz nativa do
dispositivo.

Um único código Flutter para **iOS, Android, macOS e Windows**.

> [!IMPORTANT]
> **Estado honesto.** O repositório tem agora duas partes: um cliente Flutter
> polido (M0) e uma **API de referência para recolha RSS + briefing** (M1). A
> app corre com conteúdo de demonstração fictício, ou com notícias reais quando
> compilada com `--dart-define=FAROL_API_BASE_URL=http://127.0.0.1:8000`.
> Nas histórias reais o estado é explicitamente **"Não avaliado"**: o pipeline
> de confiança (cruzamento com fact-checks, risco calibrado) ainda é M2. Não
> há implantação de produção. Todas as fontes, histórias e fact-checks da demo
> são fictícios e usam domínios `.example` reservados. Ver o
> [roteiro](ROADMAP.md).

## Ecrãs da app

![Farol no desktop com notícias reais de feeds RSS](docs/assets/screenshots/desktop-live.png)

<p align="center">
  <img src="docs/assets/screenshots/mobile-live.png" width="360" alt="Farol num telemóvel com notícias reais de feeds RSS" />
</p>

## Porquê o Farol?

Os feeds otimizam a atenção. Os "detetores de fake news" reduzem a confiança a
uma pontuação opaca. O Farol segue outro caminho:

- **Um briefing, não um feed.** Poucas histórias, escolhidas para os seus
  temas, ordenadas por relevância, atualidade e corroboração.
- **Procedência desde o primeiro ecrã.** Fonte, domínio, data e ligação ao
  artigo original sempre à vista.
- **Evidência antes de veredicto.** Cada história tem um sinal de risco
  explicável (`Risco baixo`, `Incerto`, `Risco elevado` ou `Não avaliado`) com
  os factos que conhecemos, os que faltam e a data da avaliação. Nunca é
  apresentado como uma máquina da verdade.
- **O áudio é parte central.** Ouça o resumo do dia ou um artigo, com controlo
  de velocidade, usando text-to-speech do próprio dispositivo. Nenhum áudio
  sai do aparelho.
- **Calmo e privado por defeito.** Sem conta, sem anúncios, sem tracking. As
  preferências ficam guardadas localmente.

## O que já funciona

| | Estado |
|---|---|
| Interface responsiva (móvel e desktop em duas colunas) | ✅ |
| Briefing diário com ranking e destaque de resumo | ✅ |
| Procedência: fonte, domínio, atualidade, tempo de leitura, ligação à fonte | ✅ |
| Painel de confiança explicável: estado, risco, evidências, aviso metodológico | ✅ |
| Preferências: temas, fontes excluídas, velocidade da voz, tema claro/escuro/sistema | ✅ (guarda local) |
| Text-to-speech nativo: briefing, artigos, pausa/retomar/parar | ✅ (`flutter_tts`) |
| Repositório de demonstração claramente fictício | ✅ |
| Recolha RSS real de 5 fontes públicas pt-PT, deduplicação por URL canónica e clusters lexicais | ✅ API de referência |
| Serviço FastAPI: briefing rankeado, detalhe, fontes, saúde das fontes, confiança `unassessed` | ✅ 14 testes de API |
| Repositório HTTP Flutter com fallback automático para demo identificada | ✅ (`--dart-define=FAROL_API_BASE_URL=…`) |
| Testes Flutter (domínio, estado, parsing de API, widgets móvel e desktop) | ✅ 19 testes |
| Marca: ícone original, tipografia editorial, temas claro/escuro | ✅ |
| Pipeline de confiança real (fact-checks, risco calibrado), contas, notificações | ⏳ [Roteiro](ROADMAP.md) |
| Publicação nas lojas e instaladores | ⏳ [Roteiro](ROADMAP.md) |

## Arranque rápido

Requisitos: **Flutter SDK** estável recente (a app declara Dart `^3.12.2`) e
as ferramentas de cada plataforma:

- iOS/macOS: macOS com Xcode e CocoaPods
- Android: Android Studio / Android SDK
- Windows: Visual Studio 2022 com "Desktop development with C++"
- Os testes e a demonstração correm em qualquer sistema suportado.

```bash
git clone https://github.com/rooneypinto/farol.git
cd farol/app

flutter pub get
flutter run          # escolha um dispositivo, ou -d macos / -d ios / -d android / -d windows
```

Verificações usadas no CI:

```bash
cd farol/app
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

Experimente **Ouvir briefing** no cartão principal, ou abra uma história e use
o botão **Ouvir** na barra inferior. O feed, as fontes e os fact-checks são
fictícios; a etiqueta `DEMO` está sempre visível.

### Correr com notícias reais (API de referência M1)

Requer Python 3.11+. Detalhes de fontes, agendamento e endpoints em
[services/api/README.md](services/api/README.md).

```bash
# Terminal 1 — recolher os feeds RSS públicos e iniciar a API
cd services/api
python3.11 -m venv .venv && source .venv/bin/activate
pip install -e ".[dev]"
python -m farol_api.ingest
uvicorn farol_api.main:create_app --factory --host 127.0.0.1 --port 8000

# Terminal 2 — apontar a app Flutter à API
cd app
flutter run --dart-define=FAROL_API_BASE_URL=http://127.0.0.1:8000
```

O emulador Android acede ao anfitrião em `http://10.0.2.2:8000`; em
dispositivos físicos use um endereço da rede local ou um túnel HTTPS. HTTP
local só é permitido em compilações de debug. Sem o dart-define a app usa a
demo; se a API configurada estiver inacessível, cai para a demo e mantém a
etiqueta `DEMO` visível.

Verificações da API:

```bash
cd services/api
ruff check .
ruff format --check .
python -m pytest
```

## Arquitetura em resumo

```
┌───────────────────────────── App Flutter ──────────────────────────┐
│  Apresentação   briefing · artigo · preferências                   │
│  Estado         FarolAppState (ChangeNotifier)                     │
│  Domínio        modelos · regras de ranking · preferências         │
│  Dados          BriefingRepository → API → fallback demo           │
│  Serviços       SpeechService → TTS nativo · shared_preferences    │
└────────────────────────────────────────────────────────────────────┘
                         │ GET /v1/briefings/today
                         ▼
┌──────────────── services/api — referência M1 ──────────────────────┐
│  FastAPI · SQLite · httpx · feedparser                             │
│  feeds RSS públicos → normalizar → dedupe URL → clusters           │
│  ranking por temas, atualidade e corroboração                      │
│  confiança: unassessed / unverified (pipeline M2 pendente)         │
└────────────────────────────────────────────────────────────────────┘
```

O cliente está construído atrás de fronteiras (`BriefingRepository`,
`PreferencesStore`, `SpeechService`), o que permite o repositório HTTP M1 e o
fallback demo coexisterem sem alterar a UI. O plano completo, com o contrato
de API de produção, está em [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

### Estrutura do projeto

```
farol/
├── app/                      Aplicação Flutter (todas as plataformas)
│   ├── lib/
│   │   ├── core/             tema, etiquetas e datas
│   │   ├── data/             repositórios API + demo, preferências
│   │   ├── domain/           modelos, ranking, preferências, portas
│   │   ├── services/         serviço de TTS nativo
│   │   ├── state/            estado da aplicação e casos de uso
│   │   └── ui/               briefing, artigo, preferências, widgets
│   ├── assets/               fontes (OFL), ícones da marca
│   └── test/                 testes unitários e de widgets
├── assets/                   banner do README, logótipo e social preview
├── docs/                     produto, arquitetura, confiança, privacidade, website
├── services/api/             recolha RSS + serviço FastAPI de referência (M1)
├── tools/                    geradores dos ícones e do social preview
├── ROADMAP.md                marcos, critérios de aceitação e não-objetivos
└── .github/                  CI, modelos de issues e PRs
```

## O modelo de confiança em um minuto

O Farol **não** diz "isto é 73% fake". O protótipo já mostra a forma da
avaliação futura:

| Sinal de risco | Significado no produto | Exemplo na demo |
|---|---|---|
| `Não avaliado` | História real M1 ainda sem avaliação de confiança — neutro, nunca um julgamento | notícias RSS reais |
| `Risco baixo` | Factos centrais confirmados por várias redações independentes e/ou documentos oficiais | acordo energético europeu |
| `Incerto` | A fonte existe mas falta verificação independente, ou é um rumor/pré-publicação | app de resumos com IA |
| `Risco elevado` | Uma alegação central é contestada por fact-checkers, ou assenta em publicações anónimas e linguagem sensacionalista | vídeo viral sobre o gelo do Ártico |

Cada avaliação inclui o estado explícito (`Factos corroborados`, `Sem
verificação independente`, `Contestado por fact-checkers`, `Opinião`), a lista
de evidências, a hora da verificação e o aviso de que é um indicador
automático e explicável — não um veredicto. Política completa, plano de
avaliação e ética em [docs/TRUST_MODEL.md](docs/TRUST_MODEL.md).

## Roteiro

- **M0 — Protótipo open-source** ✅: app nas quatro plataformas, procedência,
  painel de confiança, preferências, TTS, testes, CI e documentação.
- **M1 — Notícias reais e API de referência** 🟡: recolha RSS pública de 5
  fontes pt-PT, normalização, deduplicação por URL canónica, clusters lexicais,
  ranking, saúde das fontes, repositório HTTP Flutter com fallback e 14 testes
  de API. Falta: adaptador Postgres/pgvector, API de notícias licenciada,
  painel de saúde das fontes e endurecimento para produção.
- **M2 — Camada de confiança**: cruzamento com fact-checks, corroboração,
  reputação de fontes, revisão humana e metodologia pública.
- **M3 — Áudio e briefing**: notificação diária, fila do briefing em áudio,
  artigos guardados offline, voz cloud opcional com cache.
- **M4 — Lançamento**: pacotes para lojas, instaladores desktop, auditoria de
  acessibilidade e revisão de privacidade.

Critérios de aceitação e não-objetivos em [ROADMAP.md](ROADMAP.md).

## Contribuir

Ideias, relatórios de bugs e pull requests são bem-vindos — sobretudo de quem
se interessa por notícias confiáveis, IA explicável, acessibilidade e design.
Comece por [CONTRIBUTING.md](CONTRIBUTING.md), pelo
[Código de Conduta](CODE_OF_CONDUCT.md) e pelas
["good first issues"](https://github.com/rooneypinto/farol/labels/good%20first%20issue).

Quem alterar o modelo de confiança deve lembrar-se da regra do projeto:
**nunca mostrar uma etiqueta de notícia sem explicação**. Evidência primeiro,
veredicto nunca.

## Licença, conteúdo e agradecimentos

O código é publicado sob a [Licença MIT](LICENSE). As fontes são **Newsreader**
e **Inter**, licenciadas ao abrigo da SIL Open Font License (ver
`app/assets/fonts/*-OFL.txt`). O nome, o ícone e o conteúdo de demonstração
foram criados para este projeto. Feeds, imagens e fact-checks de terceiros
mantêm as suas próprias licenças e exigem autorização de uso.

> **Aviso sobre dados de demonstração:** todas as histórias, fontes e
> fact-checks de exemplo são fictícios e usam domínios `.example`. Servem
> para exercitar a UI e o modelo de confiança, não para relatar eventos reais
> ou julgar fontes reais.

---

**Se o Farol te ajuda a manter-te informado, deixa uma ⭐ no GitHub — e abre
uma issue com uma ideia, uma fonte ou uma melhoria de acessibilidade.**
