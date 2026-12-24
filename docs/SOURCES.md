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

Each source also records its editorial country code (`country_code`, exposed as
`countryCode` by the API). The app shows it next to the source name — for
example “SIC Notícias - Portugal” and “G1 (Globo) - Brasil”. This is the
publisher or language service's editorial home, not a guess based on the
language of the feed or the country where a story happened; the
Portuguese-language BBC Brasil is labelled Brazil while BBC News is labelled
the United Kingdom.

## Selection principles

- A recognised newsroom or public broadcaster with a public editorial identity,
  named staff and a corrections or complaints route.
- National or international reporting with an established record, not a
  personal blog, social account, content farm or anonymous aggregator.
- A working public RSS/Atom feed. We do not bypass paywalls, logins or
  `robots.txt`; paywalled articles may therefore contain only the public
  feed summary, and the original link is always shown.
- A feed language that matches the source's language group. Section feeds from
  one publisher (for example RTL's National, International, Headlines and
  Sport feeds) are kept as separate, clearly named sources.
- One editorial brand gets one place in a language group unless separate
  sections are needed to cover national and international news. Suggestions
  and removals are reviewed against these principles in a pull request.

Luxembourgish has far fewer public news feeds than the other five languages.
Four RTL Lëtzebuerg section feeds (National, International, Headlines and
Sport) are the Luxembourgish-language sources. Tageblatt, Wort, Reporter and
L'essentiel publish in German and/or French and are therefore available only
through a matching language, not through `lb`.

## Reviewed catalog — 60 feeds

The Portuguese group includes European and Brazilian publications because they
publish in the same language. The French and German groups also include
Luxembourg outlets that publish in French or German. Each group is defined by
the language of the feed, never by country.

### Português (PT) — 12 feeds · Portugal and Brazil

| Publication | Domain | Public feed |
|---|---|---|
| Público | publico.pt | <https://feeds.feedburner.com/PublicoRSS> |
| Expresso | expresso.pt | <https://rss.impresa.pt/feed/latest/expresso.rss?type=ARTICLE,VIDEO,GALLERY,STREAM,PLAYLIST,EVENT,NEWSLETTER&limit=20&pubsubhub=true> |
| Observador | observador.pt | <https://observador.pt/feed/> |
| RTP Notícias | rtp.pt | <https://www.rtp.pt/noticias/rss> |
| ECO | eco.sapo.pt | <https://eco.sapo.pt/feed/> |
| Jornal de Negócios | jornaldenegocios.pt | <https://www.jornaldenegocios.pt/rss> |
| BBC Brasil | bbc.com | <https://feeds.bbci.co.uk/portuguese/rss.xml> |
| SIC Notícias | sicnoticias.pt | <https://rss.impresa.pt/feed/latest/sicnot.rss?type=ARTICLE,VIDEO,GALLERY,STREAM,PLAYLIST,EVENT,NEWSLETTER&limit=20&pubsubhub=true> |
| Estadão | estadao.com.br | <https://www.estadao.com.br/arc/outboundfeeds/rss/?outputType=xml> |
| G1 (Globo) | g1.globo.com | <https://g1.globo.com/dynamo/rss2.xml> |
| Folha de S.Paulo | folha.uol.com.br | <https://feeds.folha.uol.com.br/emcimadahora/rss091.xml> |
| CNN Brasil | cnnbrasil.com.br | <https://www.cnnbrasil.com.br/feed/> |

### English (EN) — 13 feeds · International

| Publication | Domain | Public feed |
|---|---|---|
| The Guardian | theguardian.com | <https://www.theguardian.com/world/rss> |
| BBC News | bbc.co.uk | <https://feeds.bbci.co.uk/news/world/rss.xml> |
| Financial Times | ft.com | <https://www.ft.com/rss/home> |
| The Economist | economist.com | <https://www.economist.com/latest/rss.xml> |
| The New York Times | nytimes.com | <https://rss.nytimes.com/services/xml/rss/nyt/HomePage.xml> |
| The Washington Post | washingtonpost.com | <https://feeds.washingtonpost.com/rss/world> |
| Politico | politico.com | <https://www.politico.com/rss/politicopicks.xml> |
| The Atlantic | theatlantic.com | <https://www.theatlantic.com/feed/all/> |
| WIRED | wired.com | <https://www.wired.com/feed/rss> |
| Nature | nature.com | <https://www.nature.com/nature.rss> |
| NPR | npr.org | <https://feeds.npr.org/1001/rss.xml> |
| Al Jazeera English | aljazeera.com | <https://www.aljazeera.com/xml/rss/all.xml> |
| CNBC | cnbc.com | <https://www.cnbc.com/id/100003114/device/rss/rss.html> |

### Français (FR) — 10 feeds · France and Luxembourg

