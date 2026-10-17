# Dessine les petits éléments d'interface du jeu, dans les couleurs de la boîte de dialogue
# de Ninja Adventure, et copie les images de ce pack utilisées par le jeu.
# Utilisation (depuis le dossier du projet) : python tools/make_ui.py
# Résultat dans assets/ui/dialog/ :
#   speech_bubble.png       bulle au-dessus d'un PNJ (12 x 12, à étirer en "9-slice", marges de 4 px)
#   speech_bubble_tail.png  pointe de la bulle (9 x 5), posée sous la bulle
#   next_arrow.png          petite flèche "appuyez pour continuer" (7 x 5)
#   dialog_box.png          boîte de dialogue avec onglet du nom (copie de Ninja Adventure, CC0)
#   talk_indicator.png      bulles "..." animées, 4 images de 20 x 16 (copie de Ninja Adventure, CC0)
# et dans assets/ui/ :
#   quest_icon.png          parchemin du bouton des objectifs (copie de Ninja Adventure, CC0)
#   particles/*.png         particules : pétale, braise, poussière, pluie, feuille, gouttelette
#   shadow.png              ombre sous les pieds des personnages (18 x 6, noir transparent)
#   dialog/portrait_frame.png  cadre du portrait dans la boîte de dialogue (42 x 42)
#   journal_paper.png       papier du panneau des quêtes (16 x 16, à étirer en "9-slice", marges de 5 px)
#   event_emblem.png        emblème des bandeaux d'événement (23 x 23) : étoile dorée à 4 branches, pierre rouge au centre
#   kingdom_map.png         carte du royaume de Deervalor (224 x 140), sans les noms (le jeu les écrit)
#   kingdom_map_wall.png    le petit tableau de cette carte accroché au mur du hall (28 x 16, avec une marge pour le contour)
#   royal_leap_icon.png     icône du Royal Leap (16 x 16) : boussole dorée, à côté du parchemin des quêtes
#   crown.png               couronne de Lily (21 x 15), avec un trou pour la perle
#   crown_pearl.png         perle de la couronne (5 x 5, gris clair : le jeu la colore en vert ou violet)
#   particles/sparkle.png   étincelle en croix (5 x 5) autour de la perle
#   map_marker.png          repère "vous êtes ici" sur la carte (7 x 9)
#   quest_shields.png       icônes des quêtes, 4 images de 7 x 9 : principale (rouge), secondaire (vert), terminée (gris), toutes (losange doré)
import shutil
from pathlib import Path

from PIL import Image

OUT = Path("assets/ui/dialog")
NINJA_UI = Path("assets/ninja_adventure/Ninja Adventure - Asset Pack/Ui/Dialog")
NINJA_ITEMS = Path("assets/ninja_adventure/Ninja Adventure - Asset Pack/Items")

# Couleurs relevées dans la boîte de dialogue de Ninja Adventure.
OUTLINE = (20, 27, 27, 255)
BROWN = (150, 83, 64, 255)
ORANGE = (255, 173, 93, 255)
SHADE = (211, 134, 95, 255)
CREAM = (242, 234, 241, 255)
CLEAR = (0, 0, 0, 0)


def draw(rows, palette):
    # Dessine une image à partir de lignes de caractères (un caractère = un pixel).
    img = Image.new("RGBA", (len(rows[0]), len(rows)), CLEAR)
    for y, row in enumerate(rows):
        for x, ch in enumerate(row):
            img.putpixel((x, y), palette[ch])
    return img


PALETTE = {".": CLEAR, "#": OUTLINE, "c": CREAM, "s": SHADE, "o": ORANGE, "b": BROWN}

# Bulle : contour foncé, coins arrondis, fond crème, ombre orangée en bas pour le relief.
BUBBLE = [
    "..########..",
    ".#cccccccc#.",
    "#cccccccccc#",
    "#cccccccccc#",
    "#cccccccccc#",
    "#cccccccccc#",
    "#cccccccccc#",
    "#cccccccccc#",
    "#cccccccccc#",
    "#ssssssssss#",
    ".#ssssssss#.",
    "..########..",
]

# Pointe de la bulle : elle se pose sur le bas de la bulle (la 1re ligne recouvre le contour).
TAIL = [
    "#sssssss#",
    ".#ccccc#.",
    "..#ccc#..",
    "...#c#...",
    "....#....",
]

