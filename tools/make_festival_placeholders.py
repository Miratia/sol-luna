# Éléments de décor PROVISOIRES pour les quêtes des villageois (préparatifs de la fête, chapitre 1),
# en attendant de vrais assets. Utilisation (depuis le dossier du projet) :
#   python tools/make_festival_placeholders.py
# Résultat dans assets/placeholders/ :
#   festival_arch.png   arche de la fête en bois (80 x 64), dans la cour
#   garlands.png        guirlandes de lys accrochées sur l'arche (80 x 40), posées par-dessus
#   bread_basket.png    panier de pain (20 x 14)
#   bread_pile.png      pains posés sur la table de la fête (30 x 12)
#   ladder.png          échelle appuyée contre le mur (16 x 40)
#   ribbon.png          bobines de ruban (18 x 12)
#   fabric_rolls.png    rouleaux de tissu (28 x 24)
#   training_dummy.png  mannequin d'entraînement en paille (20 x 34)
#   wooden_sword.png    épée en bois (6 x 18)
#   tracks.png          traces de pas dans la poussière (24 x 16)
# Les objets qui apparaissent ou disparaissent selon un drapeau : scenes/props/quest_object.tscn
# (ligne ;object= d'un plan de carte, voir tools/build_map.py).
from pathlib import Path

from PIL import Image, ImageDraw

OUT = Path("assets/placeholders")
OUTLINE = (32, 28, 24, 255)
WOOD = (150, 104, 62, 255)
WOOD_LIGHT = (188, 140, 88, 255)
WOOD_DARK = (102, 70, 42, 255)
BREAD = (214, 160, 84, 255)
BREAD_LIGHT = (240, 196, 120, 255)
STRAW = (214, 184, 110, 255)
STRAW_DARK = (170, 140, 76, 255)
WHITE = (244, 240, 230, 255)
LEAF = (88, 146, 70, 255)
PINK = (232, 150, 170, 255)
RED = (190, 60, 60, 255)
BLUE = (80, 110, 170, 255)


def canvas(w, h):
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    return img, ImageDraw.Draw(img)


def post(d, x0, y0, x1, y1):
    d.rectangle((x0, y0, x1, y1), fill=WOOD, outline=OUTLINE)
    d.line((x0 + 1, y0 + 1, x0 + 1, y1 - 1), fill=WOOD_LIGHT)


def festival_arch():
    img, d = canvas(80, 64)
    post(d, 4, 12, 11, 63)
    post(d, 68, 12, 75, 63)
    # Arc en bois, en trois morceaux.
    d.polygon([(2, 14), (14, 4), (66, 4), (78, 14), (72, 16), (62, 9), (18, 9), (8, 16)], fill=WOOD, outline=OUTLINE)
    d.line((15, 6, 65, 6), fill=WOOD_LIGHT)
    return img


def garlands():
    img, d = canvas(80, 40)
    # Guirlandes de feuillage qui pendent de l'arche, avec des lys blancs.
    for x0, x1 in ((6, 40), (40, 74)):
        for i in range(x0, x1 + 1):
            t = (i - x0) / (x1 - x0)
            y = 8 + int(10 * (1 - (2 * t - 1) ** 2))
            d.ellipse((i - 2, y - 2, i + 2, y + 2), fill=LEAF)
    d.line((8, 6, 8, 34), fill=LEAF, width=3)
    d.line((71, 6, 71, 34), fill=LEAF, width=3)
    for x, y in ((14, 13), (24, 17), (33, 13), (47, 13), (57, 17), (66, 13), (8, 20), (71, 26), (8, 30), (71, 16)):
        d.polygon([(x, y - 3), (x + 2, y), (x, y + 2), (x - 2, y)], fill=WHITE, outline=(170, 160, 140, 255))
    for x, y in ((19, 15), (52, 15), (40, 9)):
        d.ellipse((x - 2, y - 2, x + 2, y + 2), fill=PINK)
    return img


