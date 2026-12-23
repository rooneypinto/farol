"""RSS ingestion, normalisation and clustering for the M1 reference service."""

from __future__ import annotations

import argparse
import calendar
import hashlib
import html
import json
import math
import re
import time
import unicodedata
import uuid
from dataclasses import dataclass
from datetime import UTC, datetime, timedelta
from difflib import SequenceMatcher
from html.parser import HTMLParser
from typing import Any
from urllib.parse import parse_qsl, urlencode, urlparse, urlunparse

import feedparser
import httpx

from .config import Settings
from .db import Database, iso_utc
from .sources import DEFAULT_SOURCES, SOURCE_BY_ID, SourceConfig

USER_AGENT = "Farol/0.2 (+https://github.com/rooneypinto/farol; RSS reader)"
MAX_FEED_BYTES = 5_000_000
MAX_ITEMS_PER_SOURCE = 60
MAX_AGE_DAYS = 14
CLUSTER_WINDOW_HOURS = 72
CLUSTER_THRESHOLD = 0.62
# Keep a readable excerpt (about 110 words) instead of a one-line teaser.
# This is still feed-provided text, never a generated or invented summary.
SUMMARY_LIMIT = 700

TRACKING_PARAMETERS = {
    "utm_source",
    "utm_medium",
    "utm_campaign",
    "utm_term",
    "utm_content",
    "fbclid",
    "gclid",
    "mc_cid",
    "mc_eid",
    "igshid",
    "ref",
}

CANONICAL_TOPICS = (
    "Mundo",
    "Política",
    "Economia",
    "Tecnologia",
    "Inteligência Artificial",
    "Ciência",
    "Saúde",
    "Saúde Mental",
    "Ambiente",
    "Cultura",
    "Música",
    "Entretenimento",
    "Jogos",
    "História",
    "LGBTQ",
    "Sociedade",
    "Desporto",
)

# Category slugs are folded (no accents, lower case) before lookup.
CATEGORY_TOPICS: dict[str, tuple[str, ...]] = {
    "mundo": ("Mundo",),
    "internacional": ("Mundo",),
    "europa": ("Mundo",),
    "america": ("Mundo",),
    "africa": ("Mundo",),
    "asia": ("Mundo",),
    "medio oriente": ("Mundo",),
    "politica": ("Política",),
    "eleicoes": ("Política",),
    "parlamento": ("Política",),
    "governo": ("Política",),
    "autarquicas": ("Política",),
    "economia": ("Economia",),
    "empresas": ("Economia",),
    "financas": ("Economia",),
    "mercados": ("Economia",),
    "negocios": ("Economia",),
    "transportes": ("Economia",),
    "trabalho": ("Economia",),
    "energia": ("Economia", "Ambiente"),
    "tecnologia": ("Tecnologia",),
    "inteligencia artificial": ("Inteligência Artificial", "Tecnologia"),
    "ciberseguranca": ("Tecnologia",),
    "motores/energia": ("Tecnologia",),
    "ciencia": ("Ciência",),
    "investigacao": ("Ciência",),
    "saude": ("Saúde",),
    "saude mental": ("Saúde Mental", "Saúde"),
    "ambiente": ("Ambiente",),
    "clima": ("Ambiente",),
    "sustentabilidade": ("Ambiente",),
    "cultura": ("Cultura",),
    "cinema": ("Entretenimento", "Cultura"),
    "musica": ("Música",),
    "entretenimento": ("Entretenimento",),
    "televisao": ("Entretenimento",),
    "jogos": ("Jogos",),
    "videojogos": ("Jogos",),
    "historia": ("História",),
    "lgbt": ("LGBTQ",),
    "lgbtq": ("LGBTQ",),
    "desporto": ("Desporto",),
    "sociedade": ("Sociedade",),
    "pais": ("Sociedade",),
    "nacional": ("Sociedade",),
    "local online": ("Sociedade",),
    "local": ("Sociedade",),
    "justica": ("Sociedade",),
    "crime": ("Sociedade",),
    "crimes": ("Sociedade",),
    "educacao": ("Sociedade",),
    "greve": ("Sociedade",),
    "world": ("Mundo",),
    "international": ("Mundo",),
    "politics": ("Política",),
    "business": ("Economia",),
    "technology": ("Tecnologia",),
    "science": ("Ciência",),
    "health": ("Saúde",),
    "mental health": ("Saúde Mental", "Saúde"),
    "environment": ("Ambiente",),
    "climate": ("Ambiente",),
    "culture": ("Cultura",),
    "entertainment": ("Entretenimento",),
    "music": ("Música",),
    "gaming": ("Jogos",),
    "games": ("Jogos",),
    "history": ("História",),
    "society": ("Sociedade",),
    "sport": ("Desporto",),
    "sports": ("Desporto",),
    "monde": ("Mundo",),
    "politique": ("Política",),
    "economie": ("Economia",),
    "technologie": ("Tecnologia",),
    "sciences": ("Ciência",),
    "sante": ("Saúde",),
    "societe": ("Sociedade",),
    "videojuegos": ("Jogos",),
    "deportes": ("Desporto",),
    "welt": ("Mundo",),
    "politik": ("Política",),
    "wirtschaft": ("Economia",),
    "wissenschaft": ("Ciência",),
    "gesundheit": ("Saúde",),
    "umwelt": ("Ambiente",),
    "kultur": ("Cultura",),
    "gesellschaft": ("Sociedade",),
}

