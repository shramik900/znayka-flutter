#!/usr/bin/env python3
"""Генерация современной 3D-иконки приложения «Знайка» и иконок Android.

Скрипт создаёт:
  * assets/images/app_icon.png (1024x1024) — мастер-иконка;
  * mipmap-*/ic_launcher.png (48..192 px);
  * mipmap-*/ic_launcher_round.png (48..192 px);
  * mipmap-*/ic_launcher_foreground.png (108..432 px);
  * mipmap-anydpi-v26/ic_launcher*.xml для adaptive icon.

Используется только Pillow (PIL).
"""

from __future__ import annotations

import math
import os

from PIL import Image, ImageDraw, ImageEnhance, ImageFilter

ROOT = os.path.dirname(os.path.abspath(__file__))
IMAGES_DIR = os.path.join(ROOT, "assets", "images")
RES_DIR = os.path.join(ROOT, "android", "app", "src", "main", "res")

LOGO_PATH = os.path.join(IMAGES_DIR, "logo_book.png")
APP_ICON_PATH = os.path.join(IMAGES_DIR, "app_icon.png")

SIZE = 1024

# Плотности Android: (папка, размер legacy-иконки, размер adaptive foreground 108dp)
DENSITIES = [
    ("mipmap-mdpi", 48, 108),
    ("mipmap-hdpi", 72, 162),
    ("mipmap-xhdpi", 96, 216),
    ("mipmap-xxhdpi", 144, 324),
    ("mipmap-xxxhdpi", 192, 432),
]


def lerp(a: float, b: float, t: float) -> float:
    return a + (b - a) * t


def lerp_color(c1: tuple[int, int, int], c2: tuple[int, int, int], t: float) -> tuple[int, int, int]:
    return tuple(int(round(lerp(c1[i], c2[i], t))) for i in range(3))


def diagonal_gradient(size: int, top_left: tuple[int, int, int],
                      bottom_right: tuple[int, int, int]) -> Image.Image:
    """Плавный диагональный градиент (рисуем в малом размере и масштабируем)."""
    small = 256
    img = Image.new("RGB", (small, small))
    px = img.load()
    for y in range(small):
        for x in range(small):
            t = (x + y) / (2 * (small - 1))
            px[x, y] = lerp_color(top_left, bottom_right, t)
    return img.resize((size, size), Image.Resampling.BICUBIC)


def draw_soft_ellipse(layer: Image.Image, bbox: tuple[int, int, int, int],
                      color: tuple[int, int, int, int], blur: float) -> None:
    tmp = Image.new("RGBA", layer.size, (0, 0, 0, 0))
    ImageDraw.Draw(tmp).ellipse(bbox, fill=color)
    tmp = tmp.filter(ImageFilter.GaussianBlur(blur))
    layer.alpha_composite(tmp)


def draw_sparkle(layer: Image.Image, cx: float, cy: float, radius: float,
                 color: tuple[int, int, int, int] = (255, 248, 205, 255),
                 glow_color: tuple[int, int, int, int] = (255, 214, 92, 190)) -> None:
    """Четырёхлучевая искра с мягким свечением."""
    glow = Image.new("RGBA", layer.size, (0, 0, 0, 0))
    dg = ImageDraw.Draw(glow)
    dg.ellipse([cx - radius * 1.15, cy - radius * 1.15,
                cx + radius * 1.15, cy + radius * 1.15], fill=glow_color)
    glow = glow.filter(ImageFilter.GaussianBlur(radius * 0.75))
    layer.alpha_composite(glow)

    pts = []
    inner = radius * 0.24
    for i in range(8):
        angle = math.radians(i * 45 - 90)
        r = radius if i % 2 == 0 else inner
        pts.append((cx + math.cos(angle) * r, cy + math.sin(angle) * r))
    ImageDraw.Draw(layer).polygon(pts, fill=color)

    # Яркое ядро.
    core = Image.new("RGBA", layer.size, (0, 0, 0, 0))
    dc = ImageDraw.Draw(core)
    dc.ellipse([cx - radius * 0.26, cy - radius * 0.26,
                cx + radius * 0.26, cy + radius * 0.26], fill=(255, 255, 255, 235))
    core = core.filter(ImageFilter.GaussianBlur(radius * 0.18))
    layer.alpha_composite(core)


