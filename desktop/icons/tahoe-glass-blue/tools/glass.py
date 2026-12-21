#!/usr/bin/env python3
"""Jeu d'icônes « verre liquide » : la version claire, façon iOS 26, du jeu Tahoe.

    python3 glass.py [--tint '#rrggbb'] <jeu en couleurs> <dossier de sortie> <dossier de travail> [nom ...]

Chaque icône en couleurs devient une tuile de verre translucide portant le motif
de l'application en blanc dépoli. Le motif est retrouvé tout seul : la couleur
de la plaque est estimée sur son pourtour, et tout ce qui s'en écarte est le
motif. Une icône dont le dessin couvre toute la plaque (Finder, Safari…) est
rendue en relief d'après sa luminosité ; une icône sans plaque garde sa
silhouette, posée sur la tuile.

Avec --tint, le verre n'est plus clair mais teinté dans la masse (le mode
« teinté » d'iOS 26) : le motif blanc reste lisible sur un panneau clair comme
sur un panneau sombre.

Il faut rsvg-convert, magick et numpy. Sans nom donné, tout le jeu est refait.
"""

import base64
import os
import subprocess
import sys

import numpy as np

WORK = 1024          # taille de calcul
OUT = 512            # taille écrite
LO, HI = 0.0625, 0.9375   # la plaque dans le canevas (celle de MacTahoe)
POWER = 5.0          # exposant du « squircle »

# Icônes à traiter autrement que ce que la détection choisit : "relief" ou "motif".
FORCE = {}

# Couleur du verre teinté (r, v, b entre 0 et 1), ou None pour du verre clair.
TINT = None


def run(*cmd, data=None):
    return subprocess.run(cmd, input=data, check=True, capture_output=True).stdout


def load(src, work):
    png = os.path.join(work, "src.png")
    run("rsvg-convert", "-w", str(WORK), "-h", str(WORK), "-a", src, "-o", png)
    raw = run("magick", png, "-background", "none", "-gravity", "center", "-extent", f"{WORK}x{WORK}",
              "-depth", "8", "rgba:-")
    return np.frombuffer(raw, dtype=np.uint8).reshape(WORK, WORK, 4).astype(np.float32) / 255.0


def box(a, r, axis):
    pad = [(0, 0), (0, 0)]
    pad[axis] = (r + 1, r)
    c = np.cumsum(np.pad(a, pad, mode="edge"), axis=axis, dtype=np.float64)
    n = a.shape[axis]
    hi = np.take(c, np.arange(2 * r + 1, 2 * r + 1 + n), axis=axis)
    lo = np.take(c, np.arange(0, n), axis=axis)
    return ((hi - lo) / (2 * r + 1)).astype(np.float32)


def blur(a, r):
    """Flou quasi gaussien : trois passes de moyenne glissante."""
    r = max(1, int(round(r)))
    for _ in range(3):
        a = box(box(a, r, 0), r, 1)
    return a


def shift(a, dy):
    out = np.zeros_like(a)
    if dy > 0:
        out[dy:] = a[:-dy]
    else:
        out[:] = a
    return out


def smooth(e0, e1, x):
    t = np.clip((x - e0) / (e1 - e0), 0.0, 1.0)
    return t * t * (3 - 2 * t)


def geometry():
    """La tuile : sa forme, la distance à son bord, la direction de ce bord."""
    v, u = np.mgrid[0:WORK, 0:WORK].astype(np.float32)
    c = (LO + HI) / 2 * WORK
    half = (HI - LO) / 2 * WORK
    x = (u + 0.5 - c) / half
    y = (v + 0.5 - c) / half
    f = (np.abs(x) ** POWER + np.abs(y) ** POWER) ** (1 / POWER)
    gy, gx = np.gradient(f)
    norm = np.sqrt(gx * gx + gy * gy) + 1e-6
    dist = (f - 1.0) / norm            # en pixels, négatif à l'intérieur
    return {"x": x, "y": y, "f": f, "dist": dist, "nx": gx / norm, "ny": gy / norm,
            "mask": np.clip(0.5 - dist, 0.0, 1.0)}