KEYWORDS: dict[str, tuple[str, ...]] = {
    "Mundo": (
        "europa",
        "estados unidos",
        "ucrania",
        "russia",
        "china",
        "israel",
        "gaza",
        "otan",
        "onu",
        "cimeira",
        "franca",
        "alemanha",
        "espanha",
        "brasil",
        "africa",
        "medio oriente",
        "asia",
        "reino unido",
        "uniao europeia",
    ),
    "Política": (
        "governo",
        "parlamento",
        "assembleia da republica",
        "primeiro-ministro",
        "presidente da republica",
        "eleicoes",
        "partido",
        "ministerio",
        "conselho de ministros",
        "autarquias",
        "orcamento do estado",
    ),
    "Economia": (
        "inflacao",
        "bce",
        "banco central",
        "juros",
        "pib",
        "economia",
        "empresas",
        "mercados",
        "bolsa",
        "desemprego",
        "salarios",
        "precos",
        "orcamento",
        "investimento",
        "exportacoes",
        "importacoes",
        "impostos",
        "idade da reforma",
        "pensoes",
        "seguranca social",
    ),
    "Tecnologia": (
        "inteligencia artificial",
        "aplicacao",
        "software",
        "smartphone",
        "telemovel",
        "internet",
        "ciber",
        "robot",
        "computador",
        "microsoft",
        "google",
        "apple",
        "android",
        "ios",
        "windows",
        "openai",
        "seguranca informatica",
    ),
    "Ciência": (
        "estudo",
        "investigacao",
        "cientistas",
        "nasa",
        "espaco",
        "descoberta",
        "universidade",
        "premio nobel",
    ),
    "Saúde": (
        "saude",
        "hospital",
        "sns",
        "doenca",
        "cancro",
        "medicina",
        "vacinacao",
        "medico",
        "urgencias",
        "pandemia",
    ),
    "Ambiente": (
        "clima",
        "ambiente",
        "sustentabilidade",
        "carbono",
        "emissoes",
        "renovaveis",
        "biodiversidade",
        "seca",
        "oceano",
        "glaciares",
    ),
    "Cultura": (
        "cultura",
        "festival",
        "cinema",
        "musica",
        "teatro",
        "livro",
        "exposicao",
        "museu",
        "eurovisao",
        "filme",
    ),
    "Sociedade": (
        "policia",
        "justica",
        "tribunal",
        "crime",
        "acidente",
        "educacao",
        "escola",
        "bombeiros",
        "greve",
        "manifestacao",
    ),
    "Desporto": (
        "futebol",
        "benfica",
        "sporting",
        "selecao nacional",
        "campeonato",
        "tenis",
        "olimpicos",
        "formula 1",
        "golfe",
    ),
}