| Publication | Domain | Public feed |
|---|---|---|
| Le Monde | lemonde.fr | <https://www.lemonde.fr/rss/une.xml> |
| Le Figaro | lefigaro.fr | <https://www.lefigaro.fr/rss/figaro_actualites.xml> |
| Le Point | lepoint.fr | <https://www.lepoint.fr/arc/outboundfeeds/rss/> |
| France 24 | france24.com | <https://www.france24.com/fr/rss> |
| Euronews France | fr.euronews.com | <https://fr.euronews.com/rss?level=theme&name=news> |
| RFI | rfi.fr | <https://www.rfi.fr/fr/rss> |
| L'Express | lexpress.fr | <https://www.lexpress.fr/rss/alaune.xml> |
| Mediapart | mediapart.fr | <https://www.mediapart.fr/articles/feed> |
| Courrier international | courrierinternational.com | <https://www.courrierinternational.com/feed/all/rss.xml> |
| L'essentiel | lessentiel.lu | <https://partner-feeds.lessentiel.lu/rss/lessentiel-fr/luxembourg> |

### Español (ES) — 8 feeds · Spain

| Publication | Domain | Public feed |
|---|---|---|
| El País | elpais.com | <https://feeds.elpais.com/mrss-s/pages/ep/site/elpais.com/portada> |
| El Mundo | elmundo.es | <https://e00-elmundo.uecdn.es/elmundo/rss/portada.xml> |
| La Vanguardia | lavanguardia.com | <https://www.lavanguardia.com/rss/home.xml> |
| elDiario.es | eldiario.es | <https://www.eldiario.es/rss/> |
| ABC | abc.es | <https://www.abc.es/rss/2.0/portada/> |
| El Confidencial | elconfidencial.com | <https://rss.elconfidencial.com/espana/> |
| El Español | elespanol.com | <https://www.elespanol.com/rss/> |
| infoLibre | infolibre.es | <https://www.infolibre.es/rss/> |

### Deutsch (DE) — 13 feeds · Germany and Luxembourg

| Publication | Domain | Public feed |
|---|---|---|
| DER SPIEGEL | spiegel.de | <https://www.spiegel.de/schlagzeilen/index.rss> |
| DIE ZEIT | zeit.de | <https://newsfeed.zeit.de/index> |
| FAZ | faz.net | <https://www.faz.net/rss/aktuell/> |
| Süddeutsche Zeitung | sueddeutsche.de | <https://rss.sueddeutsche.de/rss/Topthemen> |
| tagesschau | tagesschau.de | <https://www.tagesschau.de/xml/rss2/> |
| WELT | welt.de | <https://www.welt.de/feeds/topnews.rss> |
| n-tv | n-tv.de | <https://www.n-tv.de/rss> |
| STERN | stern.de | <https://www.stern.de/feed/standard/all/> |
| Frankfurter Rundschau | fr.de | <https://www.fr.de/rssfeed.rdf> |
| heise online | heise.de | <https://www.heise.de/rss/heise-atom.xml> |
| Tageblatt | tageblatt.lu | <https://www.tageblatt.lu/news.rss> |
| Luxemburger Wort | wort.lu | <https://www.wort.lu/rss> |
| Reporter.lu | reporter.lu | <https://reporter.lu/feed/> |

### Lëtzebuergesch (LB) — 4 feeds · Luxembourg

| Publication | Domain | Public feed |
|---|---|---|
| RTL Lëtzebuerg · National | rtl.lu | <https://www.rtl.lu/news/national.rss> |
| RTL Lëtzebuerg · International | rtl.lu | <https://www.rtl.lu/news/international.rss> |
| RTL Lëtzebuerg · Headlines | rtl.lu | <https://www.rtl.lu/rss/feed/headlines.rss> |
| RTL Lëtzebuerg · Sport | rtl.lu | <https://www.rtl.lu/sport/news.rss> |

RTL's RSS page authorises private RSS use and asks commercial users to request
permission; the per-source licence note in `farol_api/sources.py` records this
for all four RTL feeds. The Headlines and Sport feeds are additional RTL
sections, not additional publishers.

Farol stores only the title, the feed-provided excerpt (up to 700 characters),
the canonical URL and metadata. It never stores the full article body: the
original remains at the publisher.

## How language selection works

1. **App** — the language menu and Preferences → Language store the selected
   code and re-fetch the briefing from the language-specific endpoint.
2. **API** — `GET /v1/briefings/{language}/today` filters leads by the
   source's language; `GET /v1/sources?language=fr` lists only that group.
   The legacy `GET /v1/briefings/today` defaults to `pt` and accepts
   `?language=`.
3. **Static PWA/native snapshot** — GitHub Actions fetches all 60 feeds,
   writes `v1/briefings/{pt,en,fr,es,de,lb}/today` JSON and the legacy
   `v1/briefings/today` file, then deploys the site. The workflow runs hourly;
   native release builds point at the same public snapshot.
4. **Isolation** — clustering compares titles only inside the same language,
   so a story cannot disappear from one language's briefing because a
   same-titled story exists in another language.

## Verified feed check

On 2026-12-23 the new catalog was fetched with the production `farol_api`
code: all **60 feeds returned valid RSS**, with stories available in all six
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
