#!/usr/bin/env python3
"""1.5m: skins Ofour/OfourBlack para alturas 11..32.
Botones del borde cuadrados BxB (B = max(14, 3H/4)) estilo OS4; de 25 a 32
las demas imagenes se escalan desde la carpeta 24."""
import os, sys, shutil, struct
from PIL import Image, ImageDraw
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from mos2skin import write_ilbm
from gen_os4buttons import STYLE, button, SS

def dec(path):
    d = open(path, 'rb').read(); i = 12; ch = {}
    while i < len(d):
        t = d[i:i+4]; n = struct.unpack('>I', d[i+4:i+8])[0]; ch[t] = d[i+8:i+8+n]; i += 8 + n + (n & 1)
    w, h, _, _, pl, _, cmp = struct.unpack('>HHhhBBB', ch[b'BMHD'][:11]); cm = ch[b'CMAP']; b = ch[b'BODY']
    rb = ((w + 15) // 16) * 2
    if cmp == 1:
        out = bytearray(); k = 0
        while len(out) < rb * pl * h:
            n = b[k]; k += 1
            if n < 128: out += b[k:k+n+1]; k += n + 1
            elif n > 128: out += bytes([b[k]]) * (257 - n); k += 1
        b = bytes(out)
    im = Image.new('RGB', (w, h)); px = im.load(); k = 0
    for y in range(h):
        rows = [b[k+p*rb:k+(p+1)*rb] for p in range(pl)]; k += rb * pl
        for x in range(w):
            v = sum(((rows[p][x >> 3] >> (7 - (x & 7))) & 1) << p for p in range(pl))
            px[x, y] = tuple(cm[3*v:3*v+3])
    return im

def save(path, im, colors=48):
    q = im.quantize(colors=colors, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
    write_ilbm(path, q)

def gadb(H): return 18   # como el borde derecho del Workbench

def size_btn(w, h, f, st):
    # OS4: sin caja, triangulo blanco perfilado sobre el marco
    im = Image.new('RGB', (w, h), st['marg'][f])
    W, Hh = w * SS, h * SS
    tri = Image.new('RGBA', (W, Hh), (0, 0, 0, 0)); d = ImageDraw.Draw(tri)
    a, b = 0.20, 0.84
    d.polygon([(W * b, Hh * a), (W * b, Hh * b), (W * a, Hh * b)], fill=st['tri'][f] + (255,),
              outline=st['tro'][f] + (255,), width=max(2, SS // 2))
    tri = tri.resize((w, h), Image.LANCZOS)
    im = im.convert('RGBA'); im.alpha_composite(tri); return im.convert('RGB')

def sheet3(w, h, fn):
    s = Image.new('RGB', (w * 3, h))
    for f in range(3): s.paste(fn(f), (f * w, 0))
    return s

def scale_frames(im, H, nfr=3, keep_w=False, transpose=False):
    fw = im.width // nfr
    if transpose:   # framev: ancho = H
        nw, nh = H, im.height
    else:
        nw = fw if keep_w else max(1, round(fw * H / im.height)); nh = H
    out = Image.new('RGB', (nw * nfr, nh))
    for f in range(nfr):
        out.paste(im.crop((f * fw, 0, (f + 1) * fw, im.height)).resize((nw, nh), Image.LANCZOS), (f * nw, 0))
    return out

def build(src_skins, dst_skins):
    for skin, st in STYLE.items():
        src = os.path.join(src_skins, skin); dst = os.path.join(dst_skins, skin)
        if os.path.isdir(dst): shutil.rmtree(dst)
        os.makedirs(dst)
        for f in os.listdir(src):
            if os.path.isfile(os.path.join(src, f)): shutil.copy(os.path.join(src, f), dst)
        for H in range(11, 33):
            p = os.path.join(dst, str(H)); os.makedirs(p)
            if H <= 24:
                for f in os.listdir(os.path.join(src, str(H))):
                    shutil.copy(os.path.join(src, str(H), f), p)
            else:
                s24 = os.path.join(src, '24')
                for f in os.listdir(s24):
                    if f in ('knobh.iff', 'knobv.iff', 'troughh.iff', 'troughv.iff'):
                        shutil.copy(os.path.join(s24, f), p); continue
                    if f in ('up.iff', 'down.iff', 'left.iff', 'right.iff', 'size.iff'): continue
                    im = dec(os.path.join(s24, f))
                    if f == 'framev.iff': out = scale_frames(im, H, transpose=True)
                    elif f in ('bar.iff', 'frameh.iff'): out = scale_frames(im, H, keep_w=True)
                    else: out = scale_frames(im, H)
                    save(os.path.join(p, f), out, 64)
            B = gadb(H)
            for kind in ('up', 'down', 'left', 'right'):
                save(os.path.join(p, kind + '.iff'), sheet3(B, B, lambda f, k=kind: button(B, B, k, f, st)))
            save(os.path.join(p, 'size.iff'), sheet3(B, B, lambda f: size_btn(B, B, f, st)))
        print(skin, 'ok')

if __name__ == '__main__':
    build(sys.argv[1], sys.argv[2])
