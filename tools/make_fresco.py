# Fabrique les images du mur de la fresque (hall de la fresque) :
#   assets/placeholders/fresco_wall.png  (160 x 48) : mur de pierre, la fresque de la légende dans un
#       cadre doré au centre, et une bannière rouge au cerf d'or de chaque côté ;
#   assets/placeholders/museum_rope.png (128 x 16) : barrière de musée (poteaux dorés et corde rouge),
#       posée devant la fresque.
# La peinture vient de l'image du tableau 15 de la cinématique (assets/cinematic/sources/).
# Le cadre, les bannières et la barrière sont dessinés ici (provisoires, à remplacer si l'équipe le souhaite).
#
# Utilisation (depuis le dossier du projet) : python tools/make_fresco.py
from collections import Counter
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

FRESCO_SOURCE = Path("assets/cinematic/sources/15_legend_fresco.png")
# Partie de l'image qui contient la peinture (sans le mur de pierre peint autour), en pixels de l'original.
MURAL_BOX = (170, 30, 1505, 750)
WALL_OUT = Path("assets/placeholders/fresco_wall.png")
ROPE_OUT = Path("assets/placeholders/museum_rope.png")

WALL_W, WALL_H = 160, 48
MURAL_W, MURAL_H = 74, 40          # taille de la peinture dans le jeu
FRAME = 3                          # épaisseur du cadre doré

# Couleurs : pierre des murs du château (voir make_placeholders.py), or, rouge du royaume.
STONE_SHADE = (124, 87, 91)
STONE_DARK = (69, 47, 56)
STONE_MID = (149, 115, 101)
OUTLINE = (20, 27, 27)
GOLD_DARK = (150, 100, 40)
GOLD = (220, 175, 70)
GOLD_LIGHT = (250, 225, 140)
RED_DARK = (110, 20, 30)
RED = (165, 35, 45)
ROPE = (225, 75, 85)
ROPE_DARK = (70, 8, 18)