# Flèche "suivant" : petit triangle orange avec ombre brune.
ARROW = [
    "#######",
    "#ooooo#",
    ".#oob#.",
    "..#b#..",
    "...#...",
]


# Petites images des particules de la cinématique (quelques pixels chacune), en blanc ou en
# couleur : Godot peut ensuite les teinter.
PARTICLES_OUT = Path("assets/ui/particles")
PARTICLES = {
    # pétale de lys : blanc avec une pointe rosée
    "petal": (["..ww.", ".wwwp", "wwwp.", ".wp.."], {"w": (255, 255, 255, 255), "p": (255, 210, 225, 255)}),
    # braise : un cœur clair entouré d'orange
    "ember": ([".o.", "oYo", ".o."], {"o": (255, 140, 40, 255), "Y": (255, 230, 120, 255)}),
    # poussière dorée : un seul pixel brillant
    "dust": (["Y"], {"Y": (255, 236, 160, 255)}),
    # goutte de pluie : un trait vertical
    "rain": (["b", "b", "B", "B"], {"b": (170, 200, 240, 160), "B": (200, 225, 255, 220)}),
    # feuille (cartes) : petite feuille verte en biais
    "leaf": (["..gg", ".gGg", "gGg.", "g..."], {"g": (96, 160, 64, 255), "G": (150, 205, 90, 255)}),
    # gouttelette (fontaine) : un point clair sur un point bleu
    "droplet": (["B", "b"], {"B": (225, 242, 255, 255), "b": (120, 180, 240, 220)}),
}


def make_particles():
    PARTICLES_OUT.mkdir(parents=True, exist_ok=True)
    for name, (rows, colors) in PARTICLES.items():
        img = Image.new("RGBA", (len(rows[0]), len(rows)), (0, 0, 0, 0))
        for y, row in enumerate(rows):
            for x, ch in enumerate(row):
                if ch != ".":
                    img.putpixel((x, y), colors[ch])
        img.save(PARTICLES_OUT / f"{name}.png")
        print(f"Créé : {PARTICLES_OUT / name}.png")


# Ombre au sol : une ellipse noire transparente, plus foncée au centre ("o") qu'au bord ("e").
SHADOW = [
    "...eeeeeeeeeeee...",
    ".eeeooooooooooeee.",
    "eeooooooooooooooee",
    "eeooooooooooooooee",
    ".eeeooooooooooeee.",
    "...eeeeeeeeeeee...",
]
SHADOW_PALETTE = {".": CLEAR, "e": (0, 0, 0, 60), "o": (0, 0, 0, 110)}


def portrait_frame(size=42):
    # Cadre du portrait, dans le style de la boîte de dialogue : contour foncé, bordure orange
    # avec une ombre brune en bas, fond crème. Coins arrondis d'un pixel.
    img = Image.new("RGBA", (size, size), CLEAR)
    last = size - 1
    for y in range(size):
        for x in range(size):
            edge = min(x, y, last - x, last - y)
            corner = (x in (0, last)) and (y in (0, last))
            if corner:
                continue
            if edge == 0:
                color = OUTLINE
            elif edge <= 2:
                color = BROWN if y >= last - 2 else ORANGE
            else:
                color = CREAM
            img.putpixel((x, y), color)
    return img


# Papier du panneau des quêtes : parchemin beige, bordure brune, coins arrondis d'un pixel.
PAPER = (232, 214, 172, 255)
PAPER_SHADE = (214, 192, 146, 255)
PAPER_EDGE = (120, 82, 52, 255)


def journal_paper(size=16):
    img = Image.new("RGBA", (size, size), CLEAR)
    last = size - 1
    for y in range(size):
        for x in range(size):
            if x in (0, last) and y in (0, last):
                continue
            edge = min(x, y, last - x, last - y)
            if edge == 0:
                color = OUTLINE
            elif edge == 1:
                color = PAPER_EDGE
            elif edge == 2:
                color = PAPER_SHADE
            else:
                color = PAPER
            img.putpixel((x, y), color)
    return img