def plate_fit(rgb, ring):
    """Couleur de la plaque : un dégradé linéaire ajusté sur son pourtour, sans les intrus."""
    v, u = np.nonzero(ring)
    if len(v) < 500:
        return None
    step = max(1, len(v) // 20000)
    v, u = v[::step], u[::step]
    cols = rgb[v, u]
    basis = np.stack([np.ones(len(v)), u / WORK, v / WORK], axis=1)
    w = np.ones(len(v))
    coef = None
    for _ in range(6):
        sw = np.sqrt(w)[:, None]
        coef, *_ = np.linalg.lstsq(basis * sw, cols * sw, rcond=None)
        res = np.sqrt(((basis @ coef - cols) ** 2).mean(axis=1))
        scale = max(np.median(res) * 1.5, 0.012)
        w = 1.0 / (1.0 + (res / scale) ** 2) ** 2
    vv, uu = np.mgrid[0:WORK, 0:WORK]
    full = np.stack([np.ones(WORK * WORK), uu.ravel() / WORK, vv.ravel() / WORK], axis=1)
    return (full @ coef).reshape(WORK, WORK, 3).astype(np.float32), float(np.median(res))


def luminance(rgb):
    return 0.2126 * rgb[..., 0] + 0.7152 * rgb[..., 1] + 0.0722 * rgb[..., 2]


def stretch(x, where, lo=4, hi=96):
    vals = x[where]
    if vals.size == 0:
        return np.zeros_like(x)
    a, b = np.percentile(vals, [lo, hi])
    if b - a < 1e-3:
        return np.full_like(x, 0.5)
    return np.clip((x - a) / (b - a), 0.0, 1.0)


def glyph_of(img, geo, name):
    """Le motif de l'icône : opacité du blanc, de 0 à 1. Renvoie aussi le mode choisi."""
    rgb, alpha = img[..., :3], img[..., 3]
    solid = alpha > 0.9
    inside = geo["f"] < 0.985
    rows, cols = np.nonzero(solid)
    if rows.size == 0:
        return np.zeros_like(alpha), "vide"

    span = max(rows.max() - rows.min(), cols.max() - cols.min()) / WORK
    fill = solid[geo["f"] < 0.93].mean()
    on_plate = span > 0.80 and fill > 0.93
    mode = FORCE.get(name)

    if not on_plate and mode is None:
        # Pas de plaque : la silhouette, réduite, avec un peu de son modelé.
        lum = stretch(luminance(rgb), solid)
        shape = alpha * (0.74 + 0.26 * lum)
        return resize_center(shape, 0.70 * (HI - LO) / max(span, 0.2)), "silhouette"

    edge = smooth(0.985, 0.90, geo["f"])        # le bord de la plaque n'est pas du motif
    if mode != "relief":
        ring = solid & (geo["f"] > 0.80) & (geo["f"] < 0.95)
        fit = plate_fit(rgb, ring)
        if fit is not None:
            plate, noise = fit
            diff = np.sqrt(((rgb - plate) ** 2).mean(axis=2))
            floor = max(0.075, noise * 3.0)
            g = smooth(floor, floor + 0.14, diff)
            cover = g[inside & solid].mean()
            if mode == "motif" or (cover < 0.58 and noise < 0.06):
                body = stretch(diff, g > 0.5, 10, 90)
                return g * (0.82 + 0.18 * body) * edge * alpha, "motif"

    # Dessin plein cadre : relief d'après la luminosité, les clairs en dépoli.
    lum = luminance(rgb)
    local = lum - blur(lum, WORK * 0.05)
    tone = stretch(lum, inside & solid)
    detail = np.clip(0.5 + local * 2.2, 0.0, 1.0)
    relief = 0.12 + 0.74 * (0.55 * tone + 0.45 * detail) ** 1.10
    return relief * edge * alpha, "relief"


def resize_center(a, factor):
    """Réduit une couche autour du centre (échantillonnage bilinéaire)."""
    v, u = np.mgrid[0:WORK, 0:WORK].astype(np.float32)
    c = WORK / 2
    su = (u - c) / factor + c
    sv = (v - c) / factor + c
    ok = (su >= 0) & (su <= WORK - 1) & (sv >= 0) & (sv <= WORK - 1)
    su = np.clip(su, 0, WORK - 1.001)
    sv = np.clip(sv, 0, WORK - 1.001)
    u0, v0 = su.astype(int), sv.astype(int)
    fu, fv = su - u0, sv - v0
    out = (a[v0, u0] * (1 - fu) * (1 - fv) + a[v0, u0 + 1] * fu * (1 - fv)
           + a[v0 + 1, u0] * (1 - fu) * fv + a[v0 + 1, u0 + 1] * fu * fv)
    return out * ok


class Canvas:
    def __init__(self):
        self.rgb = np.zeros((WORK, WORK, 3), dtype=np.float32)   # prémultiplié
        self.a = np.zeros((WORK, WORK), dtype=np.float32)

    def over(self, color, alpha):
        alpha = np.clip(alpha, 0.0, 1.0)
        self.rgb = self.rgb * (1 - alpha[..., None]) + np.asarray(color, dtype=np.float32) * alpha[..., None]
        self.a = self.a * (1 - alpha) + alpha

    def png(self, path):
        k = WORK // OUT
        rgb = self.rgb.reshape(OUT, k, OUT, k, 3).mean(axis=(1, 3))
        a = self.a.reshape(OUT, k, OUT, k).mean(axis=(1, 3))
        straight = np.where(a[..., None] > 1e-4, rgb / np.maximum(a[..., None], 1e-4), 0.0)
        out = np.concatenate([straight, a[..., None]], axis=2)
        raw = (np.clip(out, 0, 1) * 255 + 0.5).astype(np.uint8).tobytes()
        run("magick", "-size", f"{OUT}x{OUT}", "-depth", "8", "rgba:-", "-define", "png:compression-level=9",
            path, data=raw)


def tile(geo, glyph):
    """Assemble la tuile de verre et son motif."""
    mask, dist = geo["mask"], geo["dist"]
    white, black = (1.0, 1.0, 1.0), (0.0, 0.0, 0.0)
    inner = np.clip(-dist, 0.0, None)            # profondeur depuis le bord, en pixels
    c = Canvas()

    # Ombre portée, seulement hors de la tuile : le verre reste clair.
    shadow = shift(blur(mask, 13), 9) * 0.30 * (1 - mask)
    c.over(black, shadow)

    vertical = 0.5 + 0.5 * geo["y"]             # 0 en haut, 1 en bas
    veil = 1.0
    if TINT is not None:
        # Verre teinté : la couleur dans la masse, un peu translucide, plus
        # profonde vers le bas. Le voile blanc qui suit est alors plus léger.
        # La lumière vient d'en haut à gauche : plus claire là, plus profonde
        # à l'opposé, le long de la diagonale.
        diag = np.clip(0.5 + 0.25 * (geo["x"] + geo["y"]), 0.0, 1.0)     # 0 en haut à gauche, 1 en bas à droite
        deep = tuple(c * 0.55 for c in TINT)
        light = tuple(c + (1.0 - c) * 0.45 for c in TINT)
        c.over(TINT, 0.90 * mask)
        c.over(light, 0.55 * (1.0 - diag) ** 1.6 * mask)
        c.over(deep, 0.60 * diag ** 1.5 * mask)
        veil = 0.45

    # Corps : un voile blanc, plus dense en haut, et qui s'épaissit vers le bord.
    body = (0.235 - 0.085 * vertical) * veil
    thickness = 0.13 * np.exp(-(inner / 26.0) ** 2)
    sheen = 0.07 * np.exp(-(((geo["x"] + 0.55) ** 2 + (geo["y"] + 0.62) ** 2) / 0.30))
    c.over(white, (body + thickness + sheen) * mask)

    # Ombre intérieure en bas à droite : l'épaisseur du verre.
    lit = -(geo["nx"] + geo["ny"]) / np.sqrt(2.0)     # 1 face à la lumière (haut-gauche)
    shade = np.clip(-lit, 0.0, 1.0) * 0.10 * np.exp(-(inner / 16.0) ** 2)
    c.over(black, shade * mask)

    # Liseré : reflet vif du côté de la lumière et à l'opposé, discret ailleurs.
    band = np.exp(-(inner / 5.5) ** 2) * mask
    spec = 0.34 + 0.64 * np.abs(lit) ** 1.6
    c.over(white, band * spec)

    # Motif : ombre douce dessous, puis le blanc dépoli.
    drop = shift(blur(glyph, 7), 6) * 0.26 * mask * (1 - glyph)
    c.over(black, drop)
    c.over(white, glyph * (0.97 - 0.07 * vertical) * mask)
    return c


def wrap(png):
    data = base64.b64encode(open(png, "rb").read()).decode()
    return ('<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="64" height="64" '
            'viewBox="0 0 512 512"><image width="512" height="512" xlink:href="data:image/png;base64,' + data + '"/></svg>\n')


def main():
    global TINT
    args = sys.argv[1:]
    if len(args) >= 2 and args[0] == "--tint":
        TINT = tuple(int(args[1].lstrip("#")[i:i + 2], 16) / 255 for i in (0, 2, 4))
        args = args[2:]
    if len(args) < 3:
        sys.exit(__doc__)
    src_dir, out_dir, work = args[:3]
    only = set(args[3:])
    os.makedirs(out_dir, exist_ok=True)
    os.makedirs(work, exist_ok=True)
    geo = geometry()
    modes = {}
    for entry in sorted(os.listdir(src_dir)):
        if not entry.endswith(".svg"):
            continue
        name = entry[:-4]
        if only and name not in only:
            continue
        img = load(os.path.join(src_dir, entry), work)
        glyph, mode = glyph_of(img, geo, name)
        png = os.path.join(work, name + ".png")
        tile(geo, np.clip(glyph, 0.0, 1.0)).png(png)
        with open(os.path.join(out_dir, entry), "w") as f:
            f.write(wrap(png))
        modes.setdefault(mode, []).append(name)
    for mode, names in sorted(modes.items()):
        print(f"{mode} ({len(names)}): {' '.join(names)}")


if __name__ == "__main__":
    main()
