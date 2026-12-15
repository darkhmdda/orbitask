"""Genera docs/readme/banner.svg, los separadores animados y el muestrario de colores.

Uso (desde la raíz del repo):

    python3 docs/readme/tools/build_banner.py RUTA/Montserrat-variable.ttf

Necesita `fonttools` y `pillow`. Montserrat (OFL) se descarga de
github.com/google/fonts. Todo el texto se convierte en trazos, así que el SVG
no depende de las fuentes del sistema; el logo va incrustado en base64.
"""

import base64
import io
import random
import sys
import tempfile
from pathlib import Path

from fontTools.ttLib import TTFont
from fontTools.varLib import instancer
from PIL import Image

sys.path.insert(0, str(Path(__file__).parent))
from textpath import TextPath  # noqa: E402

ROOT = Path(__file__).resolve().parents[3]
OUT = ROOT / "docs" / "readme"

# Colores de la marca (branding/build_branding.py).
BG = "#09090F"
O_STOPS = [(0, "#4F7BFF"), (0.45, "#A88CFF"), (0.75, "#FF8F7A"), (1, "#FF5A5F")]
RING_STOPS = [(0, "#46E0FF"), (0.25, "#5B8CFF"), (0.5, "#9A5CFF"), (0.75, "#FF5C9E"), (1, "#FFA24C")]

W, H = 1280, 420


def stops(items, opacity=None):
    extra = f' stop-opacity="{opacity}"' if opacity is not None else ""
    return "".join(f'<stop offset="{o}" stop-color="{c}"{extra}/>' for o, c in items)


def instance(variable_font, weight):
    font = TTFont(variable_font)
    instancer.instantiateVariableFont(font, {"wght": weight}, inplace=True)
    tmp = tempfile.NamedTemporaryFile(suffix=".ttf", delete=False)
    font.save(tmp.name)
    return TextPath(tmp.name)


def logo_base64():
    """Marca transparente, reducida de tamaño y a 96 colores (PNG con paleta)."""
    image = Image.open(ROOT / "branding" / "orbitask-mark.png").convert("RGBA")
    image = image.resize((400, round(400 * image.height / image.width)), Image.LANCZOS)
    small = image.quantize(colors=96, method=Image.Quantize.FASTOCTREE, dither=Image.Dither.NONE)
    buffer = io.BytesIO()
    small.save(buffer, format="PNG", optimize=True)
    return base64.b64encode(buffer.getvalue()).decode(), image.size