# Keywords for the other five briefing languages. Matching happens after
# _fold(), so all strings here are lower-case and unaccented.
MULTILINGUAL_KEYWORDS: dict[str, tuple[str, ...]] = {
    "Mundo": (
        "international",
        "europe",
        "european union",
        "united states",
        "ukraine",
        "russia",
        "china",
        "israel",
        "gaza",
        "nato",
        "united nations",
        "summit",
        "france",
        "germany",
        "spain",
        "brazil",
        "africa",
        "middle east",
        "asia",
        "united kingdom",
        "monde",
        "etats-unis",
        "russie",
        "otan",
        "onu",
        "sommet",
        "allemagne",
        "bresil",
        "afrique",
        "moyen-orient",
        "royaume-uni",
        "union europeenne",
        "mundo",
        "estados unidos",
        "ucrania",
        "rusia",
        "cumbre",
        "alemania",
        "espana",
        "oriente medio",
        "reino unido",
        "union europea",
        "welt",
        "vereinigte staaten",
        "russland",
        "gipfel",
        "deutschland",
        "brasilien",
        "naher osten",
        "grossbritannien",
        "europaische union",
        "europa",
        "afrika",
        "asien",
    ),
    "Política": (
        "politics",
        "government",
        "parliament",
        "election",
        "elections",
        "president",
        "prime minister",
        "minister",
        "party",
        "policy",
        "congress",
        "senate",
        "white house",
        "politique",
        "gouvernement",
        "parlement",
        "elections",
        "premier ministre",
        "ministre",
        "parti",
        "assemblee",
        "senat",
        "politica",
        "gobierno",
        "parlamento",
        "elecciones",
        "presidente",
        "ministro",
        "partido",
        "congreso",
        "senado",
        "politik",
        "regierung",
        "parlament",
        "wahlen",
        "prasident",
        "kanzler",
        "partei",
        "bundestag",
        "landtag",
        "chamber",
    ),
    "Economia": (
        "economy",
        "business",
        "finance",
        "inflation",
        "central bank",
        "interest rates",
        "gdp",
        "markets",
        "stock market",
        "wall street",
        "unemployment",
        "wages",
        "prices",
        "budget",
        "investment",
        "trade",
        "tariffs",
        "earnings",
        "companies",
        "economie",
        "entreprise",
        "entreprises",
        "finance",
        "banque centrale",
        "taux",
        "pib",
        "marches",
        "bourse",
        "chomage",
        "salaires",
        "prix",
        "investissement",
        "commerce",
        "droits de douane",
        "benefices",
        "empresa",
        "empresas",
        "finanzas",
        "inflacion",
        "banco central",
        "tipos",
        "mercados",
        "bolsa",
        "desempleo",
        "salarios",
        "precios",
        "presupuesto",
        "inversion",
        "comercio",
        "aranceles",
        "beneficios",
        "wirtschaft",
        "unternehmen",
        "finanzen",
        "zentralbank",
        "zinsen",
        "bip",
        "markte",
        "borse",
        "arbeitslosigkeit",
        "lohne",
        "preise",
        "haushalt",
        "investition",
        "handel",
        "zolle",
        "gewinne",
        "emploi",
        "entreprise",
        "douane",
    ),
    "Tecnologia": (
        "technology",
        "tech",
        "software",
        "smartphone",
        "mobile",
        "internet",
        "cyber",
        "cybersecurity",
        "robot",
        "robotics",
        "computer",
        "computing",
        "chips",
        "microsoft",
        "google",
        "apple",
        "android",
        "ios",
        "windows",
        "quantum",
        "cloud",
        "technologie",
        "logiciel",
        "cybersecurite",
        "robotique",
        "ordinateur",
        "informatique",
        "puces",
        "donnees",
        "tecnologia",
        "movil",
        "ciber",
        "ciberseguridad",
        "robotica",
        "ordenador",
        "informatica",
        "datos",
        "nube",
        "handy",
        "cybersicherheit",
        "robotik",
        "rechner",
        "daten",
        "mobil",
    ),
    "Inteligência Artificial": (
        "inteligencia artificial",
        "artificial intelligence",
        "intelligence artificielle",
        "inteligencia artificial",
        "kunstliche intelligenz",
        "kunstlech intelligenz",
        "chatgpt",
        "openai",
        "machine learning",
        "deep learning",
        "large language model",
        "generative ai",
        "ia generativa",
        "genai",
        "llm",
        "gemini",
        "copilot",
        "claude",
        "neural network",
        "reseau de neurones",
        "red neuronal",
        "neuronales netz",
        "modelo de linguagem",
        "modele de langage",
        "modelo de lenguaje",
        "sprachmodell",
    ),
    "Ciência": (
        "science",
        "study",
        "research",
        "scientists",
        "nasa",
        "space",
        "discovery",
        "university",
        "nobel",
        "etude",
        "recherche",
        "scientifiques",
        "espace",
        "decouverte",
        "universite",
        "prix nobel",
        "ciencia",
        "estudio",
        "investigacion",
        "cientificos",
        "espacio",
        "descubrimiento",
        "universidad",
        "premio nobel",
        "wissenschaft",
        "studie",
        "forschung",
        "forscher",
        "weltraum",
        "entdeckung",
        "universitat",
        "nobelpreis",
        "wessenschaft",
        "fuerschung",
    ),
    "Saúde": (
        "health",
        "hospital",
        "disease",
        "cancer",
        "medicine",
        "vaccination",
        "vaccine",
        "doctor",
        "emergency",
        "pandemic",
        "sante",
        "hopital",
        "maladie",
        "medecine",
        "vaccin",
        "medecin",
        "urgences",
        "pandemie",
        "salud",
        "enfermedad",
        "medicina",
        "vacuna",
        "vacunacion",
        "medico",
        "urgencias",
        "gesundheit",
        "krankenhaus",
        "krankheit",
        "krebs",
        "medizin",
        "impfung",
        "impfstoff",
        "arzt",
        "aerzte",
        "notaufnahme",
        "pandemie",
        "gesondheet",
        "spidol",
        "krankheet",
        "medezin",
        "doktor",
        "notfall",
    ),
    "Saúde Mental": (
        "saude mental",
        "mental health",
        "sante mentale",
        "salud mental",
        "psychische gesundheit",
        "mental gesondheet",
        "depression",
        "depressao",
        "anxiety",
        "ansiedade",
        "angst",
        "burnout",
        "burn-out",
        "suicide",
        "suicidio",
        "psycholog",
        "psychologue",
        "psicologo",
        "therapist",
        "therapy",
        "therapie",
        "terapia",
    ),
    "Ambiente": (
        "environment",
        "climate",
        "climate change",
        "sustainability",
        "carbon",
        "emissions",
        "renewable",
        "renewables",
        "biodiversity",
        "drought",
        "ocean",
        "glacier",
        "glaciers",
        "global warming",
        "pollution",
        "environnement",
        "climat",
        "changement climatique",
        "durabilite",
        "carbone",
        "renouvelable",
        "renouvelables",
        "biodiversite",
        "secheresse",
        "rechauffement",
        "medio ambiente",
        "cambio climatico",
        "sostenibilidad",
        "carbono",
        "emisiones",
        "renovable",
        "renovables",
        "biodiversidad",
        "sequia",
        "calentamiento",
        "contaminacion",
        "umwelt",
        "klima",
        "klimawandel",
        "nachhaltigkeit",
        "kohlenstoff",
        "emissionen",
        "erneuerbar",
        "erneuerbare",
        "biodiversitat",
        "durre",
        "ozean",
        "gletscher",
        "erwarmung",
        "verschmutzung",
        "emwelt",
        "nohaltegkeet",
        "kuelestoff",
        "emissiounen",
        "erneierbar",
        "verschmotzung",
    ),
    "Cultura": (
        "culture",
        "festival",
        "theatre",
        "theater",
        "books",
        "exhibition",
        "museum",
        "eurovision",
        "films",
        "art",
        "culture",
        "festival",
        "theatre",
        "livre",
        "livres",
        "exposition",
        "musee",
        "film",
        "culture",
        "festival",
        "teatro",
        "libro",
        "libros",
        "exposicion",
        "museo",
        "pelicula",
        "arte",
        "kultur",
        "festival",
        "theater",
        "buch",
        "bucher",
        "ausstellung",
        "museum",
        "film",
        "kunst",
        "konscht",
    ),
    "Música": (
        "music",
        "musician",
        "album",
        "concert",
        "band",
        "singer",
        "song",
        "songs",
        "spotify",
        "grammy",
        "rock",
        "jazz",
        "hip-hop",
        "orchestra",
        "tour",
        "musique",
        "musicien",
        "chanteur",
        "chanteuse",
        "chanson",
        "chansons",
        "orchestre",
        "tournee",
        "musica",
        "musico",
        "concierto",
        "grupo",
        "cantante",
        "cancion",
        "canciones",
        "orquesta",
        "gira",
        "musik",
        "musiker",
        "konzert",
        "sanger",
        "sangerin",
        "lied",
        "lieder",
        "orchester",
        "musek",
        "museker",
        "lid",
        "lieder",
    ),
    "Entretenimento": (
        "entertainment",
        "television",
        "tv show",
        "tv series",
        "series",
        "streaming",
        "netflix",
        "movie",
        "movies",
        "celebrity",
        "celebrities",
        "oscar",
        "oscars",
        "emmy",
        "emmys",
        "reality show",
        "talk show",
        "box office",
        "divertissement",
        "television",
        "serie",
        "series",
        "film",
        "films",
        "cinema",
        "celebrite",
        "entretenimiento",
        "television",
        "serie",
        "series",
        "streaming",
        "pelicula",
        "peliculas",
        "cine",
        "famoso",
        "famosos",
        "taquilla",
        "unterhaltung",
        "fernsehen",
        "serie",
        "serien",
        "film",
        "filme",
        "kino",
        "prominente",
        "ennerhalung",
    ),
    "Jogos": (
        "gaming",
        "video game",
        "video games",
        "videogame",
        "videogames",
        "playstation",
        "xbox",
        "nintendo",
        "steam",
        "esports",
        "e-sports",
        "gamer",
        "twitch",
        "fortnite",
        "minecraft",
        "jeu video",
        "jeux video",
        "esport",
        "gameur",
        "videojuego",
        "videojuegos",
        "videojugador",
        "videospiel",
        "videospiele",
        "computerspiel",
        "computerspiele",
    ),
    "História": (
        "history",
        "historian",
        "historians",
        "archaeology",
        "world war",
        "first world war",
        "second world war",
        "ancient",
        "medieval",
        "19th century",
        "20th century",
        "roman empire",
        "cold war",
        "archive",
        "histoire",
        "historien",
        "archeologie",
        "guerre mondiale",
        "premiere guerre mondiale",
        "seconde guerre mondiale",
        "antique",
        "medievale",
        "xixe siecle",
        "xxe siecle",
        "empire romain",
        "guerre froide",
        "historia",
        "historiador",
        "arqueologia",
        "guerra mundial",
        "primera guerra mundial",
        "segunda guerra mundial",
        "antiguedad",
        "siglo xix",
        "siglo xx",
        "imperio romano",
        "guerra fria",
        "geschichte",
        "historiker",
        "archaologie",
        "weltkrieg",
        "erster weltkrieg",
        "zweiter weltkrieg",
        "antike",
        "mittelalter",
        "19. jahrhundert",
        "20. jahrhundert",
        "romisches reich",
        "kalter krieg",
        "geschicht",
    ),
    "LGBTQ": (
        "lgbtq",
        "lgbt",
        "lgbtqia",
        "lgbtq+",
        "pride",
        "orgulho lgbt",
        "marcha do orgulho",
        "lgbtq rights",
        "droits lgbt",
        "derechos lgbt",
        "rechte lgbt",
        "gay",
        "lesbica",
        "lesbian",
        "lesbienne",
        "lesbiana",
        "lesbisch",
        "transgenero",
        "transgender",
        "transgenre",
        "non-binary",
        "non-binaire",
        "no binario",
        "queer",
    ),
    "Sociedade": (
        "society",
        "police",
        "justice",
        "court",
        "crime",
        "accident",
        "education",
        "school",
        "schools",
        "firefighters",
        "strike",
        "protest",
        "community",
        "inequality",
        "housing",
        "homelessness",
        "immigration",
        "societe",
        "policier",
        "tribunal",
        "ecole",
        "pompiers",
        "greve",
        "manifestation",
        "communaute",
        "inegalites",
        "logement",
        "immigration",
        "sociedad",
        "policia",
        "justicia",
        "tribunal",
        "crimen",
        "accidente",
        "educacion",
        "escuela",
        "bomberos",
        "huelga",
        "manifestacion",
        "comunidad",
        "desigualdad",
        "vivienda",
        "inmigracion",
        "gesellschaft",
        "polizei",
        "justiz",
        "gericht",
        "kriminalitat",
        "unfall",
        "bildung",
        "schule",
        "feuerwehr",
        "streik",
        "demonstration",
        "gemeinschaft",
        "ungleichheit",
        "wohnen",
        "einwanderung",
        "wunnen",
    ),
    "Desporto": (
        "sport",
        "sports",
        "football",
        "soccer",
        "basketball",
        "tennis",
        "olympics",
        "olympic",
        "championship",
        "formula 1",
        "golf",
        "cricket",
        "rugby",
        "cycling",
        "marathon",
        "world cup",
        "sport",
        "sports",
        "football",
        "jeux olympiques",
        "olympiques",
        "championnat",
        "formule 1",
        "cyclisme",
        "coupe du monde",
        "deporte",
        "deportes",
        "futbol",
        "baloncesto",
        "tenis",
        "olimpiadas",
        "juegos olimpicos",
        "campeonato",
        "ciclismo",
        "maraton",
        "copa del mundo",
        "fussball",
        "olympia",
        "olympische spiele",
        "meisterschaft",
        "formel 1",
        "radsport",
        "weltmeisterschaft",
        "futtball",
        "olympesch spiller",
        "meeschterschaft",
        "radsport",
    ),
}

