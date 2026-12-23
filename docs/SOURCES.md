# Curated sources

Farol only uses **public RSS feeds from a reviewed list of established
newsrooms and public-service broadcasters**. Selecting a language in the app
also selects that language's source list; a briefing never mixes languages.

This is a curated feed reader, not an open web search: it does not crawl the
open web or accept arbitrary publishers. That keeps provenance clear, respects
publishers' paywalls and terms, and avoids low-quality clickbait or unknown
domains. The list is human-curated; "curated" is not a truth score and does
not replace the app's neutral **"Não avaliado"** trust signal (M2 is still
research).

## Selection principles

- A recognised newsroom or public broadcaster with a public editorial identity,
  named staff and a corrections or complaints route.
- National or international reporting with an established record, not a
  personal blog, social account, content farm or anonymous aggregator.
- A working public RSS/Atom feed. We do not bypass paywalls, logins or
  `robots.txt`; paywalled articles may therefore contain only the public
  feed summary, and the original link is always shown.
- A feed language that matches the source's language group. Section feeds from
  one publisher (for example RTL's National and International feeds) are kept
  as separate, clearly named sources.
- One editorial brand gets one place in a language group unless separate
  sections are needed to cover national and international news. Suggestions
  and removals are reviewed against these principles in a pull request.

Luxembourgish has far fewer public news feeds than the other five languages.
RTL Lëtzebuerg's National and International RSS feeds are currently the only
substantial Luxembourgish-language feeds we found. Tageblatt, Wort, Reporter
and L'essentiel publish in German and/or French and are therefore available
only through a matching language, not through `lb`.

## Reviewed catalog — 28 feeds

### Português (PT)

| Publication | Domain | Public feed |
|---|---|---|
| Público | publico.pt | <https://feeds.feedburner.com/PublicoRSS> |
| Expresso | expresso.pt | <https://rss.impresa.pt/feed/latest/expresso.rss?type=ARTICLE,VIDEO,GALLERY,STREAM,PLAYLIST,EVENT,NEWSLETTER&limit=20&pubsubhub=true> |
| Observador | observador.pt | <https://observador.pt/feed/> |
| RTP Notícias | rtp.pt | <https://www.rtp.pt/noticias/rss> |
| ECO | eco.sapo.pt | <https://eco.sapo.pt/feed/> |
| Jornal de Negócios | jornaldenegocios.pt | <https://www.jornaldenegocios.pt/rss> |

The M1 list previously included Pplware (a technology blog) and Dinheiro Vivo.
Both were removed from this curated list.

### English (EN)

| Publication | Domain | Public feed |
|---|---|---|
| The Guardian | theguardian.com | <https://www.theguardian.com/world/rss> |
| BBC News | bbc.co.uk | <https://feeds.bbci.co.uk/news/world/rss.xml> |
| Financial Times | ft.com | <https://www.ft.com/rss/home> |
| The Economist | economist.com | <https://www.economist.com/latest/rss.xml> |
| The New York Times | nytimes.com | <https://rss.nytimes.com/services/xml/rss/nyt/HomePage.xml> |

### Français (FR)

| Publication | Domain | Public feed |
|---|---|---|
| Le Monde | lemonde.fr | <https://www.lemonde.fr/rss/une.xml> |
| Le Figaro | lefigaro.fr | <https://www.lefigaro.fr/rss/figaro_actualites.xml> |
| Le Point | lepoint.fr | <https://www.lepoint.fr/arc/outboundfeeds/rss/> |
| France 24 | france24.com | <https://www.france24.com/fr/rss> |
| Euronews France | fr.euronews.com | <https://fr.euronews.com/rss?level=theme&name=news> |
| RFI | rfi.fr | <https://www.rfi.fr/fr/rss> |

### Español (ES)

| Publication | Domain | Public feed |
|---|---|---|
| El País | elpais.com | <https://feeds.elpais.com/mrss-s/pages/ep/site/elpais.com/portada> |
| El Mundo | elmundo.es | <https://e00-elmundo.uecdn.es/elmundo/rss/portada.xml> |
| La Vanguardia | lavanguardia.com | <https://www.lavanguardia.com/rss/home.xml> |
| elDiario.es | eldiario.es | <https://www.eldiario.es/rss/> |

### Deutsch (DE)

| Publication | Domain | Public feed |
|---|---|---|
| DER SPIEGEL | spiegel.de | <https://www.spiegel.de/schlagzeilen/index.rss> |
| DIE ZEIT | zeit.de | <https://newsfeed.zeit.de/index> |
| FAZ | faz.net | <https://www.faz.net/rss/aktuell/> |
| Süddeutsche Zeitung | sueddeutsche.de | <https://rss.sueddeutsche.de/rss/Topthemen> |
| tagesschau | tagesschau.de | <https://www.tagesschau.de/xml/rss2/> |

### Lëtzebuergesch (LB)

| Publication | Domain | Public feed |
|---|---|---|
| RTL Lëtzebuerg · National | rtl.lu | <https://www.rtl.lu/news/national.rss> |
| RTL Lëtzebuerg · International | rtl.lu | <https://www.rtl.lu/news/international.rss> |

RTL's RSS page authorises private RSS use and asks commercial users to request
permission; the per-source licence note in `farol_api/sources.py` records this.
No feed from this list is used to store an article body: Farol stores only the
title, short feed summary, canonical URL and metadata.

## How language selection works

1. **App** — the language menu and Preferences → Language store the selected
   code and re-fetch the briefing from the language-specific endpoint.
2. **API** — `GET /v1/briefings/{language}/today` filters leads by the
   source's language; `GET /v1/sources?language=fr` lists only that group.
   The legacy `GET /v1/briefings/today` defaults to `pt` and accepts
   `?language=`.
3. **Static PWA/native snapshot** — GitHub Actions fetches all 28 feeds,
   writes `v1/briefings/{pt,en,fr,es,de,lb}/today` JSON and the legacy
   `v1/briefings/today` file, then deploys the site. The workflow runs hourly;
   native release builds point at the same public snapshot.
4. **Isolation** — clustering compares titles only inside the same language,
   so a story cannot disappear from one language's briefing because a
   same-titled story exists in another language.

## Verified feed check

On 2026-12-23 the new catalog was fetched with the production `farol_api`
code: all **28 feeds returned valid RSS**, with stories available in all six
languages. Source health is exposed at `GET /v1/health/sources`.

## Suggesting a source

Open an issue with the publication, language, feed URL and a short quality
rationale. Suggested sources should meet the principles above; a source being
well known is not enough if it is a tabloid, content farm, personal blog or
closed aggregator. If a feed blocks Farol or changes terms, we remove it rather
than bypass the restriction.

## Limitations

- Curation is a human selection, not an objective truth or reputation score.
  The trust pipeline (fact-check matching, calibrated risk) remains M2.
- A feed can publish opinion, sponsored content or an occasional weak story;
  provenance and source-level muting are always shown in the app.
- Public feeds may be partial or stale compared with a paywalled article.
- Automated feed changes can break a source without notice; the health
  endpoint and tests surface this.