def bread_basket():
    img, d = canvas(20, 14)
    d.ellipse((2, 2, 8, 7), fill=BREAD, outline=OUTLINE)
    d.ellipse((7, 1, 14, 7), fill=BREAD_LIGHT, outline=OUTLINE)
    d.ellipse((12, 3, 18, 8), fill=BREAD, outline=OUTLINE)
    d.polygon([(1, 6), (19, 6), (16, 13), (4, 13)], fill=STRAW, outline=OUTLINE)
    d.line((3, 9, 17, 9), fill=STRAW_DARK)
    return img


def bread_pile():
    img, d = canvas(30, 12)
    for x0, color in ((1, BREAD), (8, BREAD_LIGHT), (15, BREAD), (21, BREAD_LIGHT)):
        d.ellipse((x0, 3, x0 + 8, 10), fill=color, outline=OUTLINE)
        d.line((x0 + 3, 5, x0 + 5, 5), fill=BREAD_LIGHT)
    d.ellipse((11, 0, 19, 6), fill=BREAD, outline=OUTLINE)
    return img


def ladder():
    img, d = canvas(16, 40)
    d.line((3, 0, 3, 39), fill=OUTLINE, width=3)
    d.line((12, 0, 12, 39), fill=OUTLINE, width=3)
    d.line((3, 0, 3, 39), fill=WOOD)
    d.line((12, 0, 12, 39), fill=WOOD)
    for y in range(3, 39, 6):
        d.line((4, y, 11, y), fill=WOOD_LIGHT)
        d.line((4, y + 1, 11, y + 1), fill=WOOD_DARK)
    return img


def ribbon():
    img, d = canvas(18, 12)
    for x0, color in ((1, RED), (7, PINK), (12, BLUE)):
        d.rectangle((x0, 2, x0 + 5, 11), fill=color, outline=OUTLINE)
        d.line((x0, 2, x0 + 5, 2), fill=WOOD_LIGHT)
        d.line((x0, 11, x0 + 5, 11), fill=WOOD_LIGHT)
    return img


def fabric_rolls():
    img, d = canvas(28, 24)
    for (x0, y0), color in (((1, 12), BLUE), ((9, 12), RED), ((17, 12), WHITE), ((5, 2), PINK), ((13, 2), LEAF)):
        d.rectangle((x0, y0, x0 + 9, y0 + 10), fill=color, outline=OUTLINE)
        d.ellipse((x0 + 2, y0 + 3, x0 + 7, y0 + 8), outline=OUTLINE)
    return img


def training_dummy():
    img, d = canvas(20, 34)
    d.line((10, 14, 10, 33), fill=WOOD_DARK, width=3)
    d.line((2, 33, 18, 33), fill=WOOD_DARK, width=2)
    d.ellipse((4, 12, 16, 26), fill=STRAW, outline=OUTLINE)     # corps
    d.line((0, 16, 20, 16), fill=STRAW_DARK, width=3)           # bras
    d.ellipse((6, 2, 14, 11), fill=STRAW, outline=OUTLINE)      # tête
    d.line((7, 19, 13, 19), fill=RED)                           # cible peinte
    d.ellipse((8, 17, 12, 21), outline=RED)
    return img


def wooden_sword():
    img, d = canvas(6, 18)
    d.rectangle((2, 0, 3, 11), fill=WOOD_LIGHT, outline=OUTLINE)
    d.rectangle((0, 11, 5, 12), fill=WOOD_DARK)
    d.rectangle((2, 13, 3, 17), fill=WOOD_DARK)
    return img


def tracks():
    img, d = canvas(24, 16)
    for i, (x, y) in enumerate(((2, 12), (7, 9), (11, 6), (16, 4), (20, 1))):
        d.ellipse((x, y, x + 3, y + 3), fill=(120, 96, 70, 160))
    return img


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for name, maker in (("festival_arch", festival_arch), ("garlands", garlands), ("bread_basket", bread_basket),
                        ("bread_pile", bread_pile), ("ladder", ladder), ("ribbon", ribbon),
                        ("fabric_rolls", fabric_rolls), ("training_dummy", training_dummy),
                        ("wooden_sword", wooden_sword), ("tracks", tracks)):
        maker().save(OUT / f"{name}.png")
    print("Créé : festival_arch, garlands, bread_basket, bread_pile, ladder, ribbon, fabric_rolls, "
          "training_dummy, wooden_sword, tracks (assets/placeholders/)")


if __name__ == "__main__":
    main()
