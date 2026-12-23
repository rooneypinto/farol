#!/usr/bin/env python3
"""Generate Farol's brand icon assets (requires Pillow).

Usage: python tools/generate_brand_icons.py
Outputs: app/assets/branding/icon.png (1024x1024) and icon_foreground.png.
"""
from __future__ import annotations

import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "app" / "assets" / "branding"
SIZE = 1024

CREAM = (247, 243, 234, 255)
CREAM_SOFT = (247, 243, 234, 70)
TEAL_DEEP = (11, 62, 58, 255)
TEAL = (15, 101, 93, 255)
STRIPE = (11, 74, 69, 255)
BEACON = (241, 199, 138, 255)
AMBER = (200, 127, 39, 255)


def gradient_background() -> Image.Image:
    img = Image.new("RGBA", (SIZE, SIZE))
    draw = ImageDraw.Draw(img)
    for y in range(SIZE):
        t = y / (SIZE - 1)
        color = tuple(
            round(TEAL_DEEP[i] * (1 - t) + TEAL[i] * t) for i in range(3)
        ) + (255,)
        draw.line([(0, y), (SIZE, y)], fill=color)
    return img


def tower_layer() -> Image.Image:
    layer = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)
    center = 512
    top_y, bottom_y = 438, 780
    top_half, bottom_half = 38, 86

    def half(y: float) -> float:
        t = (y - top_y) / (bottom_y - top_y)
        return top_half + (bottom_half - top_half) * t

    # Tower body.
    draw.polygon(
        [
            (center - top_half, top_y),
            (center + top_half, top_y),
            (center + bottom_half, bottom_y),
            (center - bottom_half, bottom_y),
        ],
        fill=CREAM,
    )

    # Bands that follow the taper.
    for y1, y2 in ((516, 556), (640, 680)):
        draw.polygon(
            [
                (center - half(y1), y1),
                (center + half(y1), y1),
                (center + half(y2), y2),
                (center - half(y2), y2),
            ],
            fill=STRIPE,
        )

    # Arched door.
    draw.rounded_rectangle(
        (center - 26, 704, center + 26, 780),
        radius=24,
        fill=STRIPE,
    )

    # Gallery deck, lantern room and roof.
    draw.rounded_rectangle((center - 66, 414, center + 66, 442), radius=10, fill=CREAM)
    draw.rounded_rectangle((center - 44, 346, center + 44, 420), radius=12, fill=CREAM)
    draw.rounded_rectangle((center - 24, 360, center + 24, 400), radius=8, fill=BEACON)
    draw.rectangle((center - 2, 360, center + 2, 400), fill=STRIPE)
    draw.polygon(
        [(center - 50, 346), (center, 282), (center + 50, 346)],
        fill=CREAM,
    )
    draw.ellipse((center - 11, 262, center + 11, 284), fill=AMBER)

    # Base.
    draw.rounded_rectangle((center - 132, 772, center + 132, 814), radius=18, fill=CREAM)
    return layer


def wave_layer() -> Image.Image:
    layer = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)
    for row, y in enumerate((852, 894)):
        points = []
        for x in range(250, 775, 6):
            points.append((x, y + math.sin((x + row * 40) / 42) * 6))
        draw.line(points, fill=CREAM_SOFT, width=7, joint="curve")
    return layer


def build_icon() -> Image.Image:
    img = gradient_background()

    # Soft beacon glow behind the lantern.
    glow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse((512 - 210, 372 - 210, 512 + 210, 372 + 210), fill=(241, 199, 138, 70))
    glow = glow.filter(ImageFilter.GaussianBlur(95))
    img.alpha_composite(glow)

    # Two beams from the lantern.
    beams = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    bd = ImageDraw.Draw(beams)
    bd.polygon([(500, 356), (500, 392), (30, 548), (30, 210)], fill=(241, 199, 138, 42))
    bd.polygon(
        [(524, 356), (524, 392), (994, 548), (994, 210)],
        fill=(241, 199, 138, 42),
    )
    beams = beams.filter(ImageFilter.GaussianBlur(18))
    img.alpha_composite(beams)

    img.alpha_composite(wave_layer())
    img.alpha_composite(tower_layer())
    return img


def build_foreground() -> Image.Image:
    """Transparent adaptive-icon foreground (no beams or waves)."""
    img = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    glow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse((512 - 180, 372 - 180, 512 + 180, 372 + 180), fill=(241, 199, 138, 60))
    glow = glow.filter(ImageFilter.GaussianBlur(70))
    img.alpha_composite(glow)
    img.alpha_composite(tower_layer())
    return img


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    icon = build_icon().convert("RGB")
    icon.save(OUT / "icon.png", optimize=True)
    icon.resize((512, 512)).save(OUT / "icon-512.png", optimize=True)
    build_foreground().save(OUT / "icon_foreground.png", optimize=True)
    web = ROOT / "app" / "web"
    if web.exists():
        web_icons = web / "icons"
        web_icons.mkdir(parents=True, exist_ok=True)
        for size in (192, 512):
            resized = icon.resize((size, size), Image.LANCZOS)
            resized.save(web_icons / f"Icon-{size}.png", optimize=True)
            resized.save(web_icons / f"Icon-maskable-{size}.png", optimize=True)
        icon.resize((32, 32), Image.LANCZOS).save(
            web / "favicon.png", optimize=True
        )
    print(f"Wrote icons to {OUT}")


if __name__ == "__main__":
    main()
