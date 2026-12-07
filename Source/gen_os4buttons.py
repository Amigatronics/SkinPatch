#!/usr/bin/env python3
"""Botones de borde estilo AmigaOS 4 (dibujados desde cero) para Ofour y
OfourBlack: up, down, left, right y size, 3 fotogramas [normal][pulsado][inactivo].
uso: gen_os4buttons.py <carpeta Skins>"""
import os, sys
from PIL import Image, ImageDraw
sys.path.insert(0, os.path.dirname(__file__))
from mos2skin import write_ilbm

STYLE = {
 'Ofour': dict(
   edge=[(18, 42, 98), (18, 42, 98), (105, 105, 115)],
   top=[(150, 185, 238), (92, 128, 196), (214, 214, 218)],
   bot=[(84, 122, 194), (60, 94, 166), (176, 176, 182)],
   hi=[(196, 218, 250), (120, 152, 214), (236, 236, 238)],
   tri=[(246, 248, 252), (226, 234, 248), (236, 236, 238)],
   tro=[(24, 44, 88), (16, 32, 70), (120, 120, 128)],
   marg=[(102, 136, 187), (102, 136, 187), (196, 196, 200)]),
 'OfourBlack': dict(
   edge=[(8, 8, 10), (8, 8, 10), (105, 105, 115)],
   top=[(92, 92, 98), (60, 60, 66), (214, 214, 218)],
   bot=[(48, 48, 54), (36, 36, 40), (176, 176, 182)],
   hi=[(130, 130, 136), (80, 80, 86), (236, 236, 238)],
   tri=[(236, 236, 240), (210, 210, 216), (236, 236, 238)],
   tro=[(10, 10, 12), (6, 6, 8), (120, 120, 128)],
   marg=[(44, 44, 48), (44, 44, 48), (196, 196, 200)]),
}
SS = 4   # supermuestreo del triangulo

def lerp(a, b, t): return tuple(int(round(a[k] + (b[k] - a[k]) * t)) for k in range(3))

def button(w, h, kind, f, st):
    # como en OS4: margen del color del marco, cajita con contorno oscuro y
    # triangulo pequeno centrado (el estirado conserva 2 px de cada borde)
    im = Image.new('RGB', (w, h), st['marg'][f])
    for y in range(1, h - 1):
        for x in range(1, w - 1): im.putpixel((x, y), st['edge'][f])
    for y in range(2, h - 2):
        c = lerp(st['top'][f], st['bot'][f], (y - 2) / max(1, h - 5))
        for x in range(2, w - 2): im.putpixel((x, y), c)
    for x in range(2, w - 2): im.putpixel((x, 2), st['hi'][f])
    W, H = w * SS, h * SS
    tri = Image.new('RGBA', (W, H), (0, 0, 0, 0)); d = ImageDraw.Draw(tri)
    cx, cy = W / 2, H / 2
    if kind == 'size':
        pts = [(W * 0.76, H * 0.24), (W * 0.76, H * 0.76), (W * 0.24, H * 0.76)]
    else:
        r = min(W, H) * 0.30
        if kind == 'up':    pts = [(cx, cy - r), (cx + r * 1.15, cy + r * 0.85), (cx - r * 1.15, cy + r * 0.85)]
        if kind == 'down':  pts = [(cx, cy + r), (cx + r * 1.15, cy - r * 0.85), (cx - r * 1.15, cy - r * 0.85)]
        if kind == 'left':  pts = [(cx - r, cy), (cx + r * 0.85, cy - r * 1.15), (cx + r * 0.85, cy + r * 1.15)]
        if kind == 'right': pts = [(cx + r, cy), (cx - r * 0.85, cy - r * 1.15), (cx - r * 0.85, cy + r * 1.15)]
    d.polygon(pts, fill=st['tri'][f] + (255,), outline=st['tro'][f] + (255,), width=max(2, SS // 2))
    tri = tri.resize((w, h), Image.LANCZOS)
    im = im.convert('RGBA'); im.alpha_composite(tri)
    return im.convert('RGB')

def sheet(w, h, kind, st):
    s = Image.new('RGB', (w * 3, h))
    for f in range(3): s.paste(button(w, h, kind, f, st), (f * w, 0))
    return s

def main(skins):
    for skin, st in STYLE.items():
        base = os.path.join(skins, skin)
        if not os.path.isdir(base): continue
        for hdir in sorted(os.listdir(base)):
            p = os.path.join(base, hdir)
            if not (hdir.isdigit() and os.path.isdir(p)): continue
            bh = int(hdir)
            ah = bh - 1 if bh <= 12 else max(10, round(bh * 0.74))   # alto de los botones del borde
            for kind in ('up', 'down', 'left', 'right', 'size'):
                # tamano casi el del hueco del sistema (18x11, 16x10, 18x10 a
                # altura 11): la cajita llena el hueco y deja 1 px de marco
                if kind in ('up', 'down'): w, hh = round(ah * 1.7), ah + 1
                elif kind == 'size': w, hh = round(ah * 1.7), ah
                else: w, hh = round(ah * 1.5), ah
                s = sheet(w, hh, kind, st)
                q = s.quantize(colors=48, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
                write_ilbm(os.path.join(p, kind + '.iff'), q)
        print(skin, 'ok')

if __name__ == '__main__':
    main(sys.argv[1])
