# Crée les tuiles provisoires du château (16 x 16 px chacune), en attendant de vraies tuiles.
# Utilisation (depuis le dossier du projet) : python tools/make_placeholders.py
# Résultat : assets/placeholders/castle_placeholders.png, une rangée de tuiles :
#   0 = mur, 1 = escalier, 2 = tapis rouge, 3 = fresque,
#   4 = escalier avec rampe à gauche, 5 = escalier avec rampe à droite,
#   6 = barrière invisible, 7 = haut de muraille (créneaux), 8 = muraille, 9 = bas de muraille
# Ne pas changer l'ordre : castle_tileset.tres et build_map.py utilisent ces positions.
from pathlib import Path

from PIL import Image, ImageDraw

TILE = 16
OUT = Path("assets/placeholders/castle_placeholders.png")


def wall(d, x0):
    # Pierre grise avec des joints de briques plus foncés.
    d.rectangle([x0, 0, x0 + 15, 15], fill=(112, 112, 124))
    for y in (0, 5, 10, 15):
        d.line([x0, y, x0 + 15, y], fill=(72, 72, 84))
    for y0, xs in ((0, (7,)), (5, (3, 11)), (10, (7,))):
        for x in xs:
            d.line([x0 + x, y0, x0 + x, y0 + 5], fill=(72, 72, 84))


def stairs(d, x0):
    # Marches : bandes claires et foncées.
    for i, y in enumerate(range(0, 16, 4)):
        d.rectangle([x0, y, x0 + 15, y + 3], fill=(190, 178, 150) if i % 2 == 0 else (150, 138, 112))


def carpet(d, x0):
    # Tapis rouge uni avec quelques points plus foncés (pas de bordure : les tuiles se raccordent).
    d.rectangle([x0, 0, x0 + 15, 15], fill=(150, 30, 40))
    d.point([(x0 + 3, 3), (x0 + 11, 7), (x0 + 5, 12)], fill=(120, 22, 32))


def fresco(d, x0):
    # Fresque : bleu avec un petit motif doré.
    d.rectangle([x0, 0, x0 + 15, 15], fill=(50, 80, 150))
    d.point([(x0 + 4, 4), (x0 + 11, 4), (x0 + 8, 8), (x0 + 4, 12), (x0 + 11, 12)], fill=(220, 190, 80))


def rail(d, x0, side):
    # Rampe en bois sur un côté de l'escalier (3 px de large), qui empêche d'entrer par le côté.
    xr = x0 if side == "left" else x0 + 13
    d.rectangle([xr, 0, xr + 2, 15], fill=(110, 70, 40))
    d.line([xr + 1, 0, xr + 1, 15], fill=(150, 100, 60))


def stairs_left_rail(d, x0):
    stairs(d, x0)
    rail(d, x0, "left")


def stairs_right_rail(d, x0):
    stairs(d, x0)
    rail(d, x0, "right")


# ---------- Murs du château, dans les couleurs des murs de pierre de Ninja Adventure ----------
# 16 versions, une par combinaison de voisins : la version n° (haut*1 + droite*2 + bas*4 + gauche*8),
# où chaque direction vaut 1 si la case voisine est aussi un mur.
# Image : 4 x 4 tuiles, la version n est en colonne n % 4, ligne n // 4.
WALLS_OUT = Path("assets/placeholders/castle_walls.png")
STONE_LIGHT = (173, 141, 109)
STONE_MID = (149, 115, 101)
STONE_SHADE = (124, 87, 91)
STONE_DARK = (69, 47, 56)
FRONT_HEIGHT = 6  # hauteur de la "face avant" du mur, visible quand le sol est en dessous


