<div align="center">

<img src="docs/assets/icon.png" width="104" alt="Ícone da app Farol" />

# Farol

**O seu briefing diário, com procedência, contexto e voz.**

[English](README.md) · [Produto](docs/PRODUCT.md) · [Arquitetura](docs/ARCHITECTURE.md) · [Modelo de confiança](docs/TRUST_MODEL.md) · [Roteiro](docs/ROADMAP.md)

[![Licença: MIT](https://img.shields.io/badge/licen%C3%A7a-MIT-0D5C55)](LICENSE)
[![Flutter](https://img.shields.io/badge/feito%20com-Flutter-0D5C55)](https://flutter.dev)
[![Plataformas](https://img.shields.io/badge/plataformas-iOS%20%C2%B7%20Android%20%C2%B7%20macOS%20%C2%B7%20Windows-0D5C55)](#arranque-r%C3%A1pido)

</div>

O Farol é uma app de briefing diário de notícias, de código aberto: escolhe
um conjunto pequeno e calmo de histórias para o dia, mostra a origem de cada
uma, explica as evidências por trás de um sinal de risco — em vez de fingir
emitir veredictos de verdade — e lê o briefing em voz alta com a voz nativa do
dispositivo.

Um único código Flutter para **iOS, Android, macOS e Windows**.

> [!IMPORTANT]
> **Estado honesto.** Este repositório é um **protótipo de produto** polido e
> totalmente testável, mas funciona offline com conteúdo de demonstração
> claramente identificado. Ainda não tem recolha de notícias reais, nem
> fact-checking real, nem backend de produção. Todas as fontes, histórias e
> fact-checks são fictícios e usam domínios `.example` reservados. Os próximos
> passos estão no [roteiro](docs/ROADMAP.md).

![Farol no desktop](docs/assets/screenshots/desktop.png)

<p align="center">
  <img src="docs/assets/screenshots/mobile.png" width="360" alt="Farol num telemóvel" />
</p>

## Porquê o Farol?

Os feeds otimizam a atenção. Os "detetores de fake news" reduzem a confiança a
uma pontuação opaca. O Farol segue outro caminho:

- **Um briefing, não um feed.** Poucas histórias, escolhidas para os seus
  temas, ordenadas por relevância, atualidade e corroboração.
- **Procedência desde o primeiro ecrã.** Fonte, domínio, data e ligação ao
  artigo original sempre à vista.
- **Evidência antes de veredicto.** Cada história tem um sinal de risco
  explicável (`Risco baixo`, `Incerto` ou `Risco elevado`) com os factos que
  conhecemos, os que faltam e a data da avaliação. Nunca é apresentado como
  uma máquina da verdade.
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
| Testes automáticos (domínio, estado, widgets móvel e desktop) | ✅ 14 testes |
| Marca: ícone original, tipografia editorial, temas claro/escuro | ✅ |
| Notícias reais, contas, notificações, pipeline de confiança real | ⏳ [Roteiro](docs/ROADMAP.md) |
| Publicação nas lojas e instaladores | ⏳ [Roteiro](docs/ROADMAP.md) |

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

## Arquitetura em resumo

```
┌────────────────────────── App Flutter ───────────────────────────┐
│  Apresentação   briefing · artigo · preferências                  │
│  Estado         FarolAppState (ChangeNotifier)                    │
│  Domínio        modelos · regras de ranking · preferências        │
│  Dados          BriefingRepository → repo demo (futura API)       │
│  Serviços       SpeechService → TTS nativo · shared_preferences   │
└───────────────────────────────────────────────────────────────────┘
                              │ futuro
                              ▼
        Workers de recolha → deduplicação / clusters de histórias
        Pipeline de confiança (APIs de fact-check, corroboração, reputação)
        API + Postgres/pgvector → briefing diário por utilizador
```

O cliente foi construído atrás de fronteiras (`BriefingRepository`,
`PreferencesStore`, `SpeechService`) para que notícias reais e um pipeline de
confiança alojado possam entrar sem reescrever a UI. O plano completo, com o
contrato de API proposto, está em [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

### Estrutura do projeto

```
farol/
├── app/                      Aplicação Flutter (todas as plataformas)
│   ├── lib/
│   │   ├── core/             tema, etiquetas e datas
│   │   ├── data/             repositório demo, preferências
│   │   ├── domain/           modelos, ranking, preferências, portas
│   │   ├── services/         serviço de TTS nativo
│   │   ├── state/            estado da aplicação e casos de uso
│   │   └── ui/               briefing, artigo, preferências, widgets
│   ├── assets/               fontes (OFL), ícones da marca
│   └── test/                 testes unitários e de widgets
├── docs/                     produto, arquitetura, confiança, privacidade, roteiro
├── tools/                    gerador dos ícones da marca
└── .github/                  CI, modelos de issues e PRs
```

## O modelo de confiança em um minuto

O Farol **não** diz "isto é 73% fake". O protótipo já mostra a forma da
avaliação futura:

| Sinal de risco | Significado no produto | Exemplo na demo |
|---|---|---|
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
- **M1 — Notícias reais**: recolha licenciada, normalização, deduplicação e
  clusters de histórias.
- **M2 — Camada de confiança**: cruzamento com fact-checks, corroboração,
  reputação de fontes, revisão humana e metodologia pública.
- **M3 — Áudio e briefing**: notificação diária, fila do briefing em áudio,
  artigos guardados offline, voz cloud opcional com cache.
- **M4 — Lançamento**: pacotes para lojas, instaladores desktop, auditoria de
  acessibilidade e revisão de privacidade.

Critérios de aceitação e não-objetivos em [docs/ROADMAP.md](docs/ROADMAP.md).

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