def banner(variable_font):
    bold = instance(variable_font, 700)
    medium = instance(variable_font, 500)
    semibold = instance(variable_font, 600)

    logo, (lw, lh) = logo_base64()
    logo_w = 330
    logo_h = logo_w * lh / lw
    cx, cy = 320, 205

    # Nombre, lema y etiquetas, convertidos en trazos.
    text_x = 565
    name_d, name_w = bold.render("Orbitask", text_x, 205, 128, tracking=-0.01)
    tag_d, _ = medium.render("Tus tareas, siempre en órbita.", text_x + 4, 262, 32)

    pills = ["Android", "Windows", "Linux", "Web", "Local + nube"]
    pill_svg = []
    px = text_x + 2
    for label in pills:
        size = 18
        tw = semibold.width(label, size, tracking=0.02)
        pw = tw + 32
        d, _ = semibold.render(label, px + 16, 327, size, tracking=0.02)
        pill_svg.append(
            f'<rect x="{px:.1f}" y="302" width="{pw:.1f}" height="36" rx="18" class="pill"/>'
            f'<path d="{d}" class="pill-text"/>'
        )
        px += pw + 10
    tags_right = px - 10

    # Estrellas que parpadean (posiciones fijas para que el SVG sea estable).
    rng = random.Random(7)
    stars = []
    for i in range(46):
        x, y = rng.uniform(16, W - 16), rng.uniform(16, H - 16)
        if text_x - 45 < x < tags_right + 20 and 90 < y < 350:
            continue  # que no tapen el texto
        r = rng.choice([0.8, 1.0, 1.2, 1.6])
        delay = rng.uniform(0, 6)
        dur = rng.uniform(3.5, 7)
        stars.append(
            f'<circle cx="{x:.0f}" cy="{y:.0f}" r="{r}" class="star" '
            f'style="animation-delay:-{delay:.1f}s;animation-duration:{dur:.1f}s"/>'
        )

    name_left, name_right = text_x, text_x + name_w

    svg = f'''<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" viewBox="0 0 {W} {H}" width="{W}" height="{H}" role="img" aria-labelledby="t d">
<title id="t">Orbitask</title>
<desc id="d">Tus tareas, siempre en órbita. Android, Windows, Linux y web, sin conexión y con sincronización.</desc>
<style>
.star{{fill:#E9E4FF;animation:twinkle 5s ease-in-out infinite}}
.pill{{fill:#ffffff;fill-opacity:.06;stroke:#A88CFF;stroke-opacity:.45;stroke-width:1.2}}
.pill-text{{fill:#DCD4FF}}
.glow{{transform-box:fill-box;transform-origin:center;animation:pulse 4.8s ease-in-out infinite}}
.orbit{{transform-origin:0 0;animation:spin 11s linear infinite}}
.orbit2{{transform-origin:0 0;animation:spin 17s linear infinite reverse}}
.shine{{animation:sweep 5.5s cubic-bezier(.45,0,.2,1) infinite}}
.float{{animation:float 7s ease-in-out infinite}}
@keyframes twinkle{{0%,100%{{opacity:.15}}50%{{opacity:.95}}}}
@keyframes pulse{{0%,100%{{opacity:.55;transform:scale(.92)}}50%{{opacity:1;transform:scale(1.06)}}}}
@keyframes spin{{to{{transform:rotate(360deg)}}}}
@keyframes sweep{{0%{{transform:translateX(-260px)}}55%,100%{{transform:translateX({name_w + 260:.0f}px)}}}}
@keyframes float{{0%,100%{{transform:translateY(0)}}50%{{transform:translateY(-6px)}}}}
@media (prefers-reduced-motion: reduce){{
  .star,.glow,.orbit,.orbit2,.shine,.float{{animation:none}}
  .shine{{opacity:0}}
}}
</style>
<defs>
<linearGradient id="name" x1="{name_left}" y1="0" x2="{name_right:.0f}" y2="0" gradientUnits="userSpaceOnUse">{stops(O_STOPS)}</linearGradient>
<linearGradient id="ring" x1="0" y1="0" x2="1" y2="0">{stops(RING_STOPS)}</linearGradient>
<linearGradient id="shine" x1="0" y1="0" x2="1" y2="0">
<stop offset="0" stop-color="#ffffff" stop-opacity="0"/><stop offset=".5" stop-color="#ffffff" stop-opacity=".75"/><stop offset="1" stop-color="#ffffff" stop-opacity="0"/>
</linearGradient>
<radialGradient id="halo"><stop offset="0" stop-color="#7A5CFF" stop-opacity=".55"/><stop offset=".55" stop-color="#5B3CCF" stop-opacity=".18"/><stop offset="1" stop-color="#000" stop-opacity="0"/></radialGradient>
<radialGradient id="nebula1" cx="0.12" cy="0.1" r="0.6"><stop offset="0" stop-color="#4F7BFF" stop-opacity=".22"/><stop offset="1" stop-color="#4F7BFF" stop-opacity="0"/></radialGradient>
<radialGradient id="nebula2" cx="0.92" cy="0.95" r="0.55"><stop offset="0" stop-color="#FF5C9E" stop-opacity=".16"/><stop offset="1" stop-color="#FF5C9E" stop-opacity="0"/></radialGradient>
<clipPath id="card"><rect width="{W}" height="{H}" rx="28"/></clipPath>
<clipPath id="nameclip"><path d="{name_d}"/></clipPath>
<radialGradient id="dot"><stop offset="0" stop-color="#ffffff"/><stop offset=".35" stop-color="#46E0FF"/><stop offset="1" stop-color="#46E0FF" stop-opacity="0"/></radialGradient>
<radialGradient id="dot2"><stop offset="0" stop-color="#ffffff"/><stop offset=".35" stop-color="#FFA24C"/><stop offset="1" stop-color="#FFA24C" stop-opacity="0"/></radialGradient>
</defs>
<g clip-path="url(#card)">
<rect width="{W}" height="{H}" fill="{BG}"/>
<rect width="{W}" height="{H}" fill="url(#nebula1)"/>
<rect width="{W}" height="{H}" fill="url(#nebula2)"/>
{"".join(stars)}
<ellipse cx="{cx}" cy="{cy}" rx="210" ry="170" fill="url(#halo)" class="glow"/>
<g transform="translate({cx} {cy}) rotate(-14) scale(1 .32)">
<circle r="220" fill="none" stroke="url(#ring)" stroke-opacity=".28" stroke-width="2.4"/>
<g class="orbit"><circle cx="220" r="12" fill="url(#dot)"/></g>
</g>
<g transform="translate({cx} {cy}) rotate(10) scale(1 .22)">
<circle r="190" fill="none" stroke="#A88CFF" stroke-opacity=".14" stroke-width="2" stroke-dasharray="3 9"/>
<g class="orbit2"><circle cx="-190" r="9" fill="url(#dot2)"/></g>
</g>
<g class="float"><image x="{cx - logo_w / 2:.1f}" y="{cy - logo_h / 2:.1f}" width="{logo_w}" height="{logo_h:.1f}" xlink:href="data:image/png;base64,{logo}" href="data:image/png;base64,{logo}"/></g>
<path d="{name_d}" fill="url(#name)"/>
<g clip-path="url(#nameclip)"><g transform="translate({name_left + 40} 0) skewX(-18)"><rect x="-200" y="60" width="200" height="180" fill="url(#shine)" class="shine"/></g></g>
<path d="{tag_d}" fill="#C9C1EE"/>
{"".join(pill_svg)}
<rect x=".5" y=".5" width="{W - 1}" height="{H - 1}" rx="27.5" fill="none" stroke="#ffffff" stroke-opacity=".08"/>
</g>
</svg>
'''
    return svg


