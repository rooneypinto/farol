"""Curated public RSS sources for the M1 Portuguese-language briefing.

Only public feeds are used. Farol stores a title, a short summary, the
canonical link and metadata; it never stores the full article body. Each
publisher keeps its own rights and terms. New sources should be added through
a reviewed pull request with the licence/terms noted.
"""

from __future__ import annotations

from dataclasses import dataclass

LICENSE_NOTE = (
    "Feed RSS público. O Farol guarda apenas título, resumo, ligação e "
    "metadados; o artigo completo permanece no editor. Uso sujeito aos termos "
    "e direitos do editor."
)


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


DEFAULT_SOURCES: tuple[SourceConfig, ...] = (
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
        id="dinheirovivo",
        name="Dinheiro Vivo",
        domain="dn.pt",
        feed_url="https://www.dinheirovivo.pt/feed/",
        language="pt-PT",
        homepage="https://www.dinheirovivo.pt/",
        default_topics=("Economia",),
    ),
    SourceConfig(
        id="pplware",
        name="Pplware",
        domain="pplware.sapo.pt",
        feed_url="https://pplware.sapo.pt/feed/",
        language="pt-PT",
        homepage="https://pplware.sapo.pt/",
        default_topics=("Tecnologia",),
    ),
)

SOURCE_BY_ID: dict[str, SourceConfig] = {source.id: source for source in DEFAULT_SOURCES}
