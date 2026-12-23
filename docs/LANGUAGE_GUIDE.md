# Language and style guide

Farol is a bilingual project: **European Portuguese (pt-PT)** is the language
of the product and the website, while **English (en-GB)** is the language of
the technical documentation and the primary README. Good language is part of
the product quality — labels about trust and news must be precise, calm and
easy to understand.

## Language matrix

| Surface | Language | Notes |
|---|---|---|
| App interface and user-facing copy | European Portuguese (pt-PT) | `app/lib/core/labels.dart`, UI widgets, demo data, API trust copy |
| Primary README and technical docs | English (en-GB) | `README.md`, `docs/*.md`, `ROADMAP.md`, `CONTRIBUTING.md`, `SECURITY.md` |
| Portuguese README | European Portuguese (pt-PT) | `README.pt.md` — full translation, not a summary |
| Project website | European Portuguese (pt-PT) | `docs/index.html`; technical terms stay recognisable |
| Code, identifiers, comments | English | Keep API field names in camelCase |
| Additional app languages | Future | French, German, English and Portuguese variants are on the roadmap |

Do not mix languages inside a sentence. English commands and identifiers may
appear in Portuguese prose when they are literal values (for example
`flutter run`, `--dart-define`, `unassessed`, `"Não avaliado"`).

## European Portuguese (pt-PT)

Use Portuguese conventions and the post-1990 orthographic agreement, and
prefer European Portuguese vocabulary:

| Use | Avoid (pt-BR or unnecessary anglicism) |
|---|---|
| a app / a aplicação | o app, o aplicativo |
| utilizador, utilizadores | usuário, usuários |
| ecrã, ecrãs | tela, telas |
| ficheiro | arquivo |
| registo | registro |
| equipa | equipe |
| partilhar | compartilhar |
| descarregar | baixar |
| factos | fatos |
| contacto | contato |
| rastreio | tracking |
| síntese de voz / voz nativa | text-to-speech (in Portuguese prose) |
| sítio / site | website (in Portuguese prose) |
| com ranking | rankeado |
| implementação em produção | implantação de produção |

Other rules:

- **Form of address:** use the impersonal or formal form consistently (“pode”,
  “considere”, “abra uma issue”). Do not mix “tu” and “você” in the same
  document. The English README may use “you”.
- **Gender:** “app” and “aplicação” are feminine (“a app está pronta”).
  “Farol” is masculine (“o Farol é um projeto”).
- **Trust vocabulary:** use **“Não avaliado”** for `risk: unassessed`,
  **“Incerto”** for `uncertain`, **“Risco baixo” / “Risco elevado”**, and
  status labels **“Factos corroborados”**, **“Sem verificação independente”**,
  **“Contestado por fact-checkers”** and **“Opinião”**. Do not replace them
  with stronger terms (“falso”, “verdadeiro”) about an outlet or article.
- **Accepted technical terms:** briefing, feed, cluster, API, fact-check,
  fact-checker, app, open source, TTS and UI are accepted in technical and
  product copy. Use them sparingly and explain them where helpful.
- **Quotation marks:** curly quotes “ ” in the website and prose; straight
  quotes or single quotes in code and test strings.
- **Dates and units:** use Portuguese date order (“23 de dezembro de 2026”),
  the 24-hour clock, and spaces before units where practical (“20 min”).
  API and code values remain UTC ISO 8601.
- **Headings:** sentence case or title case consistently within a document;
  never end a heading with a full stop.
- **Demo Data Notice:** user-facing demo content is always fictional and uses
  `.example` domains. Keep the notice present in both READMEs, the website
  and the trust documentation. Live RSS stories are “Não avaliado” until the
  M2 pipeline exists.

## English (en-GB)

Technical documentation uses British spelling and plain, precise English:

- Use **optimise**, **normalise**, **behaviour**, **labelled**, **modelled**,
  **personalised**, **summarisation**, **centre** and **organisation**.
- Use **licence** as a noun (“source licence”) and **licensed** as an
  adjective; keep **MIT License** as the proper name of the licence file.
- Use **en-GB** punctuation: full stops and commas inside quotation marks only
  where they belong to the quotation; serial comma optional but be consistent.
- Prefer **risk signal**, **provenance**, **unassessed**, **unverified**,
  **fact-check** and **evidence**. Do not claim Farol calculates a
  “probability of being fake news”; M1 has no trust scoring.
- Do not rename code symbols, CLI commands, file names or API fields to fit
  spelling rules (`flutter analyze`, `services/api`, `factCheckUrl` stay as-is).
- Headings use sentence case: “Why Farol?”, “Run with real stories”, “Demo Data
  Notice”.

## Review checklist

Before opening a PR that changes text:

- [ ] The language of the file matches the table above.
- [ ] Portuguese uses pt-PT vocabulary, accents and agreement.
- [ ] English uses en-GB spelling outside code.
- [ ] The Demo Data Notice still identifies fictional content and `.example`
      domains.
- [ ] Trust labels and uncertainty language were not strengthened or weakened.
- [ ] Commands, API fields and labels match the code exactly.
- [ ] `python tools/check_language.py` passes.

The automated check catches common pt-BR/anglicism regressions and verifies
that the mandatory demo notices stay in place. It does not replace human
proofreading.