def divider(name, gradient, flip=False):
    """Separador fino con una luz que lo recorre."""
    w, h = 1200, 24
    g = stops(gradient)
    return f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" width="{w}" height="{h}" role="img" aria-label="Separador">
<style>
.run{{animation:run 6s ease-in-out infinite{' reverse' if flip else ''}}}
.dot{{animation:blink 3s ease-in-out infinite}}
@keyframes run{{0%{{transform:translateX(-160px)}}100%{{transform:translateX({w}px)}}}}
@keyframes blink{{0%,100%{{opacity:.35}}50%{{opacity:1}}}}
@media (prefers-reduced-motion: reduce){{.run,.dot{{animation:none}}.run{{opacity:0}}}}
</style>
<defs>
<linearGradient id="{name}" x1="0" y1="0" x2="1" y2="0">{g}</linearGradient>
<linearGradient id="{name}f" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#fff" stop-opacity="0"/><stop offset=".08" stop-color="#fff"/><stop offset=".92" stop-color="#fff"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></linearGradient>
<mask id="{name}m"><rect width="{w}" height="{h}" fill="url(#{name}f)"/></mask>
<linearGradient id="{name}l" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#fff" stop-opacity="0"/><stop offset=".5" stop-color="#fff" stop-opacity=".95"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></linearGradient>
</defs>
<g mask="url(#{name}m)">
<rect x="0" y="{h / 2 - 1.5}" width="{w}" height="3" rx="1.5" fill="url(#{name})" opacity=".85"/>
<rect x="0" y="{h / 2 - 2.5}" width="160" height="5" rx="2.5" fill="url(#{name}l)" class="run"/>
</g>
<circle cx="{w / 2}" cy="{h / 2}" r="6" fill="{BG}" stroke="url(#{name})" stroke-width="2"/>
<circle cx="{w / 2}" cy="{h / 2}" r="2.4" fill="#A88CFF" class="dot"/>
</svg>
'''


PALETTE = [
    ("Espacio", "#09090F"),
    ("Azul órbita", "#4F7BFF"),
    ("Cian", "#46E0FF"),
    ("Violeta", "#9A5CFF"),
    ("Lavanda", "#A88CFF"),
    ("Rosa", "#FF5C9E"),
    ("Coral", "#FF8F7A"),
    ("Naranja", "#FFA24C"),
]


def palette(variable_font):
    """Muestrario de colores de la marca (estático, texto en trazos)."""
    semibold = instance(variable_font, 600)
    mono = instance(variable_font, 500)
    w, h = 1200, 300
    col = (w - 80) / len(PALETTE)
    parts = []
    for i, (name, color) in enumerate(PALETTE):
        cx = 40 + col * i + col / 2
        stroke = ' stroke="#ffffff" stroke-opacity=".35" stroke-width="2"' if color == BG else ""
        parts.append(f'<circle cx="{cx:.1f}" cy="150" r="44" fill="{color}"{stroke}/>')
        nw = semibold.width(name, 19)
        d, _ = semibold.render(name, cx - nw / 2, 230, 19)
        parts.append(f'<path d="{d}" fill="#EDE9FF"/>')
        hw = mono.width(color, 16, tracking=0.04)
        d, _ = mono.render(color, cx - hw / 2, 258, 16, tracking=0.04)
        parts.append(f'<path d="{d}" fill="#A79FCC"/>')
    title_d, _ = semibold.render("Degradado del anillo", 40, 52, 18, tracking=0.02)
    return f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" width="{w}" height="{h}" role="img" aria-label="Colores de la marca Orbitask">
<defs><linearGradient id="pr" x1="0" y1="0" x2="1" y2="0">{stops(RING_STOPS)}</linearGradient></defs>
<rect width="{w}" height="{h}" rx="24" fill="#120F1E"/>
<rect x=".5" y=".5" width="{w - 1}" height="{h - 1}" rx="23.5" fill="none" stroke="#A88CFF" stroke-opacity=".25"/>
<path d="{title_d}" fill="#A79FCC"/>
<rect x="270" y="38" width="{w - 310}" height="16" rx="8" fill="url(#pr)"/>
{"".join(parts)}
</svg>
'''


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / "banner.svg").write_text(banner(sys.argv[1]), encoding="utf-8")
    (OUT / "divider.svg").write_text(divider("dv", RING_STOPS), encoding="utf-8")
    (OUT / "divider-alt.svg").write_text(divider("dva", O_STOPS, flip=True), encoding="utf-8")
    (OUT / "colores.svg").write_text(palette(sys.argv[1]), encoding="utf-8")
    for name in ("banner.svg", "divider.svg", "divider-alt.svg", "colores.svg"):
        print(name, (OUT / name).stat().st_size // 1024, "KB")


if __name__ == "__main__":
    main()