def make_background() -> Image.Image:
    """Сапфирово-голубой 3D-фон с верхним глянцевым бликом."""
    bg = diagonal_gradient(SIZE, (56, 182, 255), (13, 92, 229)).convert("RGBA")

    # Тёплый свет сверху-слева + глубокий синий акцент снизу-справа.
    draw_soft_ellipse(bg, (-260, -360, 760, 520), (255, 255, 255, 105), 120)
    draw_soft_ellipse(bg, (460, 620, 1320, 1400), (4, 39, 132, 150), 150)

    # Центральное свечение под эмблемой.
    draw_soft_ellipse(bg, (150, 170, 874, 894), (124, 226, 255, 105), 120)

    # Атмосферные световые лучи из центра.
    rays = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    dr = ImageDraw.Draw(rays)
    center = (SIZE / 2, SIZE / 2)
    for i in range(12):
        angle = math.radians(i * 30 - 15)
        spread = math.radians(4.2)
        r = 760
        p1 = (center[0] + math.cos(angle - spread) * r,
              center[1] + math.sin(angle - spread) * r)
        p2 = (center[0] + math.cos(angle + spread) * r,
              center[1] + math.sin(angle + spread) * r)
        dr.polygon([center, p1, p2], fill=(255, 255, 255, 15))
    rays = rays.filter(ImageFilter.GaussianBlur(18))
    bg.alpha_composite(rays)

    # Глянцевая стеклянная волна сверху.
    gloss = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    dg = ImageDraw.Draw(gloss)
    dg.ellipse([-260, -640, 1284, 300], fill=(255, 255, 255, 74))
    dg.ellipse([120, -560, 900, 120], fill=(255, 255, 255, 46))
    gloss = gloss.filter(ImageFilter.GaussianBlur(26))
    bg.alpha_composite(gloss)

    # Тонкая внутренняя световая рамка.
    rim = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    drim = ImageDraw.Draw(rim)
    drim.rounded_rectangle([18, 18, SIZE - 19, SIZE - 19], radius=214,
                           outline=(255, 255, 255, 70), width=8)
    drim.rounded_rectangle([36, 36, SIZE - 37, SIZE - 37], radius=198,
                           outline=(180, 236, 255, 44), width=4)
    rim = rim.filter(ImageFilter.GaussianBlur(1.2))
    bg.alpha_composite(rim)
    return bg


def load_logo(width: int) -> Image.Image:
    """Аккуратно увеличивает и слегка усиливает логотип-книгу со звездой."""
    logo = Image.open(LOGO_PATH).convert("RGBA")
    height = int(round(logo.height * width / logo.width))
    logo = logo.resize((width, height), Image.Resampling.LANCZOS)
    logo = logo.filter(ImageFilter.UnsharpMask(radius=2.0, percent=120, threshold=2))
    rgb = ImageEnhance.Color(logo.convert("RGB")).enhance(1.12)
    r, g, b = rgb.split()
    a = logo.getchannel("A")
    logo = Image.merge("RGBA", (r, g, b, a))
    rgb = ImageEnhance.Contrast(logo.convert("RGB")).enhance(1.05)
    r, g, b = rgb.split()
    return Image.merge("RGBA", (r, g, b, a))


