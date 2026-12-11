"""Genera el ícono de Recíclame: moai + flechas de reciclaje.

Uso: python3 gen_icon.py  -> icon.svg, icon.png (1024), icon_fg.png (adaptativo)
"""
import math
import cairosvg

def arc_arrow(cx, cy, r, a0, a1, w, color):
    """Arco con punta de flecha al final (ángulos en grados, sentido horario)."""
    def pt(a, rr):
        t = math.radians(a)
        return cx + rr * math.cos(t), cy + rr * math.sin(t)
    x0, y0 = pt(a0, r)
    x1, y1 = pt(a1 - 12, r)
    large = 1 if (a1 - 12 - a0) % 360 > 180 else 0
    path = f'<path d="M {x0:.1f} {y0:.1f} A {r} {r} 0 {large} 1 {x1:.1f} {y1:.1f}" fill="none" stroke="{color}" stroke-width="{w}" stroke-linecap="round"/>'
    # Punta
    tip = pt(a1, r)
    o = pt(a1 - 14, r + w * 0.95)
    i = pt(a1 - 14, r - w * 0.95)
    head = f'<path d="M {tip[0]:.1f} {tip[1]:.1f} L {o[0]:.1f} {o[1]:.1f} L {i[0]:.1f} {i[1]:.1f} Z" fill="{color}" stroke="{color}" stroke-width="{w*0.25}" stroke-linejoin="round"/>'
    return path + head

def moai(scale=1.0, tx=0, ty=0, stone="#2B2F45", shade="#1B1E2E", light="#454B6B"):
    g = f'<g transform="translate({tx} {ty}) scale({scale})">'
    # Pukao (tocado rojo de escoria volcánica)
    g += '<path d="M 432 292 Q 512 248 592 292 L 588 318 Q 512 300 436 318 Z" fill="#B5543C"/>'
    # Cabeza
    g += f'<path d="M 424 318 Q 512 296 600 318 L 612 520 Q 622 600 600 668 L 590 740 L 434 740 L 424 668 Q 402 600 412 520 Z" fill="{stone}"/>'
    # Orejas alargadas
    g += f'<path d="M 412 430 Q 392 440 394 520 Q 396 600 416 612 L 424 600 L 418 440 Z" fill="{light}"/>'
    g += f'<path d="M 612 430 Q 632 440 630 520 Q 628 600 608 612 L 600 600 L 606 440 Z" fill="{light}"/>'
    # Ceja marcada
    g += f'<path d="M 420 410 Q 512 388 604 410 L 604 436 Q 512 418 420 436 Z" fill="{light}"/>'
    # Cuencas de los ojos
    g += f'<ellipse cx="468" cy="452" rx="34" ry="14" fill="{shade}"/>'
    g += f'<ellipse cx="556" cy="452" rx="34" ry="14" fill="{shade}"/>'
    # Nariz larga
    g += f'<path d="M 500 430 L 524 430 L 548 590 Q 512 606 476 590 Z" fill="{light}"/>'
    g += f'<path d="M 476 590 Q 512 606 548 590 L 544 600 Q 512 614 480 600 Z" fill="{shade}"/>'
    # Boca (labios apretados)
    g += f'<path d="M 462 640 Q 512 630 562 640 L 560 652 Q 512 644 464 652 Z" fill="{shade}"/>'
    # Mentón
    g += f'<path d="M 470 690 Q 512 712 554 690 L 552 700 Q 512 722 472 700 Z" fill="{shade}"/>'
    # Hombros
    g += f'<path d="M 380 740 L 644 740 L 676 812 L 348 812 Z" fill="{stone}"/>'
    g += '</g>'
    return g

def svg(background=True):
    s = '<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024">'
    s += '<defs><linearGradient id="bg" x1="0" y1="0" x2="0" y2="1">'
    s += '<stop offset="0" stop-color="#6C3CE9"/><stop offset="1" stop-color="#1E3A8A"/></linearGradient></defs>'
    if background:
        s += '<rect width="1024" height="1024" rx="0" fill="url(#bg)"/>'
        # Horizonte de mar
        s += '<path d="M 0 812 L 1024 812 L 1024 1024 L 0 1024 Z" fill="#0EA5E9" opacity="0.35"/>'
    green = "#4ADE80"
    for a0 in (-80, 40, 160):
        s += arc_arrow(512, 540, 330, a0, a0 + 100, 44, green)
    s += moai(scale=0.86, tx=72, ty=84)
    s += '</svg>'
    return s

open("icon.svg", "w").write(svg())
cairosvg.svg2png(bytestring=svg().encode(), write_to="icon.png", output_width=1024, output_height=1024)
# Primer plano para ícono adaptativo de Android (fondo aparte, zona segura 66%).
fg = svg(background=False).replace('<svg ', '<svg ', 1)
inner = fg  # el plugin agrega un margen de 16%
cairosvg.svg2png(bytestring=inner.encode(), write_to="icon_fg.png", output_width=1024, output_height=1024)
print("ok")

# Moai solo, fondo transparente, para el botón de Vanaŋa.
m = ('<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="330 230 364 600">'
     + moai(stone="#D6D3D1", shade="#57534E", light="#F5F5F4") + '</svg>')
cairosvg.svg2png(bytestring=m.encode(), write_to="vananga_moai.png", output_width=220, output_height=363)
print("moai ok")