STOPWORDS = {
    "a",
    "o",
    "as",
    "os",
    "de",
    "da",
    "do",
    "das",
    "dos",
    "e",
    "em",
    "no",
    "na",
    "nos",
    "nas",
    "para",
    "por",
    "com",
    "um",
    "uma",
    "uns",
    "umas",
    "que",
    "se",
    "ao",
    "aos",
    "sao",
    "ser",
    "como",
    "mais",
    "mas",
    "ou",
    "ja",
    "nao",
    "sobre",
    "entre",
    "apos",
    "ate",
    "the",
    "of",
    "and",
    "to",
    "in",
    "on",
    "for",
    "with",
    "from",
}


@dataclass(frozen=True)
class FeedItem:
    canonical_url: str
    title: str
    summary: str
    published_at: datetime
    topics: tuple[str, ...]
    reading_minutes: int
    language: str


@dataclass(frozen=True)
class FetchedFeed:
    status_code: int
    content: bytes | None = None
    etag: str | None = None
    last_modified: str | None = None


@dataclass
class SourceReport:
    source_id: str
    status: str
    items: int = 0
    new: int = 0
    error: str | None = None


@dataclass
class IngestReport:
    started_at: datetime
    finished_at: datetime
    sources: list[SourceReport]

    @property
    def total_items(self) -> int:
        return sum(source.items for source in self.sources)

    @property
    def total_new(self) -> int:
        return sum(source.new for source in self.sources)

    def to_dict(self) -> dict[str, Any]:
        return {
            "startedAt": iso_utc(self.started_at),
            "finishedAt": iso_utc(self.finished_at),
            "totalItems": self.total_items,
            "totalNew": self.total_new,
            "sources": [
                {
                    "sourceId": source.source_id,
                    "status": source.status,
                    "items": source.items,
                    "new": source.new,
                    "error": source.error,
                }
                for source in self.sources
            ],
        }


