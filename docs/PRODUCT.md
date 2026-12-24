# Product brief

## Vision

A daily briefing that treats readers as adults: fewer stories, clear
provenance, honest uncertainty and a voice that works offline.

Farol is not another endless feed and it is not a truth machine. It is a
calm layer between the reader and the day's reporting.

## Problem

- Readers who want to be informed face volume, duplication and clickbait.
- Trust labels are usually either missing (source hidden at the bottom) or
  absolute ("fake"/"true"), which is both epistemically and legally unsafe.
- Audio news is often locked inside paid platforms or requires network access.
- Cross-platform apps tend to optimise one platform and treat the others as
  ports.

## Users

1. **The calm reader** — wants 5–10 minutes of selected news, trust context
   and the link to read more.
2. **The commuter / low-vision user** — wants to listen to the briefing,
   control speed and not be forced online.
3. **The newsroom nerd** — wants to understand how a story was selected and
   which evidence supports or contradicts it.

The interface is available in the same six languages as the sibling apps:
**Português (pt-PT), English (en-GB), Français, Español, Deutsch and
Lëtzebuergesch**. It follows a supported device language, defaults to European
Portuguese, and remembers an explicit choice in Preferences. Interface copy,
dates, trust labels, demo content and voice scripts are translated; live RSS
headlines and summaries stay in the publisher's language. The website is
available in the same six languages, with auto-detection and a persisted
picker; README.pt remains Portuguese and technical documentation is en-GB.
The app and website share the same 17 canonical topics.

Choosing a language also switches the source set. Farol uses 60 curated public
RSS feeds from recognised newsrooms and public-service broadcasters: 12 PT
(Portuguese and Brazilian), 13 EN, 10 FR, 8 ES, 13 DE and 4 LB. The source
sets are listed in [SOURCES.md](SOURCES.md). Feeds are fetched online hourly,
and each language gets its own briefing. There is no open-web search or
unvetted publisher.

## Product principles

1. **Evidence before verdict.** Never show a news label without its evidence
   and the time of assessment.
2. **Calm by default.** One daily briefing, no infinite scroll, no autoplay,
   one notification per day at most.
3. **Audio is first-class.** The summary can be listened to; each article has
   a native TTS dock with play/pause/stop, 0.75×–2× speed and a saved local
   voice choice ranked by quality.
4. **Local-first privacy.** Preferences and TTS stay on the device. No account
   is needed for the current experience.
5. **Explain the algorithm.** Every visible story has a "Porque está a ver
   isto" card with the matching topics and a plain-language ranking summary.
6. **Design matters.** Editorial typography, generous spacing, legible
   contrast, light/dark/system themes, responsive layouts.
7. **One codebase.** Flutter targets phones and desktops from the same code.

## MVP scope (current)

- Demo briefing with seven stories and seven fictional outlets.
- M1 reference API: curated public RSS ingestion (60 sources across PT, EN,
  FR, ES, DE and LB), per-language briefings, canonical URL dedupe,
  same-language lexical story clusters, shared 17-topic classification,
  ranking and source health.
- Flutter API repository with demo fallback; live stories are labelled
  "Não avaliado" until the M2 trust pipeline exists.
- Ranking by selected topics, corroboration and freshness (trust weighting
  activates in M2).
- Preferences persisted locally: topics, muted sources, voice speed, local
  voice choice and theme.
- Story detail with provenance, trust panel, evidence, external link and TTS.
- Responsive routes: bottom navigation on narrow layouts, sidebar and
  two-pane reading on wide layouts. The sidebar includes a localized weather
  card with a detailed forecast and derived hazard indicators.
- Source names show their editorial country (for example “SIC Notícias -
  Portugal” and “G1 (Globo) - Brasil”).
- Light/dark/system themes.
- Tests and CI.

## Explicit non-goals (for now)

- User accounts, social features, comments.
- Ads or personalised advertising.
- Publishing full third-party articles.
- A definitive "fake/true" label, especially at outlet level.
- Claiming production reliability before ingestion, legal review and the
  trust evaluation exist.

## Success metrics

Product:

- Share of briefings opened on a given day.
- Story open rate and click-through to the original publisher.
- Audio completion rate for the daily briefing.
- Notification opt-out rate.

Trust and quality:

- Precision of `Risco elevado` flags and false-positive rate.
- Share of high-risk stories with a linked fact-check.
- Coverage: share of stories that receive at least one external check.
- Time to correction and user-reported error resolution.
- Reader trust surveys and comprehension of the uncertainty labels.

## Key surfaces

| Surface | Purpose |
|---|---|
| **Hoje** | Date, greeting, daily hero with audio button, ranked story cards, weather sidebar on wide layouts |
| **Leitura** | Summary, source/domain/recency, trust panel with evidence, "why this story", original link, TTS dock |
| **Preferências** | Topics, source inclusion, voice speed and local voice choice, appearance, privacy note |
| **Settings (future)** | Daily notification time, theme, language, data export |

## Trust copy rules

- Use "risco", "incerto", "contestado" — not "falso" about an outlet.
- Always show who checked, when, and what evidence exists.
- "Não há verificação disponível" is a complete and acceptable result.
- Distinguish reporting from opinion.
- Do not show a numeric percentage until the calibration and evaluation
  process exists and a percentage is genuinely more informative than a
  label with evidence.
