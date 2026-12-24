# Language and style guide

Farol's app speaks **six languages** — the same set as its sibling projects:
**Português (pt-PT), English (en-GB), Français (fr), Español (es), Deutsch (de)
and Lëtzebuergesch (lb)**. European Portuguese remains the source language
for product copy, the website source strings and the Portuguese README;
English (en-GB) remains the language of technical documentation. Good
language is part of the product quality — labels about trust and news must be
precise, calm and easy to understand in every language.

## Language matrix

| Surface | Language | Notes |
|---|---|---|
| App interface, demo data and voice scripts | pt-PT, en-GB, fr, es, de, lb | Source of truth: `app/lib/l10n/translations.dart`, `demo_translations.dart`, `farol_strings.dart` |
| Primary README and technical docs | English (en-GB) | `README.md`, `docs/*.md`, `ROADMAP.md`, `CONTRIBUTING.md`, `SECURITY.md` |
| Portuguese README | European Portuguese (pt-PT) | `README.pt.md` — full translation, not a summary |
| Project website | pt (source) + en, fr, es, de, lb | `docs/index.html` holds the Portuguese source copy; `docs/i18n.js` holds the five translations and language selector labels |
| Code, identifiers, comments | English | Keep API field names in camelCase |
| App language list | PT, EN, FR, ES, DE, LB | Same order as the sibling apps; do not add or rename one silently |

Do not mix languages inside a sentence. English commands and identifiers may
appear in Portuguese prose when they are literal values (for example
`flutter run`, `--dart-define`, `unassessed`, `"Não avaliado"`).

## The six app languages

| Code | Display name | Address / tone | Notes |
|---|---|---|---|
| `pt` | Português | formal (“pode”, “escolha”) | European Portuguese source copy; fallback when the device language is not supported |
| `en` | English | neutral “you” | British spelling in UI, e.g. “personalisation”, “prioritises” |
| `fr` | Français | **vous** | Use French typographic spacing in prose; UI keeps a non-breaking space before `:` where practical |
| `es` | Español | **tú** | Neutral Spanish; “Medio ambiente”, “Deporte”, “Ordenador” style terms avoided when a simpler label fits |
| `de` | Deutsch | **Sie** | Formal address throughout; “Meldung” for a story, “Faktencheck” for a fact-check |
| `lb` | Lëtzebuergesch | **du** | Everyday Luxembourgish, as used by the sibling apps; no machine-like word-for-word German |

Rules for translators and reviewers:

- Only translate the app's or website's own copy. Real RSS titles, summaries and source
  names stay in the publisher's language; never pretend they were translated.
- The English map is the fallback when a key is missing. Every key, value and
  `{placeholder}` must exist in all six maps; `app/test/l10n_test.dart`
  enforces parity. Do not leave a string only in Portuguese or only in English.
- Keep trust vocabulary calibrated in every language. “Não avaliado” becomes
  “Not assessed”, “Non évalué”, “No evaluado”, “Nicht bewertet” and “Net
  bewäert”. Do not upgrade a risk label to “false” or “true”.
- The fictional demo stories and their evidence are translated too. Their
  `.example` domains and proper source names stay unchanged.
- For M1 live stories the API still returns Portuguese explanatory text. The
  UI builds the unassessed summary and evidence locally from the structured
  fields using the selected language; do not display the Portuguese API copy
  to a non-Portuguese reader.
- Dates, relative time, topics and voice-speed decimals are formatted per
  language by `FarolStrings` and the website i18n bundle (for example `1,25×` in
  Portuguese/French/Spanish/German/Luxembourgish and `1.25×` in English).
- The 17 canonical topics are shared by all six languages. Add a label for
  every language and keep the backend `CANONICAL_TOPICS` list in the same
  order as `app/lib/domain/topics.dart`; never build a language-specific list
  from whichever stories happen to be loaded.
- The speech service asks for `pt-PT`, `en-GB`, `fr-FR`, `es-ES`, `de-DE` and
  `lb-LU` in that order, then regional/German fallbacks. It prefers local
  voices, ranks quality when the platform exposes it (premium/enhanced/high),
  and lets the user choose another local voice and remember it. The voice note
  must stay accurate: never claim a Luxembourgish voice exists on a device
  that does not provide one.
- The web build uses `WebSpeechService` and the browser SpeechSynthesis API
  rather than the flutter_tts web adapter. Pause/stop/resume must always be
  reviewed in a real browser; the briefing hero and article dock both expose
  pause/stop copy that must stay aligned in all six languages.
- Language also selects the curated source set. When changing the
  `language_subtitle`, source copy or the source list, update all six
  languages and check `docs/SOURCES.md`; never imply that an arbitrary web
  search or an unvetted publisher is being used.
- Source labels include the publisher's editorial country through
  `FarolStrings.sourceLabel`; add the country code/name to the map in
  `farol_strings.dart` when adding a source from a new country. The weather
  sidebar translates WMO condition codes and risk levels instead of showing
  raw codes; derived weather indicators must always keep the “not official
  warnings” note.
- Flutter provides framework strings for the first five languages but not for
  Luxembourgish. `lib/l10n/localization_delegates.dart` therefore loads the
  English Material/Widgets/Cupertino strings for `lb`; Farol's own copy is
  fully Luxembourgish. Do not describe this as a missing translation.
- The **website** is multilingual too: `docs/index.html` is the Portuguese
  source and `docs/i18n.js` supplies the other five languages. Adding or
  changing a visible string requires an entry in all six states (Portuguese
  source plus five dictionaries), and the language picker must stay in the
  header. The website auto-detects the browser language, persists the choice,
  and sets `<html lang>` and the document title.
- `tools/check_language.py` checks Portuguese-facing files and en-GB spelling
  in English Markdown; its Portuguese globs intentionally exclude the
  multilingual string tables. It also verifies that the website's i18n bundle
  has the same keys for all five translated languages. Rely on the parity
  test and review for the quality of the other languages.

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
- [ ] New app copy exists in all six languages; `app/test/l10n_test.dart`
      passes and no `{placeholder}` is missing.
- [ ] Live RSS content was not translated and live trust copy is built
      locally for non-Portuguese readers.
- [ ] The Demo Data Notice still identifies fictional content and `.example`
      domains.
- [ ] Trust labels and uncertainty language were not strengthened or weakened.
- [ ] Commands, API fields and labels match the code exactly.
- [ ] `python tools/check_language.py` passes.

The automated check catches common pt-BR/anglicism regressions and verifies
that the mandatory demo notices stay in place. It does not replace human
proofreading.
