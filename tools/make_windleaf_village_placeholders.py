# Éléments PROVISOIRES du village de Windleaf (village entouré d'une palissade, ruisseau, marché),
# en attendant de vrais assets. Utilisation (depuis le dossier du projet) :
#   python tools/make_windleaf_village_placeholders.py
# Résultat dans assets/placeholders/ :
#   palisade.png        palissade en pieux de bois : 16 morceaux de 16 x 16 px (4 x 4), un par combinaison
#                       de voisins (haut = 1, droite = 2, bas = 4, gauche = 8 ; morceau n° = colonne + 4 x ligne)
#   water_bank.png      berge du ruisseau (terre et écume) : 16 morceaux de 8 x 8 px, même rangement
#   wooden_bridge.png   pont de bois au-dessus du ruisseau (64 x 56)
#   market_stall_blue.png / market_stall_red.png   étal du marché avec un auvent rayé (48 x 48)
from pathlib import Path

from PIL import Image, ImageDraw

OUT = Path("assets/placeholders")
OUTLINE = (40, 26, 16, 255)
WOOD = (134, 90, 52, 255)
WOOD_LIGHT = (176, 124, 72, 255)
WOOD_DARK = (92, 60, 34, 255)
DIRT = (120, 88, 56, 255)
DIRT_DARK = (86, 62, 40, 255)
FOAM = (214, 236, 244, 255)
WHITE = (240, 236, 226, 255)
BLUE = (72, 112, 176, 255)
RED = (182, 58, 56, 255)
CLOTH_DARK = (60, 52, 50, 255)


def stake(d, x0, top, bottom, width=4):
    # Un pieu vu de face : corps en bois, pointe en haut, reflet à gauche.
    d.rectangle((x0, top + 2, x0 + width - 1, bottom), fill=WOOD, outline=OUTLINE)
    d.polygon([(x0, top + 2), (x0 + width - 1, top + 2), (x0 + (width - 1) / 2, top - 1)], fill=WOOD, outline=OUTLINE)
    d.line((x0 + 1, top + 3, x0 + 1, bottom - 1), fill=WOOD_LIGHT)


def palisade():
    img = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    for mask in range(16):
        ox, oy = (mask % 4) * 16, (mask // 4) * 16
        up, right, down, left = mask & 1, mask & 2, mask & 4, mask & 8
        horizontal = left or right or not (up or down)
        if horizontal:
            # Pieux côte à côte, une traverse au milieu.
            xs = [6] + ([0, 3] if left else []) + ([9, 12] if right else [])
            for x in sorted(set(xs)):
                stake(d, ox + x, oy + 1, oy + 15)
            d.line((ox + (0 if left else 5), oy + 10, ox + (15 if right else 10), oy + 10), fill=WOOD_DARK, width=2)
        if up or down:
            # Une rangée de pieux qui part vers le haut ou le bas : vus de dessus, des sommets ronds.
            y0 = 0 if up else 6
            y1 = 15 if down else 10
            d.rectangle((ox + 5, oy + y0, ox + 10, oy + y1), fill=WOOD_DARK)
            for y in range(y0, y1 + 1, 5):
                d.ellipse((ox + 5, oy + y, ox + 10, oy + min(y + 5, 15)), fill=WOOD_LIGHT, outline=OUTLINE)
    return img


def water_bank():
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    for mask in range(16):
        ox, oy = (mask % 4) * 8, (mask // 4) * 8
        up, right, down, left = mask & 1, mask & 2, mask & 4, mask & 8
        # Terre de la berge sur tout le morceau, avec une ligne d'écume côté eau (posée plus tard dessous).
        d.rectangle((ox, oy, ox + 7, oy + 7), fill=DIRT)
        d.point((ox + 2, oy + 5), fill=DIRT_DARK)
        d.point((ox + 5, oy + 2), fill=DIRT_DARK)
        # Bords libres (pas de berge à côté) : on arrondit un peu les coins.
        for free_a, free_b, (cx, cy) in ((not up, not left, (0, 0)), (not up, not right, (7, 0)),
                                         (not down, not left, (0, 7)), (not down, not right, (7, 7))):
            if free_a and free_b:
                d.point((ox + cx, oy + cy), fill=(0, 0, 0, 0))
    return img


def bridge():
    w, h = 64, 56
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # Planches en travers (on traverse de haut en bas), garde-fous à gauche et à droite.
    d.rectangle((6, 4, w - 7, h - 3), fill=WOOD, outline=OUTLINE)
    for y in range(8, h - 4, 6):
        d.line((7, y, w - 8, y), fill=WOOD_DARK)
        d.line((7, y + 1, w - 8, y + 1), fill=WOOD_LIGHT)
    for x in (2, w - 7):
        d.rectangle((x, 0, x + 4, h - 1), fill=WOOD_DARK, outline=OUTLINE)
        for y in (0, h // 2 - 2, h - 6):
            d.rectangle((x - 1, y, x + 5, y + 5), fill=WOOD, outline=OUTLINE)
    return img


def market_stall(color):
    w, h = 48, 48
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # Poteaux, comptoir avec des fruits et des légumes, auvent rayé.
    for x in (4, w - 7):
        d.rectangle((x, 12, x + 2, h - 1), fill=WOOD_DARK, outline=OUTLINE)
    d.rectangle((2, 30, w - 3, h - 2), fill=WOOD, outline=OUTLINE)
    d.line((3, 31, w - 4, 31), fill=WOOD_LIGHT)
    for i, (x, c) in enumerate(((8, (210, 70, 60, 255)), (15, (240, 170, 60, 255)), (22, (120, 170, 70, 255)),
                                (29, (210, 70, 60, 255)), (36, (150, 90, 160, 255)))):
        d.ellipse((x, 25, x + 6, 31), fill=c, outline=OUTLINE)
    d.polygon([(0, 14), (w - 1, 14), (w - 5, 2), (4, 2)], fill=WHITE, outline=OUTLINE)
    for x in range(4, w - 4, 8):
        d.polygon([(x, 2), (x + 4, 2), (x + 3, 14), (x - 1, 14)], fill=color)
    for x in range(0, w, 6):
        d.pieslice((x - 1, 11, x + 6, 18), 0, 180, fill=color if (x // 6) % 2 else WHITE, outline=OUTLINE)
    d.line((0, 14, w - 1, 14), fill=OUTLINE)
    return img


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    palisade().save(OUT / "palisade.png")
    water_bank().save(OUT / "water_bank.png")
    bridge().save(OUT / "wooden_bridge.png")
    market_stall(BLUE).save(OUT / "market_stall_blue.png")
    market_stall(RED).save(OUT / "market_stall_red.png")
    print("Créé : palisade, water_bank, wooden_bridge, market_stall_blue, market_stall_red (assets/placeholders/)")


if __name__ == "__main__":
    main()