class _TextExtractor(HTMLParser):
    def __init__(self) -> None:
        super().__init__(convert_charrefs=True)
        self._parts: list[str] = []

    def handle_data(self, data: str) -> None:
        self._parts.append(data)

    def text(self) -> str:
        return " ".join(self._parts)


def strip_html(value: str | None) -> str:
    if not value:
        return ""
    parser = _TextExtractor()
    parser.feed(value)
    parser.close()
    text = html.unescape(parser.text())
    return re.sub(r"\s+", " ", text).strip()


def _fold(value: str) -> str:
    decomposed = unicodedata.normalize("NFKD", value)
    return "".join(char for char in decomposed if not unicodedata.combining(char)).lower()


def _category_key(value: str) -> str:
    return re.sub(r"\s+", " ", _fold(value).strip())


def _clean_title(value: str | None) -> str:
    return strip_html(value)


def _truncate(text: str, limit: int = SUMMARY_LIMIT) -> str:
    if len(text) <= limit:
        return text
    cut = text[:limit].rsplit(" ", 1)[0]
    return cut.rstrip(" ,;:.") + "…"


def canonicalize_url(raw: str | None) -> str | None:
    if not raw:
        return None
    try:
        parsed = urlparse(raw.strip())
        host = (parsed.hostname or "").lower()
        port = parsed.port
    except ValueError:
        return None
    if parsed.scheme.lower() not in {"http", "https"} or not host:
        return None
    if host.startswith("www."):
        host = host[4:]
    default_port = 80 if parsed.scheme == "http" else 443
    netloc = host if port in (None, default_port) else f"{host}:{port}"
    path = re.sub(r"/+$", "", parsed.path) or "/"
    query = [
        (key, value)
        for key, value in parse_qsl(parsed.query, keep_blank_values=False)
        if key.lower() not in TRACKING_PARAMETERS and not key.lower().startswith("utm_")
    ]
    query.sort()
    return urlunparse((parsed.scheme.lower(), netloc, path, "", urlencode(query, doseq=True), ""))


