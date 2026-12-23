"""Curated public RSS sources for the six Farol briefing languages.

Only public RSS/Atom feeds of established newsrooms and public-service
broadcasters are used. Farol stores a title, a short summary, the canonical
link and metadata; it never stores the full article body. Each publisher keeps
its own rights and terms. New sources are added through a reviewed change with
the feed URL, language, licence/terms and a quality rationale recorded in
``docs/SOURCES.md``.

Source languages use the same codes as the app: pt, en, fr, es, de and lb.
"""

from __future__ import annotations

from dataclasses import dataclass

LICENSE_NOTE = (
    "Feed RSS público. O Farol guarda apenas título, resumo, ligação e "
    "metadados; o artigo completo permanece no editor. Uso sujeito aos termos "
    "e direitos do editor."
)

RTL_LICENSE_NOTE = (
    "Feed RSS público da RTL Lëtzebuerg. A página de feeds da RTL autoriza "
    "uso privado; o uso comercial requer autorização da RTL. O Farol guarda "
    "apenas título, resumo, ligação e metadados; o artigo completo permanece "
    "no editor."
)

# Same order as the app's language selector (PT, EN, FR, ES, DE, LB).
LANGUAGE_CODES: tuple[str, ...] = ("pt", "en", "fr", "es", "de", "lb")


@dataclass(frozen=True)
class SourceConfig:
    id: str
    name: str
    domain: str
    feed_url: str
    language: str
    homepage: str
    default_topics: tuple[str, ...]
    license_notes: str = LICENSE_NOTE

    @property
    def language_code(self) -> str:
        """Short code shared by the API filter and the Flutter picker."""
        return self.language.split("-")[0].lower()


_PT_SOURCES = (
    SourceConfig(
        id="publico",
        name="Público",
        domain="publico.pt",
        feed_url="https://feeds.feedburner.com/PublicoRSS",
        language="pt-PT",
        homepage="https://www.publico.pt/",
        default_topics=("Sociedade",),
    ),
    SourceConfig(
        id="expresso",
        name="Expresso",
        domain="expresso.pt",
        feed_url=(
            "https://rss.impresa.pt/feed/latest/expresso.rss"
            "?type=ARTICLE,VIDEO,GALLERY,STREAM,PLAYLIST,EVENT,NEWSLETTER"
            "&limit=20&pubsubhub=true"
        ),
        language="pt-PT",
        homepage="https://expresso.pt/",
        default_topics=("Sociedade",),
    ),
    SourceConfig(
        id="observador",
        name="Observador",
        domain="observador.pt",
        feed_url="https://observador.pt/feed/",
        language="pt-PT",
        homepage="https://observador.pt/",
        default_topics=("Sociedade",),
    ),
    SourceConfig(
        id="rtp",
        name="RTP Notícias",
        domain="rtp.pt",
        feed_url="https://www.rtp.pt/noticias/rss",
        language="pt-PT",
        homepage="https://www.rtp.pt/noticias/",
        default_topics=("Sociedade",),
    ),
    SourceConfig(
        id="eco",
        name="ECO",
        domain="eco.sapo.pt",
        feed_url="https://eco.sapo.pt/feed/",
        language="pt-PT",
        homepage="https://eco.sapo.pt/",
        default_topics=("Economia",),
    ),
    SourceConfig(
        id="negocios",
        name="Jornal de Negócios",
        domain="jornaldenegocios.pt",
        feed_url="https://www.jornaldenegocios.pt/rss",
        language="pt-PT",
        homepage="https://www.jornaldenegocios.pt/",
        default_topics=("Economia",),
    ),
)

_EN_SOURCES = (
    SourceConfig(
        id="guardian",
        name="The Guardian",
        domain="theguardian.com",
        feed_url="https://www.theguardian.com/world/rss",
        language="en-GB",
        homepage="https://www.theguardian.com/world",
        default_topics=("Mundo",),
    ),
    SourceConfig(
        id="bbc",
        name="BBC News",
        domain="bbc.co.uk",
        feed_url="https://feeds.bbci.co.uk/news/world/rss.xml",
        language="en-GB",
        homepage="https://www.bbc.co.uk/news/world",
        default_topics=("Mundo",),
    ),
    SourceConfig(
        id="ft",
        name="Financial Times",
        domain="ft.com",
        feed_url="https://www.ft.com/rss/home",
        language="en-GB",
        homepage="https://www.ft.com/",
        default_topics=("Economia", "Mundo"),
    ),
    SourceConfig(
        id="economist",
        name="The Economist",
        domain="economist.com",
        feed_url="https://www.economist.com/latest/rss.xml",
        language="en-GB",
        homepage="https://www.economist.com/latest",
        default_topics=("Mundo", "Política", "Economia"),
    ),
    SourceConfig(
        id="nytimes",
        name="The New York Times",
        domain="nytimes.com",
        feed_url="https://rss.nytimes.com/services/xml/rss/nyt/HomePage.xml",
        language="en-US",
        homepage="https://www.nytimes.com/",
        default_topics=("Mundo", "Política"),
    ),
)