def castle_wall(d, x0, y0, mask):
    up, right, down, left = (mask & 1, mask & 2, mask & 4, mask & 8)
    # Dessus du mur : pierre claire avec des joints de briques décalés.
    d.rectangle([x0, y0, x0 + 15, y0 + 15], fill=STONE_LIGHT)
    for row, y in enumerate(range(y0 + 3, y0 + 16, 4)):
        d.line([x0, y, x0 + 15, y], fill=STONE_MID)
        for x in ((x0 + 3, x0 + 11) if row % 2 == 0 else (x0 + 7, x0 + 15)):
            d.line([x, y - 3, x, y - 1], fill=STONE_MID)
    # Face avant (le mur "monte" vers le haut de l'écran) quand il n'y a pas de mur en dessous.
    if not down:
        top = y0 + 16 - FRONT_HEIGHT
        d.rectangle([x0, top, x0 + 15, y0 + 15], fill=STONE_SHADE)
        d.line([x0, top + 3, x0 + 15, top + 3], fill=STONE_DARK)
        for x in (x0 + 4, x0 + 12):
            d.line([x, top, x, top + 2], fill=STONE_DARK)
        for x in (x0 + 0, x0 + 8):
            d.line([x, top + 4, x, y0 + 15], fill=STONE_DARK)
        d.line([x0, top - 1, x0 + 15, top - 1], fill=STONE_MID)
        d.line([x0, y0 + 15, x0 + 15, y0 + 15], fill=STONE_DARK)
    # Contour foncé là où le mur s'arrête.
    if not up:
        d.line([x0, y0, x0 + 15, y0], fill=STONE_DARK)
    if not left:
        d.line([x0, y0, x0, y0 + 15], fill=STONE_DARK)
    if not right:
        d.line([x0 + 15, y0, x0 + 15, y0 + 15], fill=STONE_DARK)