def classify_topics(
    title: str,
    summary: str,
    content: str,
    categories: tuple[str, ...],
    source: SourceConfig,
) -> tuple[str, ...]:
    text = _fold(" ".join((title, summary, content[:4000])))
    topics: set[str] = set()
    # WordPress feeds such as Observador attach many tags. The first few are
    # the section-level labels; later ones quickly become noisy ("Ciência",
    # "Ambiente" on a story about refuse collection). Keep this bounded.
    for category in categories[:2]:
        topics.update(CATEGORY_TOPICS.get(_category_key(category), ()))
    for topic, keywords in KEYWORDS.items():
        for keyword in keywords:
            if re.search(rf"\b{re.escape(keyword)}\b", text):
                topics.add(topic)
                break
    for topic, keywords in MULTILINGUAL_KEYWORDS.items():
        for keyword in keywords:
            if re.search(rf"\b{re.escape(keyword)}\b", text):
                topics.add(topic)
                break
    if not topics:
        topics.update(source.default_topics)
    ordered = [topic for topic in CANONICAL_TOPICS if topic in topics]
    if not ordered:
        ordered = list(source.default_topics)
    return tuple(ordered[:4])


def title_tokens(title: str) -> set[str]:
    folded = _fold(title)
    return {
        token
        for token in re.findall(r"[a-z0-9]+", folded)
        if len(token) > 1 and token not in STOPWORDS
    }


def title_similarity(first: str, second: str) -> float:
    folded_a = _fold(first).strip()
    folded_b = _fold(second).strip()
    if not folded_a or not folded_b:
        return 0.0
    tokens_a = title_tokens(first)
    tokens_b = title_tokens(second)
    union = tokens_a | tokens_b
    jaccard = len(tokens_a & tokens_b) / len(union) if union else 0.0
    sequence = SequenceMatcher(None, folded_a, folded_b).ratio()
    return max(jaccard, sequence)


def estimate_reading_minutes(text: str) -> int:
    words = len(re.findall(r"\w+", text, flags=re.UNICODE))
    return max(1, math.ceil(words / 200))


def _entry_content(entry: Any) -> str:
    content = entry.get("content")
    if isinstance(content, list) and content:
        values = [str(item.get("value", "")) for item in content if hasattr(item, "get")]
        return strip_html(" ".join(values))
    return ""


def _entry_summary(entry: Any, content: str) -> str:
    raw = entry.get("summary") or entry.get("description") or ""
    teaser = strip_html(raw)
    # Many feeds ship both a short teaser and a fuller content:encoded body.
    # Prefer the richer excerpt when available, then truncate cleanly.
    text = content if content and len(content) > len(teaser) else teaser
    if not text:
        text = content
    return _truncate(text)


