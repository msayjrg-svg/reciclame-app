"""Ícono v2 de Recíclame: flechas de reciclaje azul pastel con la isla de
Rapa Nui en verde, sobre fondo blanco (diseño de Mario).

Uso: python3 gen_icon_v2.py -> icon.png (1024) e icon_fg.png (adaptativo)
"""
import math
import cairosvg

# Contorno aproximado de Rapa Nui (longitud, latitud).
COAST = [
    (-109.452, -27.192), (-109.436, -27.176), (-109.433, -27.152), (-109.424, -27.128),
    (-109.408, -27.094), (-109.383, -27.070), (-109.352, -27.062), (-109.322, -27.068),
    (-109.292, -27.073), (-109.262, -27.082), (-109.236, -27.094), (-109.226, -27.108),
    (-109.244, -27.124), (-109.280, -27.128), (-109.318, -27.148), (-109.360, -27.166),
    (-109.402, -27.186), (-109.432, -27.200),
]
CRATERS = {  # volcanes: Rano Kau, Terevaka, Poike
    "kau": (-109.437, -27.185), "terevaka": (-109.380, -27.085), "poike": (-109.243, -27.103),
}

def project(pts, cx, cy, width):
    lons = [p[0] for p in pts]; lats = [p[1] for p in pts]
    minx, maxx, miny, maxy = min(lons), max(lons), min(lats), max(lats)
    k = width / (maxx - minx)
    h = (maxy - miny) * k
    f = lambda lo, la: (cx - width / 2 + (lo - minx) * k, cy - h / 2 + (maxy - la) * k)
    return f

def smooth_path(points):
    """Curva cerrada Catmull-Rom -> Bézier."""
    n = len(points)
    d = f"M {points[0][0]:.1f} {points[0][1]:.1f} "
    for i in range(n):
        p0, p1, p2, p3 = points[i - 1], points[i], points[(i + 1) % n], points[(i + 2) % n]
        c1 = (p1[0] + (p2[0] - p0[0]) / 6, p1[1] + (p2[1] - p0[1]) / 6)
        c2 = (p2[0] - (p3[0] - p1[0]) / 6, p2[1] - (p3[1] - p1[1]) / 6)
        d += f"C {c1[0]:.1f} {c1[1]:.1f} {c2[0]:.1f} {c2[1]:.1f} {p2[0]:.1f} {p2[1]:.1f} "
    return d + "Z"

def arrow(cx, cy, r, a0, a1, w, color, edge):
    def pt(a, rr):
        t = math.radians(a); return cx + rr * math.cos(t), cy + rr * math.sin(t)
    x0, y0 = pt(a0, r); x1, y1 = pt(a1 - 14, r)
    body = (f'<path d="M {x0:.1f} {y0:.1f} A {r} {r} 0 0 1 {x1:.1f} {y1:.1f}" fill="none" '
            f'stroke="{color}" stroke-width="{w}" stroke-linecap="round"/>')
    tip = pt(a1, r); o = pt(a1 - 16, r + w * 0.95); i = pt(a1 - 16, r - w * 0.95)
    head = (f'<path d="M {tip[0]:.1f} {tip[1]:.1f} L {o[0]:.1f} {o[1]:.1f} L {i[0]:.1f} {i[1]:.1f} Z" '
            f'fill="{color}" stroke="{color}" stroke-width="{w*0.3:.1f}" stroke-linejoin="round"/>')
    # Brillo interior para dar volumen suave.
    shine = (f'<path d="M {x0:.1f} {y0:.1f} A {r} {r} 0 0 1 {x1:.1f} {y1:.1f}" fill="none" '
             f'stroke="{edge}" stroke-width="{w*0.18:.1f}" stroke-linecap="round" opacity="0.6"/>')
    return body + head + shine

def svg(background=True):
    s = '<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024">'
    if background:
        s += '<rect width="1024" height="1024" fill="#FFFFFF"/>'
    blue, shine = "#6CB8E6", "#D6EEFB"
    for a0 in (-75, 45, 165):
        s += arrow(512, 512, 370, a0, a0 + 98, 84, blue, shine)
    f = project(COAST, 512, 515, 560)
    pts = [f(lo, la) for lo, la in COAST]
    path = smooth_path(pts)
    s += f'<path d="{path}" fill="#5FB37A" transform="translate(0 8)" opacity="0.35"/>'  # sombra
    s += f'<path d="{path}" fill="#8FD6A2" stroke="#5FB37A" stroke-width="8" stroke-linejoin="round"/>'
    for x, y in (f(*c) for c in CRATERS.values()):
        s += f'<circle cx="{x:.1f}" cy="{y:.1f}" r="20" fill="#5FB37A"/>'
    s += '</svg>'
    return s

cairosvg.svg2png(bytestring=svg().encode(), write_to="icon.png", output_width=1024, output_height=1024)
cairosvg.svg2png(bytestring=svg(background=False).encode(), write_to="icon_fg.png", output_width=1024, output_height=1024)
print("ok")