def dominant_resize(img, width, height):
    # Chaque pixel du résultat prend la couleur dominante de sa zone : couleurs franches, contours nets.
    a = np.asarray(img.convert("RGB")).astype(int)
    src_h, src_w = a.shape[:2]
    out = np.zeros((height, width, 3), np.uint8)
    for y in range(height):
        for x in range(width):
            y0, y1 = y * src_h // height, (y + 1) * src_h // height
            x0, x1 = x * src_w // width, (x + 1) * src_w // width
            my, mx = (y1 - y0) // 4, (x1 - x0) // 4
            zone = a[y0 + my:y1 - my, x0 + mx:x1 - mx].reshape(-1, 3)
            rounded = (zone // 12) * 12
            key = Counter(map(tuple, rounded)).most_common(1)[0][0]
            out[y, x] = zone[(rounded == key).all(1)].mean(0)
    return Image.fromarray(out, "RGB")


def stone_wall(d):
    # Mur de pierre (même style que la face avant des murs du château) : briques décalées.
    d.rectangle([0, 0, WALL_W - 1, WALL_H - 1], fill=STONE_SHADE)
    for row, y in enumerate(range(5, WALL_H, 6)):
        d.line([0, y, WALL_W - 1, y], fill=STONE_DARK)
        start = 0 if row % 2 == 0 else 6
        for x in range(start, WALL_W, 12):
            d.line([x, y - 5, x, y - 1], fill=STONE_DARK)
    d.line([0, 0, WALL_W - 1, 0], fill=STONE_MID)
    d.line([0, WALL_H - 1, WALL_W - 1, WALL_H - 1], fill=STONE_DARK)


def gold_frame(d, x0, y0, w, h):
    # Cadre doré : contour foncé, or, reflet clair en haut et à gauche, ombre en bas et à droite.
    d.rectangle([x0, y0, x0 + w - 1, y0 + h - 1], fill=GOLD, outline=OUTLINE)
    d.line([x0 + 1, y0 + 1, x0 + w - 2, y0 + 1], fill=GOLD_LIGHT)
    d.line([x0 + 1, y0 + 1, x0 + 1, y0 + h - 2], fill=GOLD_LIGHT)
    d.line([x0 + 1, y0 + h - 2, x0 + w - 2, y0 + h - 2], fill=GOLD_DARK)
    d.line([x0 + w - 2, y0 + 1, x0 + w - 2, y0 + h - 2], fill=GOLD_DARK)
    # Petits ornements aux quatre coins.
    for cx, cy in ((x0 + 1, y0 + 1), (x0 + w - 2, y0 + 1), (x0 + 1, y0 + h - 2), (x0 + w - 2, y0 + h - 2)):
        d.point((cx, cy), fill=GOLD_LIGHT)


STAG = [
    "x.x..x.x",
    ".x....x.",
    "..xxxx..",
    "...xx...",
    "..xxxxx.",
    ".xxxxxx.",
    ".x.x.x..",
    ".x.x.x..",
]


def banner(d, x0, y0):
    # Bannière rouge accrochée à une tringle dorée, bordure dorée, cerf d'or, bas en queue d'aronde.
    w, h = 16, 38
    d.rectangle([x0 - 2, y0, x0 + w + 1, y0 + 1], fill=GOLD, outline=OUTLINE)
    d.rectangle([x0, y0 + 2, x0 + w - 1, y0 + h - 1], fill=RED, outline=OUTLINE)
    d.rectangle([x0 + 2, y0 + 3, x0 + w - 3, y0 + h - 4], outline=GOLD)
    d.line([x0 + 1, y0 + 2, x0 + 1, y0 + h - 2], fill=RED_DARK)
    # Queue d'aronde : un triangle découpé en bas, au milieu (on y revoit la pierre du mur).
    for i in range(5):
        d.line([x0 + w // 2 - i, y0 + h - 1 - i, x0 + w // 2 + i - 1, y0 + h - 1 - i], fill=STONE_SHADE)
    d.line([x0 + w // 2 - 5, y0 + h - 6, x0 + w // 2 - 1, y0 + h - 2], fill=OUTLINE)
    d.line([x0 + w // 2, y0 + h - 2, x0 + w // 2 + 4, y0 + h - 6], fill=OUTLINE)
    # Cerf d'or au milieu.
    for row, line in enumerate(STAG):
        for col, ch in enumerate(line):
            if ch == "x":
                d.point((x0 + 4 + col, y0 + 12 + row), fill=GOLD_LIGHT if row < 2 else GOLD)


def make_wall():
    img = Image.new("RGBA", (WALL_W, WALL_H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    stone_wall(d)
    frame_w, frame_h = MURAL_W + 2 * FRAME, MURAL_H + 2 * FRAME
    fx, fy = (WALL_W - frame_w) // 2, WALL_H - frame_h - 1
    gold_frame(d, fx, fy, frame_w, frame_h)
    mural = dominant_resize(Image.open(FRESCO_SOURCE).crop(MURAL_BOX), MURAL_W, MURAL_H)
    img.paste(mural, (fx + FRAME, fy + FRAME))
    # Bannières de chaque côté, à égale distance du cadre.
    banner(d, fx - 30, 3)
    banner(d, fx + frame_w + 14, 3)
    img.save(WALL_OUT)
    print(f"Créé : {WALL_OUT} ({WALL_W} x {WALL_H})")


def make_rope():
    # Barrière de musée : 4 poteaux dorés et une corde rouge qui pend entre eux.
    w, h = 128, 16
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    posts = [2, 43, 84, 125]
    rope_y = 5
    for a, b in zip(posts, posts[1:]):
        for x in range(a + 1, b):
            t = (x - a) / (b - a)
            sag = round(4 * (1 - (2 * t - 1) ** 2))   # la corde pend au milieu
            d.point((x, rope_y + sag), fill=ROPE)
            d.point((x, rope_y + sag + 1), fill=ROPE_DARK)
    for x in posts:
        d.rectangle([x - 1, 4, x + 1, h - 3], fill=GOLD, outline=None)
        d.line([x - 1, 4, x - 1, h - 3], fill=GOLD_LIGHT)
        d.line([x + 1, 4, x + 1, h - 3], fill=GOLD_DARK)
        d.rectangle([x - 2, 1, x + 2, 3], fill=GOLD_LIGHT, outline=OUTLINE)    # boule du haut
        d.rectangle([x - 3, h - 3, x + 3, h - 1], fill=GOLD_DARK, outline=OUTLINE)  # socle
    img.save(ROPE_OUT)
    print(f"Créé : {ROPE_OUT} ({w} x {h})")


if __name__ == "__main__":
    make_wall()
    make_rope()
