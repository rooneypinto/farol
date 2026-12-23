#!/usr/bin/env python3
"""Lightweight language consistency check for Farol.

Catches common pt-BR/anglicism regressions in Portuguese-facing copy, checks
British spelling in English Markdown, makes sure the mandatory Demo Data
Notice markers stay visible and verifies the website's five translated
dictionaries are parallel. It is intentionally small and dependency-free so
it can run in CI.
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LANGUAGE_GUIDE = ROOT / "docs" / "LANGUAGE_GUIDE.md"
SITE_I18N = ROOT / "docs" / "i18n.js"

# Markers that must remain present so fictional content is never mistaken for
# real news, and so users always see the M1 "unassessed" trust label.
NOTICE_MARKERS: dict[str, tuple[str, ...]] = {
    "README.md": ("## Demo Data Notice", "fictional", ".example", "Não avaliado"),
    "README.pt.md": (
        "Aviso sobre dados de demonstração",
        "Demo Data Notice",
        "fictício",
        ".example",
        "Não avaliado",
    ),
    "docs/index.html": (
        "Demo Data Notice",
        "Dados de demonstração",
        ".example",
        "Não avaliado",
    ),
    "docs/TRUST_MODEL.md": ("## Demo Data Notice", "fictional", ".example"),
}

PORTUGUESE_GLOBS = (
    "README.pt.md",
    "docs/index.html",
    "app/lib/data/demo_briefing_repository.dart",
    "app/lib/ui/**/*.dart",
    "services/api/farol_api/briefing.py",
    "services/api/farol_api/sources.py",
)

BANNED_PORTUGUESE: dict[str, str] = {
    "tracking": "rastreio",
    "usuário": "utilizador",
    "usuários": "utilizadores",
    "tela": "ecrã",
    "telas": "ecrãs",
    "equipe": "equipa",
    "compartilhar": "partilhar",
    "baixar": "descarregar",
    "fatos": "factos",
    "contato": "contacto",
    "registro": "registo",
    "registros": "registos",
    "rankeado": "com ranking",
    "implantação": "implementação",
    "polido": "cuidado",
    "website": "site",
    "fallback": "recurso",
    "parsing": "leitura",
    "cloud": "nuvem",
}

BANNED_ENGLISH: dict[str, str] = {
    "normalization": "normalisation",
    "normalize": "normalise",
    "optimize": "optimise",
    "optimized": "optimised",
    "behavior": "behaviour",
    "personalized": "personalised",
    "organization": "organisation",
    "organize": "organise",
    "licenses": "licences",
}


def _word_pattern(word: str) -> re.Pattern[str]:
    return re.compile(
        rf"(?<![\wÀ-ÿ]){re.escape(word)}(?![\wÀ-ÿ])",
        flags=re.IGNORECASE,
    )


def _iter_portuguese_files() -> list[Path]:
    files: set[Path] = set()
    for pattern in PORTUGUESE_GLOBS:
        for path in ROOT.glob(pattern):
            if path.is_file():
                files.add(path)
    return sorted(files)


def _iter_english_markdown() -> list[Path]:
    files: list[Path] = []
    for path in ROOT.rglob("*.md"):
        relative = path.relative_to(ROOT)
        if any(part in {".git", ".venv", "build", ".dart_tool"} for part in relative.parts):
            continue
        if path in {ROOT / "README.pt.md", LANGUAGE_GUIDE}:
            continue
        files.append(path)
    return sorted(files)


def _scan(
    path: Path,
    banned: dict[str, str],
    language: str,
    skip_website_meta: bool = False,
) -> list[str]:
    issues: list[str] = []
    text = path.read_text(encoding="utf-8")
    for number, line in enumerate(text.splitlines(), start=1):
        if skip_website_meta and "website" in banned and 'property="og:type"' in line:
            continue
        for word, replacement in banned.items():
            if _word_pattern(word).search(line):
                issues.append(
                    f"{language}: {path.relative_to(ROOT)}:{number}: "
                    f"use “{replacement}” instead of “{word}”"
                )
    return issues


def _check_site_i18n() -> list[str]:
    """The website ships the same six languages as the app.

    Portuguese is the source copy in index.html; the other five dictionaries
    must stay complete and parallel so switching language never leaves an
    untranslated interface simply because a key was forgotten.
    """
    issues: list[str] = []
    if not SITE_I18N.exists():
        return ["missing required file: docs/i18n.js"]
    text = SITE_I18N.read_text(encoding="utf-8")
    try:
        payload = text.split("window.FAROL_SITE_I18N = ", 1)[1].split(
            ";\nwindow.FAROL_SITE_LANG_TAGS", 1
        )[0]
        data = json.loads(payload)
    except (IndexError, ValueError) as error:
        return [f"docs/i18n.js: invalid translations bundle ({error})"]
    expected = {"en", "fr", "es", "de", "lb"}
    if set(data) != expected:
        issues.append(
            "docs/i18n.js: expected the five translated language maps "
            f"{sorted(expected)}, got {sorted(data)}"
        )
        return issues
    keys = set(data["en"])
    for language, dictionary in data.items():
        if set(dictionary) != keys:
            missing = sorted(keys - set(dictionary))[:5]
            extra = sorted(set(dictionary) - keys)[:5]
            issues.append(
                f"docs/i18n.js: {language} dictionary differs from en "
                f"(missing {missing}, extra {extra})"
            )
        for source, value in dictionary.items():
            if not isinstance(value, str) or not value.strip():
                issues.append(f"docs/i18n.js: {language}: empty value for {source!r}")
    return issues


def main() -> int:
    issues: list[str] = []

    for relative, markers in NOTICE_MARKERS.items():
        path = ROOT / relative
        if not path.exists():
            issues.append(f"missing required file: {relative}")
            continue
        text = path.read_text(encoding="utf-8")
        for marker in markers:
            if marker not in text:
                issues.append(f"{relative}: missing required notice marker: {marker}")

    for path in _iter_portuguese_files():
        issues.extend(
            _scan(
                path,
                BANNED_PORTUGUESE,
                "pt-PT",
                skip_website_meta=path == ROOT / "docs" / "index.html",
            )
        )

    for path in _iter_english_markdown():
        issues.extend(_scan(path, BANNED_ENGLISH, "en-GB"))

    issues.extend(_check_site_i18n())

    if issues:
        print("Language checks failed:\n")
        for issue in issues:
            print(f"- {issue}")
        print(f"\n{len(issues)} issue(s) found. See docs/LANGUAGE_GUIDE.md.")
        return 1

    print(
        "Language checks passed: pt-PT terms, en-GB spelling, Demo Data Notice "
        "markers and six-language site dictionaries."
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
