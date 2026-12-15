"""Monta las capturas en marcos (ventana y teléfonos) sobre fondo de la marca.

Uso: python3 docs/readme/tools/compose.py CARPETA_CAPTURAS

Genera docs/readme/vitrina.webp y docs/readme/temas.webp. Necesita Pillow.
"""

import random
import sys
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[3]
OUT = ROOT / "docs" / "readme"
SHOTS = Path(sys.argv[1] if len(sys.argv) > 1 else ".")

BG = (9, 9, 15)


def hex_rgb(value):
    value = value.lstrip("#")
    return tuple(int(value[i:i + 2], 16) for i in (0, 2, 4))


def rounded_mask(size, radius, scale=3):
    """Máscara de esquinas redondeadas con antialiasing (supermuestreo)."""
    w, h = size
    big = Image.new("L", (w * scale, h * scale), 0)
    ImageDraw.Draw(big).rounded_rectangle((0, 0, w * scale - 1, h * scale - 1), radius * scale, fill=255)
    return big.resize(size, Image.LANCZOS)


def background(size, seed=3):
    """Fondo oscuro con nebulosas en los colores de la marca y estrellas."""
    w, h = size
    base = Image.new("RGB", size, BG)
    glow = Image.new("RGB", size, (0, 0, 0))
    draw = ImageDraw.Draw(glow)
    blobs = [
        (0.18, 0.25, 0.42, "#4F7BFF", 0.55),
        (0.82, 0.30, 0.40, "#9A5CFF", 0.60),
        (0.55, 0.95, 0.45, "#FF5C9E", 0.35),
        (0.95, 0.90, 0.30, "#FFA24C", 0.22),
        (0.05, 0.85, 0.30, "#46E0FF", 0.22),
    ]
    for cx, cy, r, color, alpha in blobs:
        rgb = hex_rgb(color)
        radius = r * max(w, h)
        x, y = cx * w, cy * h
        fill = tuple(int(c * alpha) for c in rgb)
        draw.ellipse((x - radius, y - radius * 0.7, x + radius, y + radius * 0.7), fill=fill)
    glow = glow.filter(ImageFilter.GaussianBlur(max(w, h) * 0.12))
    base = ImageChops.add(base, glow)

    rng = random.Random(seed)
    stars = ImageDraw.Draw(base)
    for _ in range(int(w * h / 9000)):
        x, y = rng.uniform(0, w), rng.uniform(0, h)
        r = rng.choice([0.8, 1.1, 1.5, 2.0])
        v = rng.randint(120, 235)
        stars.ellipse((x - r, y - r, x + r, y + r), fill=(v, v - 6, min(255, v + 20)))
    return base.convert("RGBA")


def shadow_layer(size, shape_mask, offset, blur, opacity, color=(0, 0, 0)):
    layer = Image.new("RGBA", size, color + (0,))
    alpha = Image.new("L", size, 0)
    alpha.paste(shape_mask.point(lambda v: int(v * opacity)), offset)
    alpha = alpha.filter(ImageFilter.GaussianBlur(blur))
    layer.putalpha(alpha)
    return layer