def _entry_datetime(entry: Any, now: datetime) -> datetime:
    parsed = (
        entry.get("published_parsed") or entry.get("updated_parsed") or entry.get("created_parsed")
    )
    if not parsed:
        return now
    timestamp = calendar.timegm(parsed)
    published = datetime.fromtimestamp(timestamp, tz=UTC)
    if published > now + timedelta(hours=1):
        return now
    return published


def _entry_categories(entry: Any) -> tuple[str, ...]:
    tags = entry.get("tags") or []
    categories: list[str] = []
    for tag in tags:
        term = tag.get("term") if hasattr(tag, "get") else None
        if term:
            cleaned = strip_html(str(term))
            if cleaned:
                categories.append(cleaned)
    return tuple(categories)


def _entry_link(entry: Any) -> str | None:
    link = entry.get("link")
    if link:
        return str(link)
    links = entry.get("links") or []
    for item in links:
        if hasattr(item, "get") and item.get("href"):
            return str(item["href"])
    return None


def parse_feed(
    content: bytes,
    source: SourceConfig,
    now: datetime,
    *,
    max_age_days: int = MAX_AGE_DAYS,
    max_items: int = MAX_ITEMS_PER_SOURCE,
) -> list[FeedItem]:
    parsed = feedparser.parse(content)
    if parsed.bozo and not parsed.entries:
        raise ValueError(f"Feed inválido de {source.id}: {parsed.bozo_exception}")
    items: list[FeedItem] = []
    seen: set[str] = set()
    cutoff = now - timedelta(days=max_age_days)
    for entry in parsed.entries[:max_items]:
        title = _clean_title(entry.get("title"))
        link = _entry_link(entry)
        canonical = canonicalize_url(link)
        if not title or not canonical or canonical in seen:
            continue
        published = _entry_datetime(entry, now)
        if published < cutoff:
            continue
        content = _entry_content(entry)
        summary = _entry_summary(entry, content)
        categories = _entry_categories(entry)
        topics = classify_topics(title, summary, "", categories, source)
        reading_minutes = estimate_reading_minutes(content or summary or title)
        items.append(
            FeedItem(
                canonical_url=canonical,
                title=title,
                summary=summary,
                published_at=published,
                topics=topics,
                reading_minutes=reading_minutes,
                language=source.language,
            )
        )
        seen.add(canonical)
    return items


def fetch_feed(
    url: str,
    *,
    client: httpx.Client | None = None,
    etag: str | None = None,
    last_modified: str | None = None,
    retries: int = 2,
    backoff_seconds: float = 0.5,
) -> FetchedFeed:
    headers = {
        "User-Agent": USER_AGENT,
        "Accept": "application/rss+xml, application/atom+xml, application/xml, text/xml;q=0.9",
    }
    if etag:
        headers["If-None-Match"] = etag
    if last_modified:
        headers["If-Modified-Since"] = last_modified

    owns_client = client is None
    if owns_client:
        client = httpx.Client(timeout=httpx.Timeout(20.0), follow_redirects=True)
    last_error: Exception | None = None
    try:
        for attempt in range(retries + 1):
            try:
                response = client.get(url, headers=headers)
                if response.status_code == 304:
                    return FetchedFeed(
                        status_code=304,
                        etag=response.headers.get("etag") or etag,
                        last_modified=response.headers.get("last-modified") or last_modified,
                    )
                if response.status_code == 429 or response.status_code >= 500:
                    raise httpx.HTTPStatusError(
                        f"HTTP {response.status_code}",
                        request=response.request,
                        response=response,
                    )
                response.raise_for_status()
                if len(response.content) > MAX_FEED_BYTES:
                    raise ValueError(f"Feed demasiado grande ({len(response.content)} bytes)")
                return FetchedFeed(
                    status_code=response.status_code,
                    content=response.content,
                    etag=response.headers.get("etag"),
                    last_modified=response.headers.get("last-modified"),
                )
            except (httpx.HTTPError, ValueError) as exc:
                last_error = exc
                if attempt < retries:
                    time.sleep(backoff_seconds * (attempt + 1))
        raise RuntimeError(f"Falha ao obter {url}: {last_error}") from last_error
    finally:
        if owns_client:
            client.close()


def _story_id(canonical_url: str) -> str:
    return hashlib.sha256(canonical_url.encode("utf-8")).hexdigest()[:16]