def make_castle_walls():
    img = Image.new("RGBA", (TILE * 4, TILE * 4), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    for mask in range(16):
        castle_wall(d, (mask % 4) * TILE, (mask // 4) * TILE, mask)
    img.save(WALLS_OUT)
    print(f"Créé : {WALLS_OUT}")


# ---------- Tapis rouge à motifs ----------
# Comme les murs : 16 versions, une par combinaison de voisins (haut*1 + droite*2 + bas*4 + gauche*8),
# où chaque direction vaut 1 si la case voisine est aussi du tapis. Bordure dorée sur les bords libres,
# petit losange doré au centre de chaque case. Image : 4 x 4 tuiles (version n en colonne n % 4, ligne n // 4).
CARPET_OUT = Path("assets/placeholders/carpet.png")
CARPET_RED = (150, 30, 40)
CARPET_DARK = (105, 18, 28)
CARPET_GOLD = (215, 170, 70)


def carpet_tile(d, x0, y0, mask):
    up, right, down, left = (mask & 1, mask & 2, mask & 4, mask & 8)
    d.rectangle([x0, y0, x0 + 15, y0 + 15], fill=CARPET_RED)
    # Losange doré au centre, avec un point foncé au milieu.
    for dx, dy in ((7, 5), (6, 6), (8, 6), (5, 7), (9, 7), (6, 8), (8, 8), (7, 9)):
        d.point((x0 + dx, y0 + dy + 1), fill=CARPET_GOLD)
    d.point((x0 + 7, y0 + 8), fill=CARPET_DARK)
    # Bords libres : un liseré foncé au bord, puis un filet doré deux pixels plus loin.
    if not up:
        d.line([x0, y0, x0 + 15, y0], fill=CARPET_DARK)
        d.line([x0, y0 + 2, x0 + 15, y0 + 2], fill=CARPET_GOLD)
    if not down:
        d.line([x0, y0 + 15, x0 + 15, y0 + 15], fill=CARPET_DARK)
        d.line([x0, y0 + 13, x0 + 15, y0 + 13], fill=CARPET_GOLD)
    if not left:
        d.line([x0, y0, x0, y0 + 15], fill=CARPET_DARK)
        d.line([x0 + 2, y0 + (2 if not up else 0), x0 + 2, y0 + (13 if not down else 15)], fill=CARPET_GOLD)
    if not right:
        d.line([x0 + 15, y0, x0 + 15, y0 + 15], fill=CARPET_DARK)
        d.line([x0 + 13, y0 + (2 if not up else 0), x0 + 13, y0 + (13 if not down else 15)], fill=CARPET_GOLD)


def make_carpet():
    img = Image.new("RGBA", (TILE * 4, TILE * 4), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    for mask in range(16):
        carpet_tile(d, (mask % 4) * TILE, (mask // 4) * TILE, mask)
    img.save(CARPET_OUT)
    print(f"Créé : {CARPET_OUT}")


# ---------- Trône provisoire (24 x 32), à remplacer par un vrai sprite ----------
THRONE_OUT = Path("assets/placeholders/throne.png")
THRONE = [
    "..........####..........",
    ".........#yyyy#.........",
    "........#yYYYYy#........",
    "....###.#yYrrYy#.###....",
    "...#yyy##yYrrYy##yyy#...",
    "...#yYy#yYrrrrYy#yYy#...",
    "...#yYy#yYrRRrYy#yYy#...",
    "...#yYy#yYrRRrYy#yYy#...",
    "...#yYy#yYrRRrYy#yYy#...",
    "...#yYy#yYrRRrYy#yYy#...",
    "...#yYy#yYrRRrYy#yYy#...",
    "...#yYy#yYrRRrYy#yYy#...",
    "...#yYy#yYrRRrYy#yYy#...",
    "...#yYy#yYrrrrYy#yYy#...",
    "...#yYy#yYYYYYYy#yYy#...",
    "..##yYy##########yYy##..",
    ".#yyyyyyyyyyyyyyyyyyyy#.",
    ".#yYYYYYYYYYYYYYYYYYYy#.",
    ".#yYrrrrrrrrrrrrrrrrYy#.",
    ".#yYrRRRRRRRRRRRRRRrYy#.",
    ".#yYrRRRRRRRRRRRRRRrYy#.",
    ".#yYrrrrrrrrrrrrrrrrYy#.",
    ".#yYYYYYYYYYYYYYYYYYYy#.",
    ".#yyyyyyyyyyyyyyyyyyyy#.",
    ".#dddddddddddddddddddd#.",
    ".#dYd..............dYd#.",
    ".#dYd..............dYd#.",
    ".#ddd..............ddd#.",
    ".####..............####.",
    "........................",
    "........................",
    "........................",
]
THRONE_COLORS = {
    ".": (0, 0, 0, 0), "#": (40, 26, 20, 255), "y": (196, 140, 40, 255), "Y": (240, 196, 80, 255),
    "d": (150, 100, 30, 255), "r": (140, 24, 36, 255), "R": (190, 40, 52, 255),
}


def make_throne():
    img = Image.new("RGBA", (24, 32), (0, 0, 0, 0))
    for y, row in enumerate(THRONE):
        for x, ch in enumerate(row):
            img.putpixel((x, y), THRONE_COLORS[ch])
    # On coupe les lignes vides du bas : la base du trône doit toucher le bas de l'image.
    img = img.crop(img.getbbox())
    img.save(THRONE_OUT)
    print(f"Créé : {THRONE_OUT} ({img.width} x {img.height})")


# ---------- Grande porte double (64 x 48, 4 cases de large), posée contre un mur ----------
BIG_DOOR_OUT = Path("assets/placeholders/big_door.png")
WOOD_DARK = (74, 44, 30)
WOOD = (120, 74, 44)
WOOD_LIGHT = (150, 98, 58)
GOLD = (240, 196, 80)
GOLD_DARK = (196, 140, 40)


def make_big_door():
    w, h = 64, 48
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # Encadrement de pierre avec un arc en haut (couleurs des murs du château).
    d.rounded_rectangle([0, 0, w - 1, h + 14], radius=18, fill=STONE_MID, outline=STONE_DARK)
    d.rounded_rectangle([3, 3, w - 4, h + 14], radius=15, fill=STONE_LIGHT)
    # Les deux battants en bois, sous l'arc.
    d.rounded_rectangle([6, 6, w - 7, h + 14], radius=13, fill=WOOD, outline=WOOD_DARK)
    # (le bas dépasse de l'image : seuls les coins du haut sont arrondis, comme une vraie porte)
    for x in range(10, w - 7, 4):
        d.line([x, 8, x, h - 2], fill=WOOD_DARK)
    for x in range(8, w - 7, 4):
        d.line([x, 10, x, h - 3], fill=WOOD_LIGHT)
    d.line([w // 2 - 1, 6, w // 2 - 1, h - 1], fill=WOOD_DARK)
    d.line([w // 2, 6, w // 2, h - 1], fill=WOOD_DARK)
    # Ferrures dorées et poignées.
    for y in (18, 34):
        d.line([7, y, w - 8, y], fill=GOLD_DARK)
        d.line([7, y - 1, w - 8, y - 1], fill=GOLD)
    for x in (w // 2 - 4, w // 2 + 3):
        d.rectangle([x, 24, x + 1, 29], fill=GOLD)
        d.point((x, 30), fill=GOLD_DARK)
    img.save(BIG_DOOR_OUT)
    print(f"Créé : {BIG_DOOR_OUT}")


# ---------- Fontaine (64 x 52) : bassin de pierre, eau, colonne et jet d'eau ----------
FOUNTAIN_OUT = Path("assets/placeholders/fountain.png")
FOUNTAIN_STONE = (186, 176, 150)
FOUNTAIN_STONE_LIGHT = (214, 206, 182)
FOUNTAIN_STONE_DARK = (120, 110, 96)
FOUNTAIN_OUTLINE = (60, 54, 48)
WATER = (78, 148, 214)
WATER_LIGHT = (146, 204, 240)
WATER_DARK = (52, 108, 176)


def make_fountain():
    w, h = 64, 52
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # Bassin : un anneau de pierre ovale (avec une face avant plus sombre), rempli d'eau.
    d.ellipse([1, 22, w - 2, h - 2], fill=FOUNTAIN_STONE_DARK, outline=FOUNTAIN_OUTLINE)   # face avant
    d.ellipse([1, 18, w - 2, h - 7], fill=FOUNTAIN_STONE, outline=FOUNTAIN_OUTLINE)       # rebord
    d.ellipse([3, 19, w - 4, h - 10], fill=FOUNTAIN_STONE_LIGHT)
    d.ellipse([7, 22, w - 8, h - 12], fill=WATER, outline=FOUNTAIN_STONE_DARK)            # eau
    d.ellipse([12, 25, w - 13, h - 15], fill=WATER_DARK)
    for x, y in ((14, 30), (40, 28), (26, 34), (46, 33)):                                  # reflets
        d.line([x, y, x + 3, y], fill=WATER_LIGHT)
    # Colonne centrale et petite vasque en haut.
    cx = w // 2
    d.rectangle([cx - 4, 10, cx + 3, 30], fill=FOUNTAIN_STONE, outline=FOUNTAIN_OUTLINE)
    d.line([cx - 3, 11, cx - 3, 29], fill=FOUNTAIN_STONE_LIGHT)
    d.ellipse([cx - 10, 6, cx + 9, 14], fill=FOUNTAIN_STONE, outline=FOUNTAIN_OUTLINE)
    d.ellipse([cx - 7, 7, cx + 6, 11], fill=WATER)
    # Jet d'eau et gouttes qui retombent.
    d.line([cx - 1, 0, cx - 1, 7], fill=WATER_LIGHT)
    d.line([cx, 1, cx, 7], fill=(255, 255, 255))
    for x, y in ((cx - 7, 4), (cx + 6, 4), (cx - 11, 13), (cx + 10, 13), (cx - 12, 18), (cx + 11, 18)):
        d.point((x, y), fill=WATER_LIGHT)
    img.save(FOUNTAIN_OUT)
    print(f"Créé : {FOUNTAIN_OUT}")


# ---------- Muraille du royaume, dans les couleurs du portail en pierre de Fan-tasy ----------
RAMPART = (179, 176, 148)
RAMPART_LIGHT = (209, 209, 187)
RAMPART_MID = (154, 152, 125)
RAMPART_DARK = (109, 105, 84)
RAMPART_DARKEST = (90, 86, 65)


def invisible(d, x0):
    pass  # tuile vide : seule sa collision compte (barrière invisible)


def rampart_bricks(d, x0, y_start=0):
    d.rectangle([x0, y_start, x0 + 15, 15], fill=RAMPART)
    for row, y in enumerate(range(y_start + 4, 16, 5)):
        d.line([x0, y, x0 + 15, y], fill=RAMPART_DARK)
        d.line([x0, y - 4, x0 + 15, y - 4], fill=RAMPART_LIGHT) if y - 4 >= y_start else None
        for x in ((x0 + 5, x0 + 13) if row % 2 == 0 else (x0 + 1, x0 + 9)):
            d.line([x, y - 4, x, y - 1], fill=RAMPART_MID)


def rampart_top(d, x0):
    # Créneaux : un merlon (bloc plein) et un creux par tuile, puis le mur en dessous.
    d.rectangle([x0, 0, x0 + 9, 6], fill=RAMPART, outline=RAMPART_DARKEST)
    d.line([x0 + 1, 1, x0 + 8, 1], fill=RAMPART_LIGHT)
    d.rectangle([x0 + 10, 3, x0 + 15, 6], fill=RAMPART_MID)
    d.line([x0 + 10, 3, x0 + 15, 3], fill=RAMPART_DARKEST)
    rampart_bricks(d, x0, 7)
    d.line([x0, 7, x0 + 15, 7], fill=RAMPART_DARKEST)


def rampart_face(d, x0):
    rampart_bricks(d, x0)


def rampart_base(d, x0):
    rampart_bricks(d, x0)
    d.rectangle([x0, 13, x0 + 15, 15], fill=RAMPART_DARK)
    d.line([x0, 15, x0 + 15, 15], fill=RAMPART_DARKEST)


# ---------- Calques provisoires de la cinématique (pour tester la parallaxe) ----------
# Ciel en bandes de couleur, montagnes et château en silhouette, bande de brume.
INTRO_DIR = Path("assets/placeholders/intro")


def make_intro_layers():
    INTRO_DIR.mkdir(parents=True, exist_ok=True)
    # Ciel : 320 x 180, bandes horizontales (du bleu nuit au orangé).
    sky = Image.new("RGBA", (320, 180))
    d = ImageDraw.Draw(sky)
    bands = [(28, 30, 64), (40, 42, 86), (58, 52, 104), (92, 64, 112), (138, 82, 108), (186, 112, 96), (224, 156, 96)]
    for i, color in enumerate(bands):
        d.rectangle([0, i * 26, 319, i * 26 + 25], fill=color + (255,))
    for x, y in ((40, 20), (90, 34), (150, 12), (210, 40), (270, 18), (300, 52), (120, 60)):
        d.point((x, y), fill=(255, 240, 200, 255))                    # étoiles
    sky.save(INTRO_DIR / "sky.png")
    # Montagnes lointaines : 480 x 180, silhouette violette en bas (le haut est transparent).
    mountains = Image.new("RGBA", (480, 180), (0, 0, 0, 0))
    d = ImageDraw.Draw(mountains)
    peaks = [(0, 130), (40, 100), (80, 118), (130, 84), (180, 112), (230, 92), (290, 120), (340, 88), (400, 110), (450, 96), (480, 116)]
    d.polygon(peaks + [(480, 180), (0, 180)], fill=(72, 52, 96, 255))
    mountains.save(INTRO_DIR / "mountains.png")
    # Château : 400 x 180, silhouette sombre posée sur une colline.
    castle = Image.new("RGBA", (400, 180), (0, 0, 0, 0))
    d = ImageDraw.Draw(castle)
    dark = (30, 22, 40, 255)
    d.ellipse([-60, 140, 460, 260], fill=dark)                           # colline
    d.rectangle([150, 92, 250, 150], fill=dark)                           # corps du château
    for x in (140, 186, 236):
        d.rectangle([x, 70, x + 22, 150], fill=dark)                      # tours
        for c in range(x, x + 22, 6):
            d.rectangle([c, 64, c + 3, 70], fill=dark)                    # créneaux
    d.polygon([(186, 70), (197, 46), (208, 70)], fill=dark)               # toit pointu
    for x, y in ((160, 110), (200, 104), (226, 118), (190, 86)):
        d.rectangle([x, y, x + 2, y + 4], fill=(240, 196, 80, 255))      # fenêtres éclairées
    castle.save(INTRO_DIR / "castle.png")
    # Brume : 480 x 40, bandes blanches semi-transparentes.
    fog = Image.new("RGBA", (480, 40), (0, 0, 0, 0))
    d = ImageDraw.Draw(fog)
    for i, alpha in enumerate((30, 50, 70, 50, 30)):
        d.rectangle([0, 8 + i * 6, 479, 13 + i * 6], fill=(230, 220, 240, alpha))
    fog.save(INTRO_DIR / "fog.png")
    print(f"Créé : {INTRO_DIR}/ (sky, mountains, castle, fog)")


def main():
    make_intro_layers()
    make_castle_walls()
    make_carpet()
    make_throne()
    make_big_door()
    make_fountain()
    painters = [wall, stairs, carpet, fresco, stairs_left_rail, stairs_right_rail,
                invisible, rampart_top, rampart_face, rampart_base]
    img = Image.new("RGBA", (TILE * len(painters), TILE), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    for i, paint in enumerate(painters):
        paint(d, i * TILE)
    OUT.parent.mkdir(parents=True, exist_ok=True)
    img.save(OUT)
    print(f"Créé : {OUT}")


if __name__ == "__main__":
    main()
