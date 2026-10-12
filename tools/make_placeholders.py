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


def main():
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