def store_items(
    db: Database,
    source: SourceConfig,
    items: list[FeedItem],
    fetched_at: datetime,
) -> int:
    window_start = fetched_at - timedelta(hours=CLUSTER_WINDOW_HOURS)
    clusters: dict[str, list[str]] = {}
    cluster_languages: dict[str, str] = {}
    for row in db.recent_titles(window_start):
        clusters.setdefault(row["cluster_id"], []).append(row["title"])
        cluster_languages[row["cluster_id"]] = str(row.get("language") or "")

    created = 0
    local_seen: set[str] = set()
    for item in items:
        if item.canonical_url in local_seen or db.url_exists(item.canonical_url):
            continue
        local_seen.add(item.canonical_url)
        best_cluster: str | None = None
        best_similarity = 0.0
        for cluster_id, titles in clusters.items():
            if not titles:
                continue
            # A story must never be merged with a same-titled story from another
            # language: the lead would disappear from one language's briefing.
            if (
                cluster_languages.get(cluster_id, "").split("-")[0].lower()
                != item.language.split("-")[0].lower()
            ):
                continue
            similarity = max(title_similarity(item.title, title) for title in titles)
            if similarity > best_similarity:
                best_similarity = similarity
                best_cluster = cluster_id
        story = {
            "id": _story_id(item.canonical_url),
            "source_id": source.id,
            "canonical_url": item.canonical_url,
            "title": item.title,
            "summary": item.summary,
            "published_at": iso_utc(item.published_at),
            "fetched_at": iso_utc(fetched_at),
            "language": item.language,
            "topics": list(item.topics),
            "reading_minutes": item.reading_minutes,
        }
        if best_cluster is not None and best_similarity >= CLUSTER_THRESHOLD:
            inserted = db.insert_story(best_cluster, story)
            if inserted:
                clusters[best_cluster].append(item.title)
                db.maybe_update_cluster_lead(best_cluster, story)
        else:
            new_cluster_id = uuid.uuid4().hex
            inserted = db.create_cluster_with_story(new_cluster_id, story, fetched_at)
            if inserted:
                clusters[new_cluster_id] = [item.title]
                cluster_languages[new_cluster_id] = item.language
        if inserted:
            created += 1
    return created


def ingest_all(
    db: Database,
    *,
    sources: tuple[SourceConfig, ...] = DEFAULT_SOURCES,
    client: httpx.Client | None = None,
    now: datetime | None = None,
    max_age_days: int = MAX_AGE_DAYS,
    retries: int = 2,
) -> IngestReport:
    started = datetime.now(UTC) if now is None else now
    reports: list[SourceReport] = []
    for source in sources:
        health = db.get_source_health(source.id) or {}
        etag = health.get("etag")
        last_modified = health.get("last_modified")
        try:
            fetched = fetch_feed(
                source.feed_url,
                client=client,
                etag=etag,
                last_modified=last_modified,
                retries=retries,
            )
            if fetched.status_code == 304:
                db.record_source_result(
                    source.id,
                    fetched_at=started,
                    status="not_modified",
                    etag=fetched.etag or etag,
                    last_modified=fetched.last_modified or last_modified,
                )
                reports.append(SourceReport(source_id=source.id, status="not_modified"))
                continue
            items = parse_feed(
                fetched.content or b"",
                source,
                started,
                max_age_days=max_age_days,
            )
            new_count = store_items(db, source, items, started)
            db.record_source_result(
                source.id,
                fetched_at=started,
                status="ok",
                etag=fetched.etag,
                last_modified=fetched.last_modified,
                items=len(items),
                new=new_count,
            )
            reports.append(
                SourceReport(
                    source_id=source.id,
                    status="ok",
                    items=len(items),
                    new=new_count,
                )
            )
        except Exception as exc:  # noqa: BLE001 - a bad source must not stop the others
            db.record_source_result(
                source.id,
                fetched_at=started,
                status="error",
                error=str(exc),
            )
            reports.append(SourceReport(source_id=source.id, status="error", error=str(exc)))
    return IngestReport(
        started_at=started,
        finished_at=datetime.now(UTC),
        sources=reports,
    )


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        prog="farol-ingest",
        description="Fetch public RSS feeds and store deduplicated stories.",
    )
    parser.add_argument(
        "--db",
        help="Path to the SQLite database (default: FAROL_DB_PATH or services/api/data/farol.db)",
    )
    parser.add_argument(
        "--source",
        action="append",
        choices=sorted(SOURCE_BY_ID),
        help="Limit ingestion to a source id (repeatable).",
    )
    parser.add_argument(
        "--max-age-days",
        type=int,
        default=MAX_AGE_DAYS,
        help="Ignore entries older than this many days (default: 14).",
    )
    args = parser.parse_args(argv)
    settings = Settings.from_env()
    db = Database(args.db or settings.database_path)
    db.initialize()
    sources = (
        tuple(SOURCE_BY_ID[source_id] for source_id in args.source)
        if args.source
        else DEFAULT_SOURCES
    )
    report = ingest_all(db, sources=sources, max_age_days=args.max_age_days)
    print(json.dumps(report.to_dict(), ensure_ascii=False, indent=2))
    return 0 if any(source.status != "error" for source in report.sources) else 1


if __name__ == "__main__":
    raise SystemExit(main())