# Écussons des quêtes (7 x 9) : contour foncé, couleur de la catégorie, reflet clair à gauche.
SHIELD = [
    "#######",
    "#hcccc#",
    "#hcccc#",
    "#hcccc#",
    "#hcccc#",
    ".#hcc#.",
    ".#ccc#.",
    "..#c#..",
    "...#...",
]
SHIELD_COLORS = [((190, 45, 45, 255), (235, 110, 100, 255)),   # principale : rouge
                 ((80, 140, 60, 255), (150, 200, 110, 255)),   # secondaire : vert
                 ((150, 145, 140, 255), (205, 200, 195, 255))]  # terminée : gris
# 4e image : losange doré, l'icône de l'onglet "toutes les quêtes".
ALL_ICON = [
    "...#...",
    "..#h#..",
    ".#hcc#.",
    "#hcccc#",
    ".#ccc#.",
    "..#c#..",
    "...#...",
    ".......",
    ".......",
]


def quest_shields():
    img = Image.new("RGBA", (7 * (len(SHIELD_COLORS) + 1), 9), CLEAR)
    for i, (color, light) in enumerate(SHIELD_COLORS):
        shield = draw(SHIELD, {".": CLEAR, "#": OUTLINE, "c": color, "h": light})
        img.paste(shield, (i * 7, 0))
    diamond = draw(ALL_ICON, {".": CLEAR, "#": OUTLINE, "c": (220, 175, 70, 255), "h": (250, 225, 140, 255)})
    img.paste(diamond, (len(SHIELD_COLORS) * 7, 1))
    return img


# Emblème des bandeaux d'événement (quête commencée ou terminée, objet trouvé) : une étoile dorée
# à 4 branches, avec une petite pierre rouge au centre.
GOLD = (220, 175, 70, 255)
GOLD_LIGHT = (250, 225, 140, 255)
GOLD_DARK = (150, 100, 40, 255)


def event_emblem(size=23):
    img = Image.new("RGBA", (size, size), CLEAR)
    c = size // 2

    def inside(x, y):
        # Un losange plein au centre, et 4 pointes qui s'affinent vers l'extérieur.
        dx, dy = abs(x - c), abs(y - c)
        if dx > c - 1 or dy > c - 1:
            return False
        return dx + dy <= 6 or dy <= (c - 1 - dx) / 2 or dx <= (c - 1 - dy) / 2

    for y in range(size):
        for x in range(size):
            if not inside(x, y):
                continue
            edge = not all(inside(x + ox, y + oy) for ox, oy in ((1, 0), (-1, 0), (0, 1), (0, -1)))
            if edge:
                color = OUTLINE
            elif x - c + y - c < 0:
                color = GOLD_LIGHT       # reflet en haut à gauche
            elif x - c + y - c > 2:
                color = GOLD_DARK        # ombre en bas à droite
            else:
                color = GOLD
            img.putpixel((x, y), color)
    # Une petite pierre au centre : un losange foncé avec un point clair.
    for ox, oy in ((0, -2), (-1, -1), (1, -1), (-2, 0), (2, 0), (-1, 1), (1, 1), (0, 2)):
        img.putpixel((c + ox, c + oy), OUTLINE)
    for ox, oy in ((0, -1), (-1, 0), (1, 0), (0, 1)):
        img.putpixel((c + ox, c + oy), (120, 30, 40, 255))
    img.putpixel((c, c), (240, 120, 110, 255))
    return img


# ---------- Carte du royaume (tableau du hall de la fresque) ----------
# Plan de masse de Deervalor vu de dessus, sur un parchemin. Du nord au sud : salle du trône,
# hall de la fresque (avec l'aile à l'ouest : cuisines et archives), cour, village (fontaine,
# forge), muraille et portail. Les noms ne sont PAS dessinés : le jeu les écrit par-dessus
# (dialogues/kingdom_map.json, avec la position de chaque nom sur cette image).
INK = (92, 64, 44, 255)
INK_LIGHT = (160, 126, 92, 255)
STONE = (186, 176, 160, 255)
STONE_LIGHT = (214, 206, 190, 255)
STONE_DARK = (120, 108, 96, 255)
ROOF = (168, 74, 58, 255)
ROOF_LIGHT = (204, 112, 88, 255)
SLATE = (96, 104, 132, 255)
SLATE_LIGHT = (132, 142, 170, 255)
GRASS = (188, 196, 128, 255)
GRASS_DARK = (150, 166, 96, 255)
TREE = (102, 132, 74, 255)
TREE_LIGHT = (140, 168, 96, 255)
ROAD = (214, 190, 140, 255)
WATER = (104, 158, 190, 255)
WATER_LIGHT = (168, 206, 224, 255)
FIRE = (236, 132, 52, 255)


