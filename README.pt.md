<p align="center">
  <img src="./assets/preview.svg" alt="Farol — O seu briefing diário, com procedência, contexto e voz." width="100%" />
</p>

# Farol — O seu briefing diário, com procedência, contexto e voz

> **Uma app de briefing diário de notícias, gratuita, de código aberto e privada**
> para iOS, Android, macOS, Windows e web. Notícias reais de feeds RSS,
> procedência à vista, confiança explicável, síntese de voz e uma
> interface calma — sem conta, publicidade ou rastreio. Interface em **PT, EN,
> FR, ES, DE e LB**.

[![CI](https://github.com/rooneypinto/farol/actions/workflows/ci.yml/badge.svg)](https://github.com/rooneypinto/farol/actions/workflows/ci.yml)
[![Release v0.6.1](https://img.shields.io/badge/Release-v0.6.1-10b981.svg)](https://github.com/rooneypinto/farol/releases/latest)
[![Site](https://img.shields.io/badge/Site-Demonstra%C3%A7%C3%A3o%20interativa-8b5cf6?logo=githubpages&logoColor=white)](https://rooneypinto.github.io/farol/)
[![Plataformas](https://img.shields.io/badge/Plataformas-iOS%20%7C%20Android%20%7C%20macOS%20%7C%20Windows-5eead4.svg)](#arranque-r%C3%A1pido)
[![Línguas](https://img.shields.io/badge/L%C3%ADnguas-PT%20%7C%20EN%20%7C%20FR%20%7C%20ES%20%7C%20DE%20%7C%20LB-a78bfa.svg)](#l%C3%ADnguas)
[![Flutter](https://img.shields.io/badge/Feito%20com-Flutter-0D5C55?logo=flutter&logoColor=white)](https://flutter.dev)
[![Privacidade: dados locais](https://img.shields.io/badge/Privacidade-dados%20locais-34d399.svg)](docs/PRIVACY.md)
[![Testes: 58](https://img.shields.io/badge/Testes-38%20Flutter%20%2B%2020%20API-0D5C55)](https://github.com/rooneypinto/farol/actions/workflows/ci.yml)
[![Stars](https://img.shields.io/github/stars/rooneypinto/farol?style=social)](https://github.com/rooneypinto/farol/stargazers)
[![Licença: MIT](https://img.shields.io/badge/Licen%C3%A7a-MIT-blue.svg)](LICENSE)

**Instalar a app:** [`https://rooneypinto.github.io/farol/app/`](https://rooneypinto.github.io/farol/app/) · **Site e demonstração interativa:** [`https://rooneypinto.github.io/farol/`](https://rooneypinto.github.io/farol/) · **Código do site:** [`docs/index.html`](./docs/index.html) · **English:** [`README.md`](./README.md) · **Documentação:** [Guia de instalação](docs/INSTALL.md) · [Fontes curadas](docs/SOURCES.md) · [Produto](docs/PRODUCT.md) · [Arquitetura](docs/ARCHITECTURE.md) · [Modelo de confiança](docs/TRUST_MODEL.md) · [Guia de linguagem](docs/LANGUAGE_GUIDE.md) · [Meteorologia](docs/WEATHER.md) · [Roteiro](ROADMAP.md)

O Farol é uma app de briefing diário de notícias, de código aberto: escolhe
um conjunto pequeno e calmo de histórias para o dia, mostra a origem de cada
uma, explica as evidências por trás de um sinal de risco — em vez de fingir
emitir veredictos de verdade — e lê o briefing em voz alta com a voz nativa do
dispositivo ou do browser.

Um único código Flutter para **iOS, Android, macOS, Windows e web**.

> [!IMPORTANT]
> **Estado honesto.** O repositório inclui uma app Flutter cuidada (M0), uma
> **API de referência para recolha RSS + briefing** (M1), uma **app web
> instalável (PWA)** no GitHub Pages e compilações Android, Windows e macOS
> geradas pelo GitHub Actions (ainda não assinadas). A app corre com conteúdo
> de demonstração fictício, ou com notícias reais quando compilada com
> `--dart-define=FAROL_API_BASE_URL=http://127.0.0.1:8000`. A PWA alojada lê
> uma cópia estática do M1, atualizada a cada hora. O briefing usa **60 feeds
> públicos curados em seis línguas**; escolher uma língua muda o conjunto de
> fontes. As compilações nativas apontam para a mesma cópia alojada, por isso
> também recebem notícias reais. Nas histórias reais o estado é explicitamente
> **"Não avaliado"**: o processo de confiança
> (cruzamento com fact-checks, risco calibrado) ainda está previsto para o M2.
> Não existe ainda uma API alojada nem uma publicação assinada nas lojas. Todo o
> conteúdo da demonstração (fontes, histórias e fact-checks) é fictício e usa
> domínios `.example` reservados. Ver o [roteiro](ROADMAP.md).

## Ecrãs da app

![Farol no desktop com notícias reais de feeds RSS](docs/assets/screenshots/desktop-live.png)

<p align="center">
  <img src="docs/assets/screenshots/mobile-live.png" width="360" alt="Farol num telemóvel com notícias reais de feeds RSS" />
</p>

## Instalar em segundos

A forma mais rápida é a **app web instalável (PWA)**: abra
<https://rooneypinto.github.io/farol/app/> e escolha **Instalar app** (Chrome
ou Edge), **Adicionar ao Dock** (Safari no macOS), **Instalar app** no menu do
navegador (Android) ou **Partilhar → Adicionar ao ecrã principal**
(iPhone/iPad). Também funciona no Linux. Não precisa de ferramentas de
compilação, conta nem loja.

| Plataforma | Descarregar num passo | Notas |
|---|---|---|
| **Web / PWA** | [Abrir a app web](https://rooneypinto.github.io/farol/app/) | Funciona em iOS, Android, macOS, Windows e Linux |
| **Android** | [Farol-android.apk](https://github.com/rooneypinto/farol/releases/latest/download/Farol-android.apk) | Abra o APK; permita a instalação de apps desconhecidas se pedir |
| **Windows x64** | [Farol-windows-x64.zip](https://github.com/rooneypinto/farol/releases/latest/download/Farol-windows-x64.zip) | Extraia o ZIP e execute `Farol.exe` |
| **macOS universal** | [Farol-macos-universal.zip](https://github.com/rooneypinto/farol/releases/latest/download/Farol-macos-universal.zip) | Apple Silicon + Intel; escolha **Abrir** se o macOS avisar |
| **iPhone / iPad** | [Abrir a app web](https://rooneypinto.github.io/farol/app/) → Partilhar → Adicionar ao ecrã principal | A publicação nativa na App Store está no roteiro |

As compilações nativas são geradas a partir do código-fonte pelo GitHub Actions
em cada release e são **não assinadas**: o Android pode pedir autorização e o
macOS pode mostrar um aviso do Gatekeeper. Compare-as com o
[`SHA256SUMS.txt`](https://github.com/rooneypinto/farol/releases/latest/download/SHA256SUMS.txt)
publicado na release. As instruções passo a passo estão em
[docs/INSTALL.md](docs/INSTALL.md).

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
  de velocidade, usando a síntese de voz do próprio dispositivo. Nenhum áudio
  sai do dispositivo.
- **Calmo e privado por defeito.** Sem conta, sem publicidade, sem rastreio. As
  preferências ficam guardadas localmente.

## O que já funciona

| | Estado |
|---|---|
| Interface responsiva (móvel e desktop em duas colunas) | ✅ |
| Briefing diário com ranking e resumo em destaque | ✅ |
| Procedência: fonte, domínio, atualidade, tempo de leitura, ligação à fonte | ✅ |
| Painel de confiança explicável: estado, risco, evidências, aviso metodológico | ✅ |
| Preferências: 17 temas partilhados, fontes excluídas, velocidade da voz (0,75×–2×), voz local guardada, idioma, tema claro/escuro/sistema | ✅ (guardadas localmente) |
| Seis idiomas: PT, EN, FR, ES, DE, LB — deteção do sistema e seleção na app | ✅ (conteúdo de demonstração também traduzido) |
| 17 temas partilhados em todas as línguas, incluindo IA, saúde mental, música, entretenimento e TV, gaming, história e LGBTQ+ | ✅ lista fixa/canónica |
| Site nas mesmas seis línguas: deteção automática, escolha guardada, demonstração e documentação traduzidas, tema claro/escuro/sistema | ✅ |
| Síntese de voz: briefing, artigos, pausa/retomar/parar, velocidade e escolha da melhor voz local; o leitor do artigo abre **Voz e velocidade** diretamente | ✅ `flutter_tts` nativo + Web SpeechSynthesis na web |
| Conteúdo de demonstração claramente fictício | ✅ |
| Barra lateral com meteorologia: condições atuais, sensação térmica, previsão de hoje + quatro dias, vento/rajadas, barómetro, humidade, qualidade do ar, pólen, risco de incêndio e indicadores de eventos | ✅ Open-Meteo (ver [WEATHER.md](docs/WEATHER.md)) |
| País de origem junto a cada fonte (ex.: SIC Notícias - Portugal, G1 (Globo) - Brasil) | ✅ API `countryCode` |
| Fontes de qualidade curadas: 60 feeds públicos em PT, EN, FR, ES, DE e LB; conjuntos por língua | ✅ [lista de fontes](docs/SOURCES.md) |
| Recolha RSS real, clusters lexicais por língua e deduplicação por URL canónica | ✅ API de referência |
| Serviço FastAPI: briefing com ranking, rotas por língua, fontes, estado das fontes, confiança `unassessed` | ✅ 20 testes de API |
| Repositório HTTP Flutter com recurso automático à demonstração sinalizada | ✅ (`--dart-define=FAROL_API_BASE_URL=…`) |
| Testes Flutter (domínio, estado, leitura de respostas da API, paridade das traduções, widgets para móvel e desktop) | ✅ 38 testes |
| App web instalável (PWA) no GitHub Pages; cópia estática do M1 atualizada a cada hora | ✅ [Abrir app](https://rooneypinto.github.io/farol/app/) |
| Descarregamentos diretos não assinados: APK Android, ZIP Windows x64, ZIP macOS universal, SHA256SUMS | ✅ [Última release](https://github.com/rooneypinto/farol/releases/latest) |
| Marca: ícone original, tipografia editorial, temas claro/escuro; rodapé da app com licença, nota de dados locais e atribuição de IA | ✅ |
| Pipeline de confiança real (fact-checks, risco calibrado), contas, notificações | ⏳ [Roteiro](ROADMAP.md) |
| Publicação assinada nas lojas e instaladores notarizados | ⏳ [Roteiro](ROADMAP.md) |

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
o botão **Ouvir** na barra inferior. No modo de demonstração, o feed, as fontes
e os fact-checks são fictícios; a etiqueta `DEMO` está sempre visível.

### Correr com notícias reais (API de referência M1)

Requer Python 3.11+. Detalhes de fontes, agendamento e pontos finais da API em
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

O emulador Android acede ao computador anfitrião em `http://10.0.2.2:8000`; em
dispositivos físicos use um endereço da rede local ou um túnel HTTPS. HTTP
local só é permitido em compilações de debug. Sem o dart-define a app usa a
demonstração; se a API configurada estiver inacessível, recorre à demonstração
e mantém a etiqueta `DEMO` visível.

Verificações da API:

```bash
cd services/api
ruff check .
ruff format --check .
python -m pytest
```

### Compilação web

O mesmo código Flutter gera a PWA servida em `/farol/app/`:

```bash
cd app
flutter run -d chrome
flutter build web --release --no-web-resources-cdn --base-href=/farol/app/ \
  --dart-define=FAROL_API_BASE_URL=http://127.0.0.1:8000
```

Durante o desenvolvimento, aponte o endereço base para uma API local; o fluxo
do GitHub Pages atualiza uma cópia estática do briefing na app publicada a cada
hora. As compilações nativas usam o mesmo endereço alojado, para que Android,
Windows e macOS recebam a cópia curada. Consulte
[docs/INSTALL.md](docs/INSTALL.md) para as formas de instalação.

## Línguas

O Farol fala as mesmas seis línguas do resto da família de projetos:

| Código | Língua | Interface | Dados de demonstração | Voz |
|---|---|---|---|---|
| `pt` | Português (pt-PT) | ✅ | ✅ | `pt-PT`, com `pt-BR` de alternativa |
| `en` | Inglês (en-GB) | ✅ | ✅ | `en-GB`, com `en-US` de alternativa |
| `fr` | Francês | ✅ | ✅ | `fr-FR`, com `fr-CA` de alternativa |
| `es` | Espanhol | ✅ | ✅ | `es-ES`, com `es-MX` de alternativa |
| `de` | Alemão | ✅ | ✅ | `de-DE`, com `de-AT` de alternativa |
| `lb` | Luxemburguês | ✅ | ✅ | `lb-LU`, com `de-DE` de alternativa |

O idioma segue o dispositivo quando é um dos seis e usa português europeu em
alternativa. Pode mudar a qualquer momento em **Preferências → Idioma** ou no
menu de idioma do briefing; a escolha fica guardada localmente. Escolher uma
língua muda também o conjunto de fontes: navegação, etiquetas de confiança,
datas, tempos relativos, preferências, as histórias de demonstração e as
respetivas evidências estão traduzidas, e a voz e o guião do briefing seguem o
idioma escolhido. Os títulos e resumos dos feeds RSS reais mantêm a língua do
editor.

| Língua | Fontes curadas |
|---|---|
| PT | Público, Expresso, Observador, RTP Notícias, ECO, Jornal de Negócios, BBC Brasil, SIC Notícias, Estadão, G1 (Globo), Folha de S.Paulo, CNN Brasil |
| EN | The Guardian, BBC News, Financial Times, The Economist, The New York Times, The Washington Post, Politico, The Atlantic, WIRED, Nature, NPR, Al Jazeera English, CNBC |
| FR | Le Monde, Le Figaro, Le Point, France 24, Euronews France, RFI, L'Express, Mediapart, Courrier international, L'essentiel |
| ES | El País, El Mundo, La Vanguardia, elDiario.es, ABC, El Confidencial, El Español, infoLibre |
| DE | DER SPIEGEL, DIE ZEIT, FAZ, Süddeutsche Zeitung, tagesschau, WELT, n-tv, STERN, Frankfurter Rundschau, heise online, Tageblatt, Luxemburger Wort, Reporter.lu |
| LB | RTL Lëtzebuerg · National, International, Headlines e Sport |

Os seis grupos reúnem 60 feeds: 12 PT, 13 EN, 10 FR, 8 ES, 13 DE e 4 LB. O grupo PT inclui publicações em português do Brasil; os grupos FR e DE incluem órgãos luxemburgueses que publicam em francês ou alemão.

A lista é revista em [docs/SOURCES.md](docs/SOURCES.md); os 60 feeds foram
verificados com o código de recolha de produção. Não há pesquisa aberta na web
nem editores por validar: a app consulta online os feeds públicos desta lista
curada, e cada briefing nunca mistura línguas.

O Flutter não inclui os textos de base em luxemburguês, por isso as raras
etiquetas de sistema do Material usam inglês, enquanto o texto do próprio
Farol está em Lëtzebuergesch. Os seis mapas são verificados quanto à paridade
de chaves e marcadores em `app/test/l10n_test.dart`. Ver
[docs/LANGUAGE_GUIDE.md](docs/LANGUAGE_GUIDE.md).

## Arquitetura em resumo

```
┌───────────────────────────── App Flutter ──────────────────────────┐
│  Apresentação   briefing · artigo · preferências                   │
│  Estado         FarolAppState (ChangeNotifier)                     │
│  Domínio        modelos · regras de ranking · preferências         │
│  Dados          BriefingRepository → API → recurso à demo          │
│  Serviços       SpeechService → TTS nativo · shared_preferences    │
└────────────────────────────────────────────────────────────────────┘
                         │ GET /v1/briefings/{language}/today
                         ▼
┌──────────────── services/api — referência M1 ──────────────────────┐
│  FastAPI · SQLite · httpx · feedparser                             │
│  feeds RSS públicos → normalizar → dedupe URL → clusters           │
│  ranking por temas, atualidade e corroboração                      │
│  confiança: unassessed / unverified (pipeline M2 pendente)         │
└────────────────────────────────────────────────────────────────────┘
```

O cliente assenta em interfaces bem definidas (`BriefingRepository`,
`PreferencesStore`, `SpeechService`), o que permite que o repositório HTTP M1
e o recurso à demonstração coexistam sem alterar a UI. O plano completo,
com o contrato de API de produção, está em
[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

### Estrutura do projeto

```
farol/
├── app/                      Aplicação Flutter (todas as plataformas)
│   ├── lib/
│   │   ├── core/             tema e importações compatíveis do Material
│   │   ├── data/             repositórios API + demonstração, preferências
│   │   ├── domain/           modelos, ranking, preferências, portas
│   │   ├── l10n/             tabelas em seis línguas + delegates
│   │   ├── services/         serviço de TTS nativo
│   │   ├── state/            estado da aplicação e casos de uso
│   │   └── ui/               briefing, artigo, preferências, widgets
│   ├── assets/               fontes (OFL), ícones da marca
│   ├── web/                  shell PWA, manifesto e ícones
│   └── test/                 testes unitários e de widgets
├── assets/                   imagem de destaque do README, logótipo e imagem de partilha
├── docs/                     produto, arquitetura, confiança, privacidade, site
├── services/api/             recolha RSS + serviço FastAPI de referência (M1)
├── tools/                    geradores de imagens e verificação linguística
├── ROADMAP.md                marcos, critérios de aceitação e não-objetivos
└── .github/                  CI, GitHub Pages, releases, modelos de issues/PRs
```

## O modelo de confiança num minuto

O Farol **não** diz "isto é 73% fake". O protótipo já mostra a forma da
avaliação futura:

| Sinal de risco | Significado no produto | Exemplo na demonstração |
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

- **M0 — Protótipo de código aberto** ✅: app nas quatro plataformas, procedência,
  painel de confiança, preferências, TTS, testes, CI e documentação.
- **M1 — Notícias reais e API de referência** 🟡: recolha RSS pública de 60
  fontes curadas em seis línguas, filtragem por língua, clusters lexicais
  conscientes da língua, ranking, estado das fontes, repositório HTTP Flutter
  com recurso à demonstração e 20 testes de API. Falta: adaptador
  Postgres/pgvector, API de
  notícias licenciada, painel de estado das fontes e preparação para produção.
- **M2 — Camada de confiança**: cruzamento com fact-checks, corroboração,
  reputação de fontes, revisão humana e metodologia pública.
- **M3 — Áudio e briefing**: notificação diária, fila do briefing em áudio,
  artigos guardados offline, voz na nuvem opcional com áudio em cache.
- **M4 — Lançamento**: pacotes assinados para lojas e instaladores
  notarizados, auditoria de acessibilidade e revisão de privacidade. (A PWA
  instalável e compilações não assinadas para Android, Windows e macOS já
  estão disponíveis.)

Critérios de aceitação e não-objetivos em [ROADMAP.md](ROADMAP.md).

## Contribuir

Ideias, relatórios de bugs e pull requests são bem-vindos — sobretudo de quem
se interessa por notícias credíveis, IA explicável, acessibilidade e design.
Comece por [CONTRIBUTING.md](CONTRIBUTING.md), pelo
[Código de Conduta](CODE_OF_CONDUCT.md) e pelas questões marcadas como
["good first issue"](https://github.com/rooneypinto/farol/labels/good%20first%20issue).

Quem alterar o modelo de confiança deve lembrar-se da regra do projeto:
**nunca mostrar uma etiqueta de notícia sem explicação**. Evidência primeiro,
veredicto nunca.

## Licença, conteúdo e agradecimentos

O código é publicado sob a [Licença MIT](LICENSE). As fontes são **Newsreader**
e **Inter**, licenciadas ao abrigo da SIL Open Font License (ver
`app/assets/fonts/*-OFL.txt`). O nome, o ícone e o conteúdo de demonstração
foram criados para este projeto. Feeds, imagens e fact-checks de terceiros
mantêm as suas próprias licenças e exigem autorização de uso.

*Feito com agentes de IA, sob supervisão de [Rooney Pinto](https://github.com/rooneypinto).*

## Aviso sobre dados de demonstração (Demo Data Notice)

> [!WARNING]
> Todo o conteúdo de exemplo — histórias, fontes e fact-checks — é fictício e
> usa domínios `.example`. Serve para testar a interface e o modelo de
> confiança — não para relatar eventos reais ou julgar fontes reais. As notícias
> reais dos feeds RSS públicos aparecem como **"Não avaliado"** até existir o
> processo de confiança do M2.

---

**Se o Farol o ajudar a manter-se informado, considere dar uma ⭐ no GitHub e
abrir uma issue com uma ideia, uma fonte ou uma melhoria de acessibilidade.**