def make_foreground_master() -> Image.Image:
    """Передний 3D-план: стеклянная плашка со звездой-книгой, искры и знак Z."""
    fg = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))

    # Стеклянная 3D-плашка под книгой.
    px0, py0, px1, py1 = 172, 224, 852, 664
    plaque_w, plaque_h = px1 - px0, py1 - py0

    # Тень плашки.
    shadow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle(
        [px0 + 8, py0 + 24, px1 + 8, py1 + 46], radius=104, fill=(3, 30, 104, 185))
    shadow = shadow.filter(ImageFilter.GaussianBlur(28))
    fg.alpha_composite(shadow)

    # Свечение вокруг плашки.
    halo = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    ImageDraw.Draw(halo).rounded_rectangle(
        [px0 - 26, py0 - 26, px1 + 26, py1 + 26], radius=128,
        fill=(168, 235, 255, 130))
    halo = halo.filter(ImageFilter.GaussianBlur(38))
    fg.alpha_composite(halo)

    # Градиентная заливка плашки.
    plaque_grad = diagonal_gradient(max(plaque_w, plaque_h), (215, 243, 255), (137, 203, 252))
    plaque_grad = plaque_grad.resize((plaque_w, plaque_h), Image.Resampling.BICUBIC)
    pmask = Image.new("L", (plaque_w, plaque_h), 0)
    ImageDraw.Draw(pmask).rounded_rectangle(
        [0, 0, plaque_w - 1, plaque_h - 1], radius=104, fill=255)
    plaque = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    plaque.paste(plaque_grad.convert("RGBA"), (px0, py0), pmask)

    # Внутренние блики и объёмная окантовка плашки.
    dp = ImageDraw.Draw(plaque)
    dp.rounded_rectangle([px0 + 8, py0 + 8, px1 - 8, py1 - 8], radius=98,
                         outline=(255, 255, 255, 225), width=9)
    dp.rounded_rectangle([px0 + 22, py0 + 22, px1 - 22, py1 - 22], radius=86,
                         outline=(255, 255, 255, 96), width=4)
    plaque = plaque.filter(ImageFilter.GaussianBlur(0.4))
    fg.alpha_composite(plaque)

    # Логотип-книга со звездой.
    logo_w = 640
    logo = load_logo(logo_w)
    logo_h = logo.height
    lx = (SIZE - logo.width) // 2
    ly = 444 - logo_h // 2

    logo_mask = Image.new("L", logo.size, 0)
    ImageDraw.Draw(logo_mask).rounded_rectangle(
        [0, 0, logo.width - 1, logo.height - 1], radius=82, fill=255)
    logo.putalpha(Image.composite(logo.getchannel("A"), Image.new("L", logo.size, 0), logo_mask))

    # Мягкое сияние по контуру логотипа.
    logo_alpha = logo.getchannel("A")
    glow_mask = Image.new("L", (SIZE, SIZE), 0)
    glow_mask.paste(logo_alpha, (lx, ly))
    glow_mask = glow_mask.filter(ImageFilter.GaussianBlur(16))
    glow_layer = Image.new("RGBA", (SIZE, SIZE), (255, 255, 255, 0))
    glow_layer.putalpha(glow_mask.point(lambda v: int(v * 0.36)))
    fg.alpha_composite(glow_layer)
    fg.alpha_composite(logo, (lx, ly))

    # Золотой объёмный знак «Z» — печать Знайки.
    badge_cx, badge_cy, badge_r = 752, 640, 90
    badge_shadow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    ImageDraw.Draw(badge_shadow).ellipse(
        [badge_cx - badge_r + 2, badge_cy - badge_r + 20,
         badge_cx + badge_r + 2, badge_cy + badge_r + 20],
        fill=(4, 27, 96, 170))
    badge_shadow = badge_shadow.filter(ImageFilter.GaussianBlur(16))
    fg.alpha_composite(badge_shadow)

    badge = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    db = ImageDraw.Draw(badge)
    db.ellipse([badge_cx - badge_r, badge_cy - badge_r,
                badge_cx + badge_r, badge_cy + badge_r], fill=(247, 167, 0, 255))
    db.ellipse([badge_cx - badge_r + 9, badge_cy - badge_r + 7,
                badge_cx + badge_r - 9, badge_cy + badge_r - 15],
               fill=(255, 222, 80, 255))
    db.ellipse([badge_cx - badge_r + 20, badge_cy - badge_r + 16,
                badge_cx + badge_r - 32, badge_cy - 10],
               fill=(255, 247, 190, 205))
    db.ellipse([badge_cx - badge_r + 5, badge_cy - badge_r + 5,
                badge_cx + badge_r - 5, badge_cy + badge_r - 5],
               outline=(255, 255, 255, 205), width=7)
    z_draw = ImageDraw.Draw(badge)
    z_left, z_right = badge_cx - 34, badge_cx + 34
    z_top, z_bottom = badge_cy - 36, badge_cy + 36
    thick = 16
    z_draw.line([(z_left, z_top), (z_right, z_top)], fill=(30, 58, 128, 255), width=thick)
    z_draw.line([(z_right, z_top), (z_left, z_bottom)], fill=(30, 58, 128, 255), width=thick)
    z_draw.line([(z_left, z_bottom), (z_right, z_bottom)], fill=(30, 58, 128, 255), width=thick)
    z_draw.line([(z_left + 4, z_top + 3), (z_right - 10, z_top + 3)],
                fill=(255, 255, 255, 90), width=4)
    badge = badge.filter(ImageFilter.GaussianBlur(0.5))
    fg.alpha_composite(badge)

    # Искры вокруг эмблемы (в пределах safe zone adaptive-иконки).
    sparkles = [
        (230, 292, 42), (806, 268, 46), (218, 588, 30),
        (822, 470, 26), (326, 716, 22), (688, 206, 22),
        (586, 736, 18), (172, 452, 17),
    ]
    for sx, sy, sr in sparkles:
        draw_sparkle(fg, sx, sy, sr)

    # Мелкие светящиеся точки.
    dots = [(288, 214, 6), (748, 348, 7), (256, 672, 6),
            (812, 716, 7), (468, 150, 5), (560, 778, 5)]
    dl = ImageDraw.Draw(fg)
    for dx, dy, dr in dots:
        dl.ellipse([dx - dr, dy - dr, dx + dr, dy + dr],
                   fill=(255, 255, 255, 210))
    return fg