def kingdom_map(width=224, height=140):
    from PIL import ImageDraw
    import random

    img = Image.new("RGBA", (width, height), PAPER)
    d = ImageDraw.Draw(img)
    rng = random.Random(7)  # toujours le même tirage : l'image ne change pas d'une fois à l'autre

    # Grain du papier : quelques taches plus foncées, et des bords un peu brunis.
    for _ in range(420):
        x, y = rng.randrange(width), rng.randrange(height)
        img.putpixel((x, y), PAPER_SHADE)
    for y in range(height):
        for x in range(width):
            edge = min(x, y, width - 1 - x, height - 1 - y)
            if edge < 6 and rng.random() < (6 - edge) / 9:
                img.putpixel((x, y), PAPER_SHADE)

    def building(x0, y0, x1, y1, fill, light, outline=INK):
        # Un bâtiment vu de dessus : contour encre, une ligne claire en haut (la lumière vient du nord-ouest).
        d.rectangle((x0, y0, x1, y1), fill=fill, outline=outline)
        d.line((x0 + 1, y0 + 1, x1 - 1, y0 + 1), fill=light)
        d.line((x0 + 1, y0 + 1, x0 + 1, y1 - 1), fill=light)

    def tree(x, y):
        d.rectangle((x - 1, y - 1, x + 1, y + 1), fill=TREE)
        img.putpixel((x - 1, y - 1), TREE_LIGHT)
        img.putpixel((x, y + 2), INK_LIGHT)

    def house(x, y, w=9, h=6):
        building(x, y, x + w, y + h, ROOF, ROOF_LIGHT)
        d.line((x + 1, y + h // 2, x + w - 1, y + h // 2), fill=INK_LIGHT)  # faîte du toit

    # Arbres hors de la muraille.
    for _ in range(70):
        x, y = rng.randrange(8, width - 8), rng.randrange(8, height - 8)
        if 18 <= x <= 206 and 4 <= y <= 132:
            continue
        if x > 204 and y > 104:   # la place de la rose des vents
            continue
        tree(x, y)

    # Muraille du royaume (avec des tours aux coins), et l'herbe à l'intérieur.
    WX0, WY0, WX1, WY1 = 22, 8, 202, 128
    d.rectangle((WX0, WY0, WX1, WY1), fill=GRASS)
    for _ in range(160):
        x, y = rng.randrange(WX0 + 3, WX1 - 2), rng.randrange(WY0 + 3, WY1 - 2)
        img.putpixel((x, y), GRASS_DARK)
    d.rectangle((WX0, WY0, WX1, WY1), outline=INK)
    d.rectangle((WX0 + 1, WY0 + 1, WX1 - 1, WY1 - 1), outline=STONE_DARK)
    d.rectangle((WX0 + 2, WY0 + 2, WX1 - 2, WY1 - 2), outline=INK)
    for tx, ty in ((WX0, WY0), (WX1, WY0), (WX0, WY1), (WX1, WY1)):
        building(tx - 3, ty - 3, tx + 3, ty + 3, STONE, STONE_LIGHT)

    # Chemin principal : du portail (en bas) jusqu'au château, en passant par la cour.
    d.rectangle((108, 56, 116, WY1 + 8), fill=ROAD)
    d.line((107, 84, 107, WY1 + 8), fill=INK_LIGHT)
    d.line((117, 84, 117, WY1 + 8), fill=INK_LIGHT)
    # Rue du village (est-ouest) et petite place autour de la fontaine.
    d.rectangle((30, 98, 194, 104), fill=ROAD)
    d.line((30, 97, 107, 97), fill=INK_LIGHT)
    d.line((117, 97, 194, 97), fill=INK_LIGHT)
    d.line((30, 105, 107, 105), fill=INK_LIGHT)
    d.line((117, 105, 194, 105), fill=INK_LIGHT)
    d.ellipse((100, 92, 124, 110), fill=ROAD)

    # Portail : une ouverture dans la muraille, entre deux tours.
    d.rectangle((107, WY1 - 2, 117, WY1), fill=ROAD)
    building(102, WY1 - 4, 106, WY1 + 3, STONE, STONE_LIGHT)
    building(118, WY1 - 4, 122, WY1 + 3, STONE, STONE_LIGHT)

    # Cour du château : pelouse entourée d'un muret, allée au milieu, arbres aux coins.
    d.rectangle((84, 58, 140, 84), fill=GRASS_DARK, outline=INK)
    d.rectangle((85, 59, 139, 83), outline=STONE)
    d.rectangle((108, 59, 116, 84), fill=ROAD)
    d.rectangle((98, 66, 126, 76), fill=ROAD)
    for tx, ty in ((89, 63), (135, 63), (89, 79), (135, 79)):
        tree(tx, ty)

    # Château : salle du trône au nord, hall de la fresque, aile ouest (cuisines | archives).
    building(26, 30, 82, 50, STONE, STONE_LIGHT)
    d.line((54, 31, 54, 49), fill=INK)            # mur entre les cuisines et les archives
    d.rectangle((28, 46, 81, 49), fill=STONE_DARK)  # couloir de l'aile
    for sx in (60, 66, 72, 78):                   # étagères des archives
        d.line((sx, 34, sx, 42), fill=INK_LIGHT)
    d.rectangle((30, 34, 34, 37), fill=INK_LIGHT)   # four des cuisines
    img.putpixel((32, 35), FIRE)
    building(82, 24, 142, 56, STONE, STONE_LIGHT)
    d.rectangle((102, 26, 122, 28), fill=GOLD, outline=GOLD_DARK)  # la fresque
    d.rectangle((110, 30, 114, 55), fill=ROOF)                   # tapis rouge
    building(94, 12, 130, 24, SLATE, SLATE_LIGHT)
    d.rectangle((110, 15, 114, 18), fill=GOLD, outline=GOLD_DARK)  # le trône
    for tx, ty in ((82, 24), (142, 24), (82, 56), (142, 56), (26, 30)):
        building(tx - 3, ty - 3, tx + 3, ty + 3, SLATE, SLATE_LIGHT)
    d.rectangle((110, 56, 114, 58), fill=ROAD)   # porte du hall vers la cour

    # Village : maisons de part et d'autre de la rue, fontaine au centre, forge au sud-est.
    for hx, hy in ((34, 88), (50, 86), (70, 88), (150, 86), (168, 88), (184, 86),
                   (36, 110), (56, 112), (78, 110), (130, 112)):
        house(hx, hy)
    d.ellipse((105, 94, 119, 107), fill=STONE, outline=INK)
    d.ellipse((108, 97, 116, 104), fill=WATER)
    img.putpixel((110, 99), WATER_LIGHT)
    img.putpixel((112, 100), WATER_LIGHT)
    building(156, 108, 188, 122, STONE_DARK, STONE)            # forge
    d.rectangle((160, 111, 165, 115), fill=INK)                 # foyer
    d.rectangle((161, 112, 164, 114), fill=FIRE)
    d.rectangle((178, 110, 181, 113), fill=INK)                 # cheminée
    for tx, ty in ((96, 116), (142, 118), (26, 100), (196, 112), (70, 122), (150, 102)):
        tree(tx, ty)

    # Rose des vents dans le coin en bas à droite : un N au-dessus d'une croix.
    cx, cy = 213, 122
    d.line((cx, cy - 5, cx, cy + 5), fill=INK)
    d.line((cx - 5, cy, cx + 5, cy), fill=INK)
    d.line((cx - 1, cy - 1, cx + 1, cy + 1), fill=INK)
    d.line((cx - 1, cy + 1, cx + 1, cy - 1), fill=INK)
    for px, py in ((cx - 1, cy - 12), (cx - 1, cy - 11), (cx - 1, cy - 10), (cx - 1, cy - 9),
                   (cx, cy - 11), (cx + 1, cy - 10),
                   (cx + 2, cy - 12), (cx + 2, cy - 11), (cx + 2, cy - 10), (cx + 2, cy - 9)):
        img.putpixel((px, py), INK)

    # Cadre : contour foncé, filet brun, puis un fin filet doré à l'intérieur.
    d.rectangle((0, 0, width - 1, height - 1), outline=OUTLINE)
    d.rectangle((1, 1, width - 2, height - 2), outline=PAPER_EDGE)
    d.rectangle((2, 2, width - 3, height - 3), outline=PAPER_EDGE)
    d.rectangle((4, 4, width - 5, height - 5), outline=GOLD_DARK)
    return img


# Le petit tableau accroché au mur du hall (26 x 14, plus une marge transparente d'un pixel) : cadre de bois doré, parchemin, la carte en tout petit.
def wall_map():
    from PIL import ImageDraw
    img = Image.new("RGBA", (26, 14), CLEAR)
    d = ImageDraw.Draw(img)
    d.rectangle((0, 0, 25, 13), fill=PAPER_EDGE, outline=OUTLINE)
    d.line((1, 1, 24, 1), fill=GOLD_LIGHT)
    d.line((1, 12, 24, 12), fill=GOLD_DARK)
    d.rectangle((2, 2, 23, 11), fill=PAPER)
    d.rectangle((4, 3, 21, 10), fill=GRASS, outline=INK_LIGHT)   # la muraille
    d.rectangle((11, 3, 14, 4), fill=SLATE)                        # salle du trône
    d.rectangle((9, 5, 16, 6), fill=STONE)                         # hall
    d.rectangle((5, 5, 8, 6), fill=STONE)                          # aile
    d.line((12, 7, 12, 10), fill=ROAD)                             # chemin
    d.line((5, 8, 20, 8), fill=ROAD)                               # rue du village
    for x, y in ((6, 9), (9, 9), (16, 9), (19, 9), (7, 7), (18, 7)):
        img.putpixel((x, y), ROOF)                                 # maisons
    img.putpixel((12, 8), WATER)                                   # fontaine
    # Une marge transparente d'un pixel tout autour : la place du contour doré (outline.gdshader).
    framed = Image.new("RGBA", (28, 16), CLEAR)
    framed.paste(img, (1, 1))
    return framed


# Repère "vous êtes ici" (7 x 9) : une goutte dorée pointée vers le bas, avec un point foncé.
MARKER = [
    "..###..",
    ".#hcc#.",
    "#hc#cc#",
    "#c###c#",
    "#cc#cs#",
    ".#ccs#.",
    ".#cs#..",
    "..#s#..",
    "...#...",
]


def map_marker():
    return draw(MARKER, {".": CLEAR, "#": OUTLINE, "c": GOLD, "h": GOLD_LIGHT, "s": GOLD_DARK})


# ---------- Couronne de Lily (présentée pendant un dialogue) ----------
# La couronne (21 x 15) : 5 pointes dorées sur un bandeau, deux pierres rouges ; au centre du bandeau,
# un trou pour la perle, dessinée à part (5 x 5, gris clair) : le jeu la colore en vert ou en violet.
CROWN_W, CROWN_H = 21, 15
CROWN_TIPS = [(3, 2), (6, 5), (10, 1), (14, 5), (17, 2)]
CROWN_BAND = (1, 8, 19, 13)  # x0, y0, x1, y1


def crown_icon():
    img = Image.new("RGBA", (CROWN_W, CROWN_H), CLEAR)
    bx0, by0, bx1, by1 = CROWN_BAND

    def inside(x, y):
        if bx0 <= x <= bx1 and by0 <= y <= by1:
            return True
        # Pointes : un triangle qui s'élargit de la pointe jusqu'au bandeau.
        return any(ty <= y < by0 and abs(x - tx) <= 1 + (y - ty) * 0.4 for tx, ty in CROWN_TIPS)

    for y in range(CROWN_H):
        for x in range(CROWN_W):
            if not inside(x, y):
                continue
            edge = not all(inside(x + ox, y + oy) for ox, oy in ((1, 0), (-1, 0), (0, 1), (0, -1)))
            if edge:
                color = OUTLINE
            elif y == by1 - 1:
                color = GOLD_DARK            # bas du bandeau dans l'ombre
            elif y == by0 + 1 or any(x < tx for tx, ty in CROWN_TIPS if ty <= y < by0 and abs(x - tx) <= 1 + (y - ty) * 0.4):
                color = GOLD_LIGHT           # reflet : haut du bandeau, côté gauche des pointes
            else:
                color = GOLD
            img.putpixel((x, y), color)
    # Petites boules claires au bout des pointes (sous le contour).
    for tx, ty in CROWN_TIPS:
        img.putpixel((tx, ty + 1), GOLD_LIGHT)
    # Deux pierres rouges sur le bandeau.
    for gx in (5, 15):
        img.putpixel((gx, 10), (170, 40, 50, 255))
        img.putpixel((gx, 11), (120, 25, 40, 255))
    # Le trou de la perle (sombre), au centre du bandeau.
    for x in range(8, 13):
        for y in range(8, 13):
            if (x - 10) ** 2 + (y - 10) ** 2 <= 5:
                img.putpixel((x, y), OUTLINE)
    return img


PEARL = [
    ".###.",
    "#hcc#",
    "#ccc#",
    "#ccs#",
    ".###.",
]


def crown_pearl():
    return draw(PEARL, {".": CLEAR, "#": (40, 40, 48, 255), "h": (255, 255, 255, 255),
                        "c": (225, 225, 232, 255), "s": (170, 170, 185, 255)})


# Petite étincelle en croix (5 x 5), pour les particules autour de la perle.
SPARKLE = [
    "..w..",
    "..w..",
    "wwWww",
    "..w..",
    "..w..",
]


def sparkle():
    return draw(SPARKLE, {".": CLEAR, "w": (255, 255, 255, 170), "W": (255, 255, 255, 255)})


# Icône du Royal Leap (16 x 16) : une boussole dorée, aiguille rouge vers le nord, à côté du parchemin.
COMPASS = [
    "................",
    ".....######.....",
    "...##hhhhhh##...",
    "..#hhcccccccd#..",
    ".#hccccrcccccd#.",
    ".#hcccrrrccccd#.",
    "#hccccrrrcccccd#",
    "#hcccccrccccccd#",
    "#hcccccOcccccdd#",
    "#hccccccwcccccd#",
    "#hcccccwwwccccd#",
    ".#cccccwwwcccd#.",
    ".#dccccswccdd#..",
    "..#ddcccccdd#...",
    "...##dddddd##...",
    ".....######.....",
]


def royal_leap_icon():
    return draw(COMPASS, {".": CLEAR, "#": OUTLINE, "h": GOLD_LIGHT, "c": GOLD, "d": GOLD_DARK,
                          "r": (200, 50, 50, 255), "w": (236, 232, 222, 255), "s": (170, 166, 160, 255),
                          "O": OUTLINE})


def main():
    make_particles()
    kingdom_map().save(OUT.parent / "kingdom_map.png")
    wall_map().save(OUT.parent / "kingdom_map_wall.png")
    map_marker().save(OUT.parent / "map_marker.png")
    royal_leap_icon().save(OUT.parent / "royal_leap_icon.png")
    print("Créé : assets/ui/royal_leap_icon.png")
    crown_icon().save(OUT.parent / "crown.png")
    crown_pearl().save(OUT.parent / "crown_pearl.png")
    sparkle().save(PARTICLES_OUT / "sparkle.png")
    print("Créé : assets/ui/crown.png, assets/ui/crown_pearl.png, assets/ui/particles/sparkle.png")
    print("Créé : assets/ui/kingdom_map.png, assets/ui/kingdom_map_wall.png, assets/ui/map_marker.png")
    event_emblem().save(OUT.parent / "event_emblem.png")
    print("Créé : assets/ui/event_emblem.png")
    journal_paper().save(OUT.parent / "journal_paper.png")
    quest_shields().save(OUT.parent / "quest_shields.png")
    print("Créé : assets/ui/journal_paper.png, assets/ui/quest_shields.png")
    OUT.mkdir(parents=True, exist_ok=True)
    portrait_frame().save(OUT / "portrait_frame.png")
    draw(SHADOW, SHADOW_PALETTE).save(OUT.parent / "shadow.png")
    print("Créé : assets/ui/shadow.png")
    OUT.mkdir(parents=True, exist_ok=True)
    draw(BUBBLE, PALETTE).save(OUT / "speech_bubble.png")
    draw(TAIL, PALETTE).save(OUT / "speech_bubble_tail.png")
    draw(ARROW, PALETTE).save(OUT / "next_arrow.png")
    shutil.copyfile(NINJA_UI / "DialogBox.png", OUT / "dialog_box.png")
    shutil.copyfile(NINJA_UI / "DialogInfo.png", OUT / "talk_indicator.png")
    shutil.copyfile(NINJA_ITEMS / "Scroll/ScrollEmpty.png", OUT.parent / "quest_icon.png")
    print("Créé : assets/ui/quest_icon.png")
    for f in sorted(OUT.glob("*.png")):
        print(f"Créé : {f}")


if __name__ == "__main__":
    main()