def phone(screen_path, width):
    """Teléfono genérico: cuerpo oscuro, bisel fino y cámara perforada."""
    screen = Image.open(screen_path).convert("RGBA")
    bezel = round(width * 0.035)
    sw = width - 2 * bezel
    sh = round(sw * screen.height / screen.width)
    height = sh + 2 * bezel
    radius = round(width * 0.14)

    body = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    frame = Image.new("RGBA", (width, height), (24, 22, 34, 255))
    body.paste(frame, (0, 0), rounded_mask((width, height), radius))
    # Borde iluminado.
    ring = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    ImageDraw.Draw(ring).rounded_rectangle((1, 1, width - 2, height - 2), radius, outline=(150, 130, 220, 150), width=max(2, width // 220))
    body.alpha_composite(ring)

    screen = screen.resize((sw, sh), Image.LANCZOS)
    body.paste(screen, (bezel, bezel), rounded_mask((sw, sh), radius - bezel))
    cam = round(width * 0.028)
    cx = width // 2
    cy = bezel + round(width * 0.045)
    ImageDraw.Draw(body).ellipse((cx - cam, cy - cam, cx + cam, cy + cam), fill=(6, 6, 10, 255))
    return body


def window(screen_path, width):
    """Ventana de escritorio genérica: barra con el título y tres botones."""
    screen = Image.open(screen_path).convert("RGBA")
    bar = round(width * 0.03)
    sh = round(width * screen.height / screen.width)
    height = sh + bar
    radius = round(width * 0.012)
    win = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    chrome = Image.new("RGBA", (width, height), (20, 18, 30, 255))
    win.paste(chrome, (0, 0), rounded_mask((width, height), radius))
    win.paste(screen.resize((width, sh), Image.LANCZOS), (0, bar))
    d = ImageDraw.Draw(win)
    # Botones: minimizar, maximizar y cerrar (dibujados como líneas).
    s = bar * 0.18
    y = bar / 2
    color = (190, 182, 230, 255)
    lw = max(2, round(bar / 18))
    x = width - bar * 0.8
    d.line((x - s, y - s, x + s, y + s), fill=color, width=lw)
    d.line((x - s, y + s, x + s, y - s), fill=color, width=lw)
    x -= bar * 1.3
    d.rectangle((x - s, y - s, x + s, y + s), outline=color, width=lw)
    x -= bar * 1.3
    d.line((x - s, y, x + s, y), fill=color, width=lw)
    # Logo pequeño a la izquierda.
    mark = Image.open(ROOT / "branding" / "orbitask-mark.png").convert("RGBA")
    mh = round(bar * 0.62)
    mark = mark.resize((round(mh * mark.width / mark.height), mh), Image.LANCZOS)
    win.alpha_composite(mark, (round(bar * 0.45), round((bar - mh) / 2)))
    # Borde.
    outline = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    ImageDraw.Draw(outline).rounded_rectangle((0, 0, width - 1, height - 1), radius, outline=(150, 130, 220, 110), width=2)
    win.alpha_composite(outline)
    return win


def place(canvas, item, center, angle=0.0, glow=None):
    """Coloca [item] girado, con sombra y, opcionalmente, un resplandor de color."""
    if angle:
        item = item.rotate(angle, resample=Image.BICUBIC, expand=True)
    x = round(center[0] - item.width / 2)
    y = round(center[1] - item.height / 2)
    alpha = item.getchannel("A")
    if glow:
        halo = shadow_layer(canvas.size, alpha, (x, y), item.width * 0.09, 0.55, hex_rgb(glow))
        canvas.alpha_composite(halo)
    shade = shadow_layer(canvas.size, alpha, (x + round(item.width * 0.02), y + round(item.width * 0.05)), item.width * 0.05, 0.75)
    canvas.alpha_composite(shade)
    canvas.alpha_composite(item, (x, y))


def save_webp(image, name, quality=82):
    path = OUT / name
    image.convert("RGB").save(path, "WEBP", quality=quality, method=6)
    print(name, image.size, path.stat().st_size // 1024, "KB")


def vitrina():
    size = (2400, 1500)
    canvas = background(size)
    desk = window(SHOTS / "escritorio-inicio.png", 1680)
    place(canvas, desk, (1200, 660), glow="#7A5CFF")
    left = phone(SHOTS / "movil-hoy.png", 430)
    place(canvas, left, (360, 900), angle=7, glow="#4F7BFF")
    right = phone(SHOTS / "movil-detalle.png", 430)
    place(canvas, right, (2040, 900), angle=-7, glow="#FF5C9E")
    save_webp(canvas, "vitrina.webp")


def temas():
    names = ["veldora", "emilia", "rimuru", "marin", "deku", "itsuki", "rem", "gojo"]
    glows = ["#9A5CFF", "#A88CFF", "#46E0FF", "#FF5C9E", "#46E0A0", "#FF5A5F", "#5B8CFF", "#4F7BFF"]
    size = (2600, 1040)
    canvas = background(size, seed=11)
    width = 290
    gap = (size[0] - 160 - width * len(names)) / (len(names) - 1)
    for i, (name, glow) in enumerate(zip(names, glows)):
        item = phone(SHOTS / f"tema-{name}.png", width)
        cx = 80 + width / 2 + i * (width + gap)
        cy = size[1] / 2 + (-40 if i % 2 == 0 else 40)
        place(canvas, item, (cx, cy), angle=(-3 if i % 2 == 0 else 3), glow=glow)
    save_webp(canvas, "temas.webp")


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    vitrina()
    temas()
