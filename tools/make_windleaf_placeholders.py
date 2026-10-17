# Éléments de décor PROVISOIRES de Windleaf (village elfique dans les arbres), en attendant ceux de l'équipe.
# Utilisation (depuis le dossier du projet) : python tools/make_windleaf_placeholders.py
# Résultat dans assets/placeholders/ :
#   elf_gate.png    portail du village (80 x 64) : deux poteaux de bois, une poutre et des bannières vertes
#   treehouse.png   maison dans un arbre (64 x 96) : un gros tronc, une cabane au toit vert, une échelle
#   archery_target.png  cible de tir à l'arc (28 x 34) : une botte de paille ronde peinte, sur un trépied
#   canopy.png      auvent des spectateurs (56 x 44) : toile blanche à bord vert sur quatre poteaux
#   banner_green.png    bannière verte de Windleaf sur un mât (16 x 48)
#   archery_target_big.png  grande cible du mini-jeu de tir à l'arc (100 x 100) ; ses anneaux suivent les
#                       points de scripts/archery_game.gd (RINGS) : 10 doré, 9, 8 rouge, 6 blanc, 4 paille
#   arrow_stuck.png     flèche plantée vue de face (9 x 9) : l'empennage en croix
# Les scènes qui les utilisent : scenes/props/elf_gate.tscn (à la main), les autres par tools/make_props.py.
from pathlib import Path

from PIL import Image, ImageDraw

OUT = Path("assets/placeholders")
OUTLINE = (32, 28, 24, 255)
WOOD = (122, 84, 52, 255)
WOOD_LIGHT = (158, 114, 72, 255)
WOOD_DARK = (86, 58, 38, 255)
GREEN = (48, 112, 64, 255)
GREEN_LIGHT = (84, 150, 90, 255)
GOLD = (220, 180, 80, 255)
LEAF = (92, 150, 70, 255)
LEAF_LIGHT = (130, 182, 92, 255)
LEAF_DARK = (58, 108, 52, 255)


def post(d, x0, y0, x1, y1):
    d.rectangle((x0, y0, x1, y1), fill=WOOD, outline=OUTLINE)
    d.line((x0 + 1, y0 + 1, x0 + 1, y1 - 1), fill=WOOD_LIGHT)
    d.line((x1 - 1, y0 + 1, x1 - 1, y1 - 1), fill=WOOD_DARK)