def rounded_icon(master: Image.Image, radius: int = 218) -> Image.Image:
    mask = Image.new("L", master.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        [0, 0, master.width - 1, master.height - 1], radius=radius, fill=255)
    out = master.copy()
    out.putalpha(mask)
    return out


def round_icon(master: Image.Image) -> Image.Image:
    mask = Image.new("L", master.size, 0)
    ImageDraw.Draw(mask).ellipse([0, 0, master.width - 1, master.height - 1], fill=255)
    out = master.copy()
    out.putalpha(mask)
    # Тонкая светлая окантовка по кругу.
    ring = Image.new("RGBA", master.size, (0, 0, 0, 0))
    ImageDraw.Draw(ring).ellipse([8, 8, master.width - 9, master.height - 9],
                                 outline=(255, 255, 255, 110), width=10)
    ring = ring.filter(ImageFilter.GaussianBlur(1.5))
    ring.putalpha(Image.composite(ring.getchannel("A"), Image.new("L", master.size, 0), mask))
    out.alpha_composite(ring)
    return out


def save_png(img: Image.Image, path: str, size: int) -> None:
    os.makedirs(os.path.dirname(path), exist_ok=True)
    if img.size != (size, size):
        img = img.resize((size, size), Image.Resampling.LANCZOS)
    img.save(path, "PNG", optimize=True)


def write_adaptive_xml() -> None:
    anydpi = os.path.join(RES_DIR, "mipmap-anydpi-v26")
    os.makedirs(anydpi, exist_ok=True)
    content = """<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background"/>
    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
</adaptive-icon>
"""
    for name in ("ic_launcher.xml", "ic_launcher_round.xml"):
        with open(os.path.join(anydpi, name), "w", encoding="utf-8") as f:
            f.write(content)


def ensure_background_color() -> None:
    colors_path = os.path.join(RES_DIR, "values", "colors.xml")
    with open(colors_path, "r", encoding="utf-8") as f:
        text = f.read()
    if "ic_launcher_background" not in text:
        insertion = '    <color name="ic_launcher_background">#0D5CE5</color>\n'
        text = text.replace("</resources>", insertion + "</resources>")
        with open(colors_path, "w", encoding="utf-8") as f:
            f.write(text)


def main() -> None:
    background = make_background()
    foreground = make_foreground_master()
    master = background.copy()
    master.alpha_composite(foreground)

    # Сохраняем мастер-иконку 1024x1024 со скруглёнными углами.
    legacy_master = rounded_icon(master)
    legacy_master.save(APP_ICON_PATH, "PNG", optimize=True)
    print(f"Saved {APP_ICON_PATH} ({legacy_master.width}x{legacy_master.height})")

    round_master = round_icon(master)

    for folder, legacy_size, foreground_size in DENSITIES:
        base = os.path.join(RES_DIR, folder)
        os.makedirs(base, exist_ok=True)
        save_png(legacy_master, os.path.join(base, "ic_launcher.png"), legacy_size)
        save_png(round_master, os.path.join(base, "ic_launcher_round.png"), legacy_size)
        save_png(foreground, os.path.join(base, "ic_launcher_foreground.png"), foreground_size)
        print(f"Updated {folder}: {legacy_size}px launcher, {foreground_size}px foreground")

    write_adaptive_xml()
    ensure_background_color()
    print("Adaptive icon XML and background color are ready.")


if __name__ == "__main__":
    main()
