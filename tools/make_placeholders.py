# Crée les tuiles provisoires du château (16 x 16 px chacune), en attendant de vraies tuiles.
# Utilisation (depuis le dossier du projet) : python tools/make_placeholders.py
# Résultat : assets/placeholders/castle_placeholders.png, une rangée de tuiles :
#   0 = mur, 1 = escalier, 2 = tapis rouge, 3 = fresque,
#   4 = escalier avec rampe à gauche, 5 = escalier avec rampe à droite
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


def main():
    make_castle_walls()
    painters = [wall, stairs, carpet, fresco, stairs_left_rail, stairs_right_rail]
    img = Image.new("RGBA", (TILE * len(painters), TILE), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    for i, paint in enumerate(painters):
        paint(d, i * TILE)
    OUT.parent.mkdir(parents=True, exist_ok=True)
    img.save(OUT)
    print(f"Créé : {OUT}")


if __name__ == "__main__":
    main()