def banner(d, x0, y0, width, height):
    # Bannière verte à pointe, avec une feuille dorée.
    x1 = x0 + width
    d.polygon([(x0, y0), (x1, y0), (x1, y0 + height), (x0 + width // 2, y0 + height + 4), (x0, y0 + height)],
              fill=GREEN, outline=OUTLINE)
    d.line((x0 + 1, y0 + 1, x0 + 1, y0 + height - 1), fill=GREEN_LIGHT)
    cx, cy = x0 + width // 2, y0 + height // 2
    d.polygon([(cx, cy - 4), (cx + 2, cy), (cx, cy + 4), (cx - 2, cy)], fill=GOLD)


def elf_gate():
    img = Image.new("RGBA", (80, 64), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    post(d, 2, 10, 13, 63)
    post(d, 66, 10, 77, 63)
    # Poutre du haut, un peu arquée, avec des feuilles.
    d.rectangle((0, 6, 79, 13), fill=WOOD, outline=OUTLINE)
    d.line((1, 7, 78, 7), fill=WOOD_LIGHT)
    for x in range(4, 78, 7):
        d.ellipse((x - 3, 1, x + 3, 8), fill=LEAF if x % 2 else LEAF_LIGHT, outline=LEAF_DARK)
    banner(d, 16, 14, 10, 22)
    banner(d, 54, 14, 10, 22)
    # Petit écusson au milieu de la poutre.
    d.ellipse((34, 2, 46, 14), fill=GREEN, outline=OUTLINE)
    d.polygon([(40, 4), (43, 8), (40, 12), (37, 8)], fill=GOLD)
    return img


def treehouse():
    img = Image.new("RGBA", (64, 96), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # Feuillage derrière la cabane.
    for cx, cy, r in ((14, 22, 14), (50, 20, 14), (32, 12, 16), (32, 30, 14)):
        d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=LEAF, outline=LEAF_DARK)
    for cx, cy, r in ((22, 10, 6), (44, 12, 5)):
        d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=LEAF_LIGHT)
    # Tronc large, avec des racines.
    d.polygon([(22, 95), (24, 50), (40, 50), (42, 95)], fill=WOOD, outline=OUTLINE)
    d.polygon([(14, 95), (24, 84), (26, 95)], fill=WOOD_DARK, outline=OUTLINE)
    d.polygon([(50, 95), (40, 84), (38, 95)], fill=WOOD_DARK, outline=OUTLINE)
    d.line((27, 52, 27, 92), fill=WOOD_LIGHT)
    d.line((36, 56, 36, 90), fill=WOOD_DARK)
    # Plateforme et cabane.
    d.rectangle((6, 52, 57, 56), fill=WOOD_DARK, outline=OUTLINE)
    d.rectangle((14, 34, 49, 52), fill=WOOD_LIGHT, outline=OUTLINE)
    d.rectangle((28, 40, 35, 52), fill=WOOD_DARK, outline=OUTLINE)  # porte
    d.rectangle((18, 39, 23, 44), fill=GOLD, outline=OUTLINE)        # fenêtre éclairée
    d.rectangle((40, 39, 45, 44), fill=GOLD, outline=OUTLINE)
    # Toit vert pointu.
    d.polygon([(10, 35), (32, 18), (53, 35)], fill=GREEN, outline=OUTLINE)
    d.line((14, 33, 32, 20), fill=GREEN_LIGHT)
    # Échelle le long du tronc.
    for y in range(58, 94, 5):
        d.line((44, y, 50, y), fill=WOOD_LIGHT)
    d.line((44, 56, 44, 95), fill=OUTLINE)
    d.line((50, 56, 50, 95), fill=OUTLINE)
    return img


def archery_target():
    img = Image.new("RGBA", (28, 34), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # Trépied.
    d.line((6, 33, 12, 20), fill=OUTLINE, width=3)
    d.line((22, 33, 16, 20), fill=OUTLINE, width=3)
    d.line((6, 33, 12, 20), fill=WOOD)
    d.line((22, 33, 16, 20), fill=WOOD)
    # Botte de paille ronde et anneaux peints.
    d.ellipse((1, 0, 26, 25), fill=(214, 184, 110, 255), outline=OUTLINE)
    for r, color in ((10, (240, 236, 224, 255)), (7, (200, 60, 50, 255)), (4, (240, 236, 224, 255)), (2, (210, 170, 60, 255))):
        d.ellipse((13.5 - r, 12.5 - r, 13.5 + r, 12.5 + r), fill=color)
    return img


def canopy():
    img = Image.new("RGBA", (56, 44), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    for x in (4, 50):
        post(d, x, 14, x + 3, 43)
    # Toile : un toit plat vu de face, avec des festons verts.
    d.polygon([(0, 16), (8, 2), (47, 2), (55, 16)], fill=(236, 230, 214, 255), outline=OUTLINE)
    d.line((9, 3, 46, 3), fill=(250, 248, 240, 255))
    for x in range(1, 55, 6):
        d.pieslice((x, 12, x + 6, 20), 0, 180, fill=GREEN, outline=OUTLINE)
    return img


def banner_green():
    img = Image.new("RGBA", (16, 48), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    post(d, 7, 0, 9, 47)
    d.ellipse((5, 0, 11, 5), fill=GOLD, outline=OUTLINE)
    banner(d, 1, 6, 14, 22)
    return img


# Anneaux de la grande cible : (part du rayon, couleur), du bord vers le centre.
# Mêmes limites que RINGS dans scripts/archery_game.gd.
TARGET_RINGS = [
    (1.0, (214, 184, 110, 255)),   # 4 points : paille
    (0.68, (240, 236, 224, 255)),  # 6 points : blanc
    (0.46, (200, 60, 50, 255)),    # 8 points : rouge
    (0.28, (232, 120, 90, 255)),   # 9 points : rouge clair
    (0.12, (230, 186, 70, 255)),   # 10 points : or
]


def archery_target_big():
    size = 100
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    c = (size - 1) / 2
    for part, color in TARGET_RINGS:
        r = part * (size / 2 - 1)
        d.ellipse((c - r, c - r, c + r, c + r), fill=color, outline=OUTLINE)
    return img


def arrow_stuck():
    img = Image.new("RGBA", (9, 9), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.line((4, 0, 4, 8), fill=(236, 232, 222, 255))
    d.line((0, 4, 8, 4), fill=(236, 232, 222, 255))
    d.line((1, 1, 7, 7), fill=(60, 120, 70, 255))
    d.line((1, 7, 7, 1), fill=(60, 120, 70, 255))
    d.rectangle((3, 3, 5, 5), fill=WOOD_DARK, outline=OUTLINE)
    return img


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    elf_gate().save(OUT / "elf_gate.png")
    treehouse().save(OUT / "treehouse.png")
    archery_target().save(OUT / "archery_target.png")
    canopy().save(OUT / "canopy.png")
    banner_green().save(OUT / "banner_green.png")
    archery_target_big().save(OUT / "archery_target_big.png")
    arrow_stuck().save(OUT / "arrow_stuck.png")
    print("Créé : elf_gate, treehouse, archery_target, canopy, banner_green, archery_target_big, arrow_stuck (assets/placeholders/)")


if __name__ == "__main__":
    main()
