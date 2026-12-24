"""Curated public RSS sources for the six Farol briefing languages.

Only public RSS/Atom feeds of established newsrooms and public-service
broadcasters are used. Farol stores a title, a feed-provided excerpt (up to 700
characters), the canonical link and metadata; it never stores the full article
body. Each publisher keeps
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
    country_code: str = ""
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
        country_code="PT",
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
        country_code="PT",
    ),
    SourceConfig(
        id="observador",
        name="Observador",
        domain="observador.pt",
        feed_url="https://observador.pt/feed/",
        language="pt-PT",
        homepage="https://observador.pt/",
        default_topics=("Sociedade",),
        country_code="PT",
    ),
    SourceConfig(
        id="rtp",
        name="RTP Notícias",
        domain="rtp.pt",
        feed_url="https://www.rtp.pt/noticias/rss",
        language="pt-PT",
        homepage="https://www.rtp.pt/noticias/",
        default_topics=("Sociedade",),
        country_code="PT",
    ),
    SourceConfig(
        id="eco",
        name="ECO",
        domain="eco.sapo.pt",
        feed_url="https://eco.sapo.pt/feed/",
        language="pt-PT",
        homepage="https://eco.sapo.pt/",
        default_topics=("Economia",),
        country_code="PT",
    ),
    SourceConfig(
        id="negocios",
        name="Jornal de Negócios",
        domain="jornaldenegocios.pt",
        feed_url="https://www.jornaldenegocios.pt/rss",
        language="pt-PT",
        homepage="https://www.jornaldenegocios.pt/",
        default_topics=("Economia",),
        country_code="PT",
    ),
    SourceConfig(
        id="bbc_brasil",
        name="BBC Brasil",
        domain="bbc.com",
        feed_url="https://feeds.bbci.co.uk/portuguese/rss.xml",
        language="pt-BR",
        homepage="https://www.bbc.com/portuguese",
        default_topics=("Mundo",),
        country_code="BR",
    ),
    SourceConfig(
        id="sic",
        name="SIC Notícias",
        domain="sicnoticias.pt",
        feed_url=(
            "https://rss.impresa.pt/feed/latest/sicnot.rss"
            "?type=ARTICLE,VIDEO,GALLERY,STREAM,PLAYLIST,EVENT,NEWSLETTER"
            "&limit=20&pubsubhub=true"
        ),
        language="pt-PT",
        homepage="https://sicnoticias.pt/",
        default_topics=("Sociedade",),
        country_code="PT",
    ),
    SourceConfig(
        id="estadao",
        name="Estadão",
        domain="estadao.com.br",
        feed_url="https://www.estadao.com.br/arc/outboundfeeds/rss/?outputType=xml",
        language="pt-BR",
        homepage="https://www.estadao.com.br/",
        default_topics=("Sociedade", "Política"),
        country_code="BR",
    ),
    SourceConfig(
        id="g1",
        name="G1 (Globo)",
        domain="g1.globo.com",
        feed_url="https://g1.globo.com/dynamo/rss2.xml",
        language="pt-BR",
        homepage="https://g1.globo.com/",
        default_topics=("Sociedade",),
        country_code="BR",
    ),
    SourceConfig(
        id="folha",
        name="Folha de S.Paulo",
        domain="folha.uol.com.br",
        feed_url="https://feeds.folha.uol.com.br/emcimadahora/rss091.xml",
        language="pt-BR",
        homepage="https://www.folha.uol.com.br/",
        default_topics=("Sociedade",),
        country_code="BR",
    ),
    SourceConfig(
        id="cnnbrasil",
        name="CNN Brasil",
        domain="cnnbrasil.com.br",
        feed_url="https://www.cnnbrasil.com.br/feed/",
        language="pt-BR",
        homepage="https://www.cnnbrasil.com.br/",
        default_topics=("Sociedade",),
        country_code="BR",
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
        country_code="GB",
    ),
    SourceConfig(
        id="bbc",
        name="BBC News",
        domain="bbc.co.uk",
        feed_url="https://feeds.bbci.co.uk/news/world/rss.xml",
        language="en-GB",
        homepage="https://www.bbc.co.uk/news/world",
        default_topics=("Mundo",),
        country_code="GB",
    ),
    SourceConfig(
        id="ft",
        name="Financial Times",
        domain="ft.com",
        feed_url="https://www.ft.com/rss/home",
        language="en-GB",
        homepage="https://www.ft.com/",
        default_topics=("Economia", "Mundo"),
        country_code="GB",
    ),
    SourceConfig(
        id="economist",
        name="The Economist",
        domain="economist.com",
        feed_url="https://www.economist.com/latest/rss.xml",
        language="en-GB",
        homepage="https://www.economist.com/latest",
        default_topics=("Mundo", "Política", "Economia"),
        country_code="GB",
    ),
    SourceConfig(
        id="nytimes",
        name="The New York Times",
        domain="nytimes.com",
        feed_url="https://rss.nytimes.com/services/xml/rss/nyt/HomePage.xml",
        language="en-US",
        homepage="https://www.nytimes.com/",
        default_topics=("Mundo", "Política"),
        country_code="US",
    ),
    SourceConfig(
        id="washingtonpost",
        name="The Washington Post",
        domain="washingtonpost.com",
        feed_url="https://feeds.washingtonpost.com/rss/world",
        language="en-US",
        homepage="https://www.washingtonpost.com/world/",
        default_topics=("Mundo",),
        country_code="US",
    ),
    SourceConfig(
        id="politico",
        name="Politico",
        domain="politico.com",
        feed_url="https://www.politico.com/rss/politicopicks.xml",
        language="en-US",
        homepage="https://www.politico.com/",
        default_topics=("Política",),
        country_code="US",
    ),
    SourceConfig(
        id="atlantic",
        name="The Atlantic",
        domain="theatlantic.com",
        feed_url="https://www.theatlantic.com/feed/all/",
        language="en-US",
        homepage="https://www.theatlantic.com/",
        default_topics=("Sociedade", "Cultura"),
        country_code="US",
    ),
    SourceConfig(
        id="wired",
        name="WIRED",
        domain="wired.com",
        feed_url="https://www.wired.com/feed/rss",
        language="en-US",
        homepage="https://www.wired.com/",
        default_topics=("Tecnologia", "Ciência"),
        country_code="US",
    ),
    SourceConfig(
        id="nature",
        name="Nature",
        domain="nature.com",
        feed_url="https://www.nature.com/nature.rss",
        language="en-GB",
        homepage="https://www.nature.com/",
        default_topics=("Ciência",),
        country_code="GB",
    ),
    SourceConfig(
        id="npr",
        name="NPR",
        domain="npr.org",
        feed_url="https://feeds.npr.org/1001/rss.xml",
        language="en-US",
        homepage="https://www.npr.org/",
        default_topics=("Sociedade",),
        country_code="US",
    ),
    SourceConfig(
        id="aljazeera",
        name="Al Jazeera English",
        domain="aljazeera.com",
        feed_url="https://www.aljazeera.com/xml/rss/all.xml",
        language="en-GB",
        homepage="https://www.aljazeera.com/",
        default_topics=("Mundo",),
        country_code="QA",
    ),
    SourceConfig(
        id="cnbc",
        name="CNBC",
        domain="cnbc.com",
        feed_url="https://www.cnbc.com/id/100003114/device/rss/rss.html",
        language="en-US",
        homepage="https://www.cnbc.com/",
        default_topics=("Economia",),
        country_code="US",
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
        country_code="FR",
    ),
    SourceConfig(
        id="lefigaro",
        name="Le Figaro",
        domain="lefigaro.fr",
        feed_url="https://www.lefigaro.fr/rss/figaro_actualites.xml",
        language="fr-FR",
        homepage="https://www.lefigaro.fr/",
        default_topics=("Mundo", "Política"),
        country_code="FR",
    ),
    SourceConfig(
        id="lepoint",
        name="Le Point",
        domain="lepoint.fr",
        feed_url="https://www.lepoint.fr/arc/outboundfeeds/rss/",
        language="fr-FR",
        homepage="https://www.lepoint.fr/",
        default_topics=("Mundo", "Política"),
        country_code="FR",
    ),
    SourceConfig(
        id="france24",
        name="France 24",
        domain="france24.com",
        feed_url="https://www.france24.com/fr/rss",
        language="fr-FR",
        homepage="https://www.france24.com/fr/",
        default_topics=("Mundo",),
        country_code="FR",
    ),
    SourceConfig(
        id="euronews_fr",
        name="Euronews France",
        domain="fr.euronews.com",
        feed_url="https://fr.euronews.com/rss?level=theme&name=news",
        language="fr-FR",
        homepage="https://fr.euronews.com/",
        default_topics=("Mundo",),
        country_code="FR",
    ),
    SourceConfig(
        id="rfi",
        name="RFI",
        domain="rfi.fr",
        feed_url="https://www.rfi.fr/fr/rss",
        language="fr-FR",
        homepage="https://www.rfi.fr/fr/",
        default_topics=("Mundo",),
        country_code="FR",
    ),
    SourceConfig(
        id="lexpress",
        name="L'Express",
        domain="lexpress.fr",
        feed_url="https://www.lexpress.fr/rss/alaune.xml",
        language="fr-FR",
        homepage="https://www.lexpress.fr/",
        default_topics=("Mundo", "Política"),
        country_code="FR",
    ),
    SourceConfig(
        id="mediapart",
        name="Mediapart",
        domain="mediapart.fr",
        feed_url="https://www.mediapart.fr/articles/feed",
        language="fr-FR",
        homepage="https://www.mediapart.fr/",
        default_topics=("Política", "Sociedade"),
        country_code="FR",
    ),
    SourceConfig(
        id="courrier_international",
        name="Courrier international",
        domain="courrierinternational.com",
        feed_url="https://www.courrierinternational.com/feed/all/rss.xml",
        language="fr-FR",
        homepage="https://www.courrierinternational.com/",
        default_topics=("Mundo",),
        country_code="FR",
    ),
    SourceConfig(
        id="lessentiel",
        name="L'essentiel",
        domain="lessentiel.lu",
        feed_url="https://partner-feeds.lessentiel.lu/rss/lessentiel-fr/luxembourg",
        language="fr-FR",
        homepage="https://www.lessentiel.lu/fr",
        default_topics=("Sociedade",),
        country_code="LU",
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
        country_code="ES",
    ),
    SourceConfig(
        id="elmundo",
        name="El Mundo",
        domain="elmundo.es",
        feed_url="https://e00-elmundo.uecdn.es/elmundo/rss/portada.xml",
        language="es-ES",
        homepage="https://www.elmundo.es/",
        default_topics=("Mundo", "Política"),
        country_code="ES",
    ),
    SourceConfig(
        id="lavanguardia",
        name="La Vanguardia",
        domain="lavanguardia.com",
        feed_url="https://www.lavanguardia.com/rss/home.xml",
        language="es-ES",
        homepage="https://www.lavanguardia.com/",
        default_topics=("Mundo", "Política"),
        country_code="ES",
    ),
    SourceConfig(
        id="eldiario",
        name="elDiario.es",
        domain="eldiario.es",
        feed_url="https://www.eldiario.es/rss/",
        language="es-ES",
        homepage="https://www.eldiario.es/",
        default_topics=("Política", "Sociedade"),
        country_code="ES",
    ),
    SourceConfig(
        id="abc",
        name="ABC",
        domain="abc.es",
        feed_url="https://www.abc.es/rss/2.0/portada/",
        language="es-ES",
        homepage="https://www.abc.es/",
        default_topics=("Mundo", "Política"),
        country_code="ES",
    ),
    SourceConfig(
        id="elconfidencial",
        name="El Confidencial",
        domain="elconfidencial.com",
        feed_url="https://rss.elconfidencial.com/espana/",
        language="es-ES",
        homepage="https://www.elconfidencial.com/",
        default_topics=("Sociedade",),
        country_code="ES",
    ),
    SourceConfig(
        id="elespanol",
        name="El Español",
        domain="elespanol.com",
        feed_url="https://www.elespanol.com/rss/",
        language="es-ES",
        homepage="https://www.elespanol.com/",
        default_topics=("Política", "Sociedade"),
        country_code="ES",
    ),
    SourceConfig(
        id="infolibre",
        name="infoLibre",
        domain="infolibre.es",
        feed_url="https://www.infolibre.es/rss/",
        language="es-ES",
        homepage="https://www.infolibre.es/",
        default_topics=("Política",),
        country_code="ES",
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
        country_code="DE",
    ),
    SourceConfig(
        id="zeit",
        name="DIE ZEIT",
        domain="zeit.de",
        feed_url="https://newsfeed.zeit.de/index",
        language="de-DE",
        homepage="https://www.zeit.de/",
        default_topics=("Mundo", "Política"),
        country_code="DE",
    ),
    SourceConfig(
        id="faz",
        name="FAZ",
        domain="faz.net",
        feed_url="https://www.faz.net/rss/aktuell/",
        language="de-DE",
        homepage="https://www.faz.net/aktuell/",
        default_topics=("Mundo", "Política", "Economia"),
        country_code="DE",
    ),
    SourceConfig(
        id="sueddeutsche",
        name="Süddeutsche Zeitung",
        domain="sueddeutsche.de",
        feed_url="https://rss.sueddeutsche.de/rss/Topthemen",
        language="de-DE",
        homepage="https://www.sueddeutsche.de/",
        default_topics=("Mundo", "Política"),
        country_code="DE",
    ),
    SourceConfig(
        id="tagesschau",
        name="tagesschau",
        domain="tagesschau.de",
        feed_url="https://www.tagesschau.de/xml/rss2/",
        language="de-DE",
        homepage="https://www.tagesschau.de/",
        default_topics=("Mundo", "Política"),
        country_code="DE",
    ),
    SourceConfig(
        id="welt",
        name="WELT",
        domain="welt.de",
        feed_url="https://www.welt.de/feeds/topnews.rss",
        language="de-DE",
        homepage="https://www.welt.de/",
        default_topics=("Mundo", "Política"),
        country_code="DE",
    ),
    SourceConfig(
        id="ntv",
        name="n-tv",
        domain="n-tv.de",
        feed_url="https://www.n-tv.de/rss",
        language="de-DE",
        homepage="https://www.n-tv.de/",
        default_topics=("Mundo", "Política"),
        country_code="DE",
    ),
    SourceConfig(
        id="stern",
        name="STERN",
        domain="stern.de",
        feed_url="https://www.stern.de/feed/standard/all/",
        language="de-DE",
        homepage="https://www.stern.de/",
        default_topics=("Sociedade",),
        country_code="DE",
    ),
    SourceConfig(
        id="frankfurter_rundschau",
        name="Frankfurter Rundschau",
        domain="fr.de",
        feed_url="https://www.fr.de/rssfeed.rdf",
        language="de-DE",
        homepage="https://www.fr.de/",
        default_topics=("Política", "Sociedade"),
        country_code="DE",
    ),
    SourceConfig(
        id="heise",
        name="heise online",
        domain="heise.de",
        feed_url="https://www.heise.de/rss/heise-atom.xml",
        language="de-DE",
        homepage="https://www.heise.de/",
        default_topics=("Tecnologia",),
        country_code="DE",
    ),
    SourceConfig(
        id="tageblatt",
        name="Tageblatt",
        domain="tageblatt.lu",
        feed_url="https://www.tageblatt.lu/news.rss",
        language="de-DE",
        homepage="https://www.tageblatt.lu/",
        default_topics=("Sociedade",),
        country_code="LU",
    ),
    SourceConfig(
        id="wort",
        name="Luxemburger Wort",
        domain="wort.lu",
        feed_url="https://www.wort.lu/rss",
        language="de-DE",
        homepage="https://www.wort.lu/",
        default_topics=("Sociedade",),
        country_code="LU",
    ),
    SourceConfig(
        id="reporter",
        name="Reporter.lu",
        domain="reporter.lu",
        feed_url="https://reporter.lu/feed/",
        language="de-DE",
        homepage="https://reporter.lu/",
        default_topics=("Política", "Sociedade"),
        country_code="LU",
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
        country_code="LU",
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
        country_code="LU",
    ),
    SourceConfig(
        id="rtl_headlines",
        name="RTL Lëtzebuerg · Headlines",
        domain="rtl.lu",
        feed_url="https://www.rtl.lu/rss/feed/headlines.rss",
        language="lb-LU",
        homepage="https://www.rtl.lu/",
        default_topics=("Sociedade",),
        license_notes=RTL_LICENSE_NOTE,
        country_code="LU",
    ),
    SourceConfig(
        id="rtl_sport",
        name="RTL Lëtzebuerg · Sport",
        domain="rtl.lu",
        feed_url="https://www.rtl.lu/sport/news.rss",
        language="lb-LU",
        homepage="https://www.rtl.lu/sport",
        default_topics=("Desporto",),
        license_notes=RTL_LICENSE_NOTE,
        country_code="LU",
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
