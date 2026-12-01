"""Gera os ícones do ShopFlow (sacola branca sobre o índigo da marca base).

PNG puro (zlib, sem dependências), com supersampling para bordas suaves.
A cor é a da marca base do Design System (DsPalette.indigo600). Uso:
    python tool/make_icons.py web
"""
import math
import struct
import sys
import zlib
from pathlib import Path

BRAND = (0x4F, 0x46, 0xE5)  # DsBrands.base / DsPalette.indigo600
WHITE = (255, 255, 255)


def rounded_rect(x, y, x0, y0, x1, y1, r):
    """Ponto (x, y) dentro de um retângulo de cantos arredondados?"""
    if x < x0 or x > x1 or y < y0 or y > y1:
        return False
    cx = min(max(x, x0 + r), x1 - r)
    cy = min(max(y, y0 + r), y1 - r)
    return (x - cx) ** 2 + (y - cy) ** 2 <= r * r


def bag(x, y, s):
    """Sacola de compras em coordenadas 0..1, escalada por s em torno do centro."""
    x = (x - 0.5) / s + 0.5
    y = (y - 0.5) / s + 0.5
    # Corpo da sacola
    if rounded_rect(x, y, 0.25, 0.40, 0.75, 0.80, 0.07):
        return True
    # Alça: arco (anel) na metade superior
    d = math.hypot(x - 0.5, y - 0.40)
    if y <= 0.42 and 0.105 <= d <= 0.155:
        return True
    return False


def holes(x, y, s):
    """Dois furos onde a alça entra na sacola."""
    x = (x - 0.5) / s + 0.5
    y = (y - 0.5) / s + 0.5
    for hx in (0.37, 0.63):
        if math.hypot(x - hx, y - 0.50) <= 0.03:
            return True
    return False


def render(size, *, maskable):
    ss = 3 if size >= 128 else 4
    corner = 0 if maskable else 0.22  # maskable: fundo cheio (o SO recorta)
    scale = 0.78 if maskable else 1.0  # maskable: desenho na zona segura
    rows = []
    for py in range(size):
        row = bytearray([0])  # filtro PNG "None"
        for px in range(size):
            bg = fg = 0
            for sy in range(ss):
                for sx in range(ss):
                    x = (px + (sx + 0.5) / ss) / size
                    y = (py + (sy + 0.5) / ss) / size
                    if corner == 0 or rounded_rect(x, y, 0, 0, 1, 1, corner):
                        if bag(x, y, scale) and not holes(x, y, scale):
                            fg += 1
                        else:
                            bg += 1
            n = ss * ss
            a = (bg + fg) / n
            if a == 0:
                row += bytes((0, 0, 0, 0))
                continue
            t = fg / (bg + fg)
            rgb = [round(BRAND[i] * (1 - t) + WHITE[i] * t) for i in range(3)]
            row += bytes((*rgb, round(a * 255)))
        rows.append(bytes(row))
    return png(size, size, b"".join(rows))


def png(w, h, raw):
    def chunk(tag, data):
        c = tag + data
        return struct.pack(">I", len(data)) + c + struct.pack(">I", zlib.crc32(c))

    ihdr = struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0)  # RGBA 8 bits
    return (
        b"\x89PNG\r\n\x1a\n"
        + chunk(b"IHDR", ihdr)
        + chunk(b"IDAT", zlib.compress(raw, 9))
        + chunk(b"IEND", b"")
    )


SVG = """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100">
  <title>ShopFlow</title>
  <rect width="100" height="100" rx="22" fill="#4F46E5"/>
  <path d="M34.5 42 A15.5 15.5 0 0 1 65.5 42" fill="none" stroke="#fff" stroke-width="5"/>
  <rect x="25" y="40" width="50" height="40" rx="7" fill="#fff"/>
  <circle cx="37" cy="50" r="3" fill="#4F46E5"/>
  <circle cx="63" cy="50" r="3" fill="#4F46E5"/>
</svg>
"""


def main():
    web = Path(sys.argv[1])
    targets = {
        web / "favicon.png": (32, False),
        web / "icons" / "Icon-192.png": (192, False),
        web / "icons" / "Icon-512.png": (512, False),
        web / "icons" / "Icon-maskable-192.png": (192, True),
        web / "icons" / "Icon-maskable-512.png": (512, True),
    }
    for path, (size, maskable) in targets.items():
        path.write_bytes(render(size, maskable=maskable))
        print(f"{path.name}: {size}x{size}{' (maskable)' if maskable else ''}")
    (web / "favicon.svg").write_text(SVG, encoding="utf-8")
    print("favicon.svg")


if __name__ == "__main__":
    main()
