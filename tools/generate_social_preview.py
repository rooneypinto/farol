#!/usr/bin/env python3
"""Generate Farol's 1280x640 social preview (requires Pillow and numpy).

Usage: python tools/generate_social_preview.py
Outputs: assets/social-preview.png and docs/assets/social-preview.png
"""
from __future__ import annotations

from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parent.parent
W, H = 1280, 640
CREAM = (255, 247, 234, 255)
SAND = (233, 220, 200, 255)
MUTED = (185, 212, 207, 255)
AMBER = (241, 199, 138, 255)
TEAL_DARK = (11, 62, 58)
TEAL = (15, 101, 93)


def font(path: str, size: int, variation: str | None = None) -> ImageFont.FreeTypeFont:
    face = ImageFont.truetype(str(ROOT / path), size)
    if variation:
        try:
            face.set_variation_by_name(variation)
        except Exception:
            pass
    return face


def gradient_background() -> Image.Image:
    x = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
    y = np.linspace(0.0, 1.0, H, dtype=np.float32)[:, None]
    t = np.clip(x * 0.55 + y * 0.45, 0.0, 1.0)
    start = np.array(TEAL_DARK, dtype=np.float32)
    end = np.array(TEAL, dtype=np.float32)
    rgb = start[None, None, :] * (1.0 - t[..., None]) + end[None, None, :] * t[..., None]
    return Image.fromarray(rgb.astype(np.uint8), "RGB").convert("RGBA")


def add_glow(canvas: Image.Image, center: tuple[int, int], radius: int, color: tuple[int, int, int, int]) -> None:
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)
    cx, cy = center
    draw.ellipse((cx - radius, cy - radius, cx + radius, cy + radius), fill=color)
    canvas.alpha_composite(layer.filter(ImageFilter.GaussianBlur(radius // 2)))


def rounded(image: Image.Image, radius: int) -> Image.Image:
    image = image.convert("RGBA")
    mask = Image.new("L", image.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        (0, 0, image.width - 1, image.height - 1), radius=radius, fill=255
    )
    image.putalpha(mask)
    return image


def paste_with_shadow(
    canvas: Image.Image, image: Image.Image, xy: tuple[int, int], radius: int
) -> None:
    x, y = xy
    shadow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle(
        (x + 4, y + 18, x + image.width + 4, y + image.height + 18),
        radius=radius,
        fill=(2, 12, 11, 170),
    )
    canvas.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(26)))
    canvas.alpha_composite(rounded(image, radius), (x, y))
    border = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(border).rounded_rectangle(
        (x, y, x + image.width - 1, y + image.height - 1),
        radius=radius,
        outline=(255, 255, 255, 38),
        width=1,
    )
    canvas.alpha_composite(border)


def main() -> None:
    canvas = gradient_background()

    # Subtle grid and ambient glows.
    grid = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    gd = ImageDraw.Draw(grid)
    for x in range(0, W, 40):
        gd.line((x, 0, x, H), fill=(188, 229, 222, 9), width=1)
    for y in range(0, H, 40):
        gd.line((0, y, W, y), fill=(188, 229, 222, 9), width=1)
    canvas.alpha_composite(grid)
    add_glow(canvas, (1030, 160), 240, (241, 199, 138, 52))
    add_glow(canvas, (900, 500), 280, (139, 214, 201, 36))

    draw = ImageDraw.Draw(canvas)
    word_font = font("app/assets/fonts/Newsreader.ttf", 96, "Bold")
    headline_font = font("app/assets/fonts/Newsreader.ttf", 44, "SemiBold")
    sub_font = font("app/assets/fonts/Inter.ttf", 24, "Regular")
    bullet_font = font("app/assets/fonts/Inter.ttf", 19, "Medium")
    pill_font = font("app/assets/fonts/Inter.ttf", 16, "SemiBold")

    # Brand lockup.
    icon = Image.open(ROOT / "app/assets/branding/icon.png").convert("RGBA").resize((92, 92), Image.LANCZOS)
    canvas.alpha_composite(rounded(icon, 24), (72, 62))
    draw.text((186, 150), "farol", font=word_font, fill=CREAM, anchor="ls")
    word_width = draw.textlength("farol", font=word_font)
    draw.ellipse((186 + word_width + 6, 134, 186 + word_width + 24, 152), fill=AMBER)

    draw.text((72, 218), "O seu briefing diário.", font=headline_font, fill=CREAM)
    draw.text((72, 280), "Com procedência, contexto e voz.", font=sub_font, fill=MUTED)

    bullets = [
        "Notícias reais com fonte e ligação ao original",
        "Confiança explicável, sem veredictos opacos",
        "Voz nativa no dispositivo · 0 rastreio",
        "iOS · Android · macOS · Windows",
    ]
    y = 352
    for text in bullets:
        draw.ellipse((76, y + 8, 88, y + 20), fill=AMBER)
        draw.text((104, y), text, font=bullet_font, fill=SAND)
        y += 40

    pill_text = "Código aberto · MIT · github.com/rooneypinto/farol"
    pill_width = int(draw.textlength(pill_text, font=pill_font)) + 44
    draw.rounded_rectangle((72, 548, 72 + pill_width, 590), radius=21, fill=AMBER)
    draw.text((94, 569), pill_text, font=pill_font, fill=(42, 26, 5, 255), anchor="lm")

    # Real app screenshots (live M1 data).
    desktop = Image.open(ROOT / "docs/assets/screenshots/desktop-live.png").convert("RGB")
    desktop = desktop.resize((570, 356), Image.LANCZOS)
    paste_with_shadow(canvas, desktop, (662, 246), 22)

    phone = Image.open(ROOT / "docs/assets/screenshots/mobile-live.png").convert("RGB")
    phone = phone.resize((175, 379), Image.LANCZOS)
    paste_with_shadow(canvas, phone, (1016, 92), 22)

    out = ROOT / "assets/social-preview.png"
    out.parent.mkdir(parents=True, exist_ok=True)
    canvas.convert("RGB").save(out, optimize=True)
    docs_out = ROOT / "docs/assets/social-preview.png"
    docs_out.parent.mkdir(parents=True, exist_ok=True)
    canvas.convert("RGB").save(docs_out, optimize=True)
    print(f"Wrote {out} and {docs_out}")


if __name__ == "__main__":
    main()