_FR_SOURCES = (
    SourceConfig(
        id="lemonde",
        name="Le Monde",
        domain="lemonde.fr",
        feed_url="https://www.lemonde.fr/rss/une.xml",
        language="fr-FR",
        homepage="https://www.lemonde.fr/",
        default_topics=("Mundo", "Política"),
    ),
    SourceConfig(
        id="lefigaro",
        name="Le Figaro",
        domain="lefigaro.fr",
        feed_url="https://www.lefigaro.fr/rss/figaro_actualites.xml",
        language="fr-FR",
        homepage="https://www.lefigaro.fr/",
        default_topics=("Mundo", "Política"),
    ),
    SourceConfig(
        id="lepoint",
        name="Le Point",
        domain="lepoint.fr",
        feed_url="https://www.lepoint.fr/arc/outboundfeeds/rss/",
        language="fr-FR",
        homepage="https://www.lepoint.fr/",
        default_topics=("Mundo", "Política"),
    ),
    SourceConfig(
        id="france24",
        name="France 24",
        domain="france24.com",
        feed_url="https://www.france24.com/fr/rss",
        language="fr-FR",
        homepage="https://www.france24.com/fr/",
        default_topics=("Mundo",),
    ),
    SourceConfig(
        id="euronews_fr",
        name="Euronews France",
        domain="fr.euronews.com",
        feed_url="https://fr.euronews.com/rss?level=theme&name=news",
        language="fr-FR",
        homepage="https://fr.euronews.com/",
        default_topics=("Mundo",),
    ),
    SourceConfig(
        id="rfi",
        name="RFI",
        domain="rfi.fr",
        feed_url="https://www.rfi.fr/fr/rss",
        language="fr-FR",
        homepage="https://www.rfi.fr/fr/",
        default_topics=("Mundo",),
    ),
)

_ES_SOURCES = (
    SourceConfig(
        id="elpais",
        name="El País",
        domain="elpais.com",
        feed_url="https://feeds.elpais.com/mrss-s/pages/ep/site/elpais.com/portada",
        language="es-ES",
        homepage="https://elpais.com/",
        default_topics=("Mundo", "Política"),
    ),
    SourceConfig(
        id="elmundo",
        name="El Mundo",
        domain="elmundo.es",
        feed_url="https://e00-elmundo.uecdn.es/elmundo/rss/portada.xml",
        language="es-ES",
        homepage="https://www.elmundo.es/",
        default_topics=("Mundo", "Política"),
    ),
    SourceConfig(
        id="lavanguardia",
        name="La Vanguardia",
        domain="lavanguardia.com",
        feed_url="https://www.lavanguardia.com/rss/home.xml",
        language="es-ES",
        homepage="https://www.lavanguardia.com/",
        default_topics=("Mundo", "Política"),
    ),
    SourceConfig(
        id="eldiario",
        name="elDiario.es",
        domain="eldiario.es",
        feed_url="https://www.eldiario.es/rss/",
        language="es-ES",
        homepage="https://www.eldiario.es/",
        default_topics=("Política", "Sociedade"),
    ),
)

_DE_SOURCES = (
    SourceConfig(
        id="spiegel",
        name="DER SPIEGEL",
        domain="spiegel.de",
        feed_url="https://www.spiegel.de/schlagzeilen/index.rss",
        language="de-DE",
        homepage="https://www.spiegel.de/",
        default_topics=("Mundo", "Política"),
    ),
    SourceConfig(
        id="zeit",
        name="DIE ZEIT",
        domain="zeit.de",
        feed_url="https://newsfeed.zeit.de/index",
        language="de-DE",
        homepage="https://www.zeit.de/",
        default_topics=("Mundo", "Política"),
    ),
    SourceConfig(
        id="faz",
        name="FAZ",
        domain="faz.net",
        feed_url="https://www.faz.net/rss/aktuell/",
        language="de-DE",
        homepage="https://www.faz.net/aktuell/",
        default_topics=("Mundo", "Política", "Economia"),
    ),
    SourceConfig(
        id="sueddeutsche",
        name="Süddeutsche Zeitung",
        domain="sueddeutsche.de",
        feed_url="https://rss.sueddeutsche.de/rss/Topthemen",
        language="de-DE",
        homepage="https://www.sueddeutsche.de/",
        default_topics=("Mundo", "Política"),
    ),
    SourceConfig(
        id="tagesschau",
        name="tagesschau",
        domain="tagesschau.de",
        feed_url="https://www.tagesschau.de/xml/rss2/",
        language="de-DE",
        homepage="https://www.tagesschau.de/",
        default_topics=("Mundo", "Política"),
    ),
)

_LB_SOURCES = (
    SourceConfig(
        id="rtl_national",
        name="RTL Lëtzebuerg · National",
        domain="rtl.lu",
        feed_url="https://www.rtl.lu/news/national.rss",
        language="lb-LU",
        homepage="https://www.rtl.lu/",
        default_topics=("Sociedade",),
        license_notes=RTL_LICENSE_NOTE,
    ),
    SourceConfig(
        id="rtl_international",
        name="RTL Lëtzebuerg · International",
        domain="rtl.lu",
        feed_url="https://www.rtl.lu/news/international.rss",
        language="lb-LU",
        homepage="https://www.rtl.lu/",
        default_topics=("Mundo",),
        license_notes=RTL_LICENSE_NOTE,
    ),
)

DEFAULT_SOURCES: tuple[SourceConfig, ...] = (
    _PT_SOURCES + _EN_SOURCES + _FR_SOURCES + _ES_SOURCES + _DE_SOURCES + _LB_SOURCES
)

SOURCE_BY_ID: dict[str, SourceConfig] = {source.id: source for source in DEFAULT_SOURCES}


def sources_for_language(language: str | None) -> tuple[SourceConfig, ...]:
    """Return curated sources for a language code, or all sources for None.

    Accepts both the short app code (``en``) and a region tag (``en-GB``).
    """
    if not language:
        return DEFAULT_SOURCES
    code = language.split("-")[0].lower()
    return tuple(source for source in DEFAULT_SOURCES if source.language_code == code)
