# Carte du monde PROVISOIRE pour le menu « The Royal Leap » (voyage rapide), en attendant une vraie image.
# Utilisation (depuis le dossier du projet) : python tools/make_royal_leap_map.py
# Résultat : assets/placeholders/royal_leap_lock.png (7 x 8), petit cadenas des régions verrouillées, et
# assets/placeholders/royal_leap_map.png (240 x 144), un parchemin avec une grande île
# et une forme de couleur par région. Les noms ne sont PAS dessinés : le jeu les écrit par-dessus
# (dialogues/royal_leap.json, qui donne aussi le rectangle de chaque région sur cette image).
# ATTENTION : la place des régions est une proposition (d'après l'image de référence de l'équipe),
# pas une géographie décidée. Si on la change ici, changer aussi les rectangles dans royal_leap.json.
import random
from pathlib import Path

from PIL import Image, ImageDraw

OUT = Path("assets/placeholders/royal_leap_map.png")
W, H = 240, 144

PAPER = (232, 214, 172)
PAPER_SHADE = (214, 192, 146)
INK = (92, 64, 44)
CLIFF = (120, 104, 92)
LAND = (176, 186, 120)
WATER = (104, 158, 190)
ROAD = (214, 190, 140)

# Région -> (rectangle x0, y0, x1, y1 sur l'image, couleur). Mêmes rectangles que dans royal_leap.json.
# Les régions hors de la démo (LOCKED) sont dessinées ternes et grisées.
REGIONS = {
    "deervalor": ((22, 14, 98, 58), (214, 178, 96)),
    "whispering_forest": ((104, 10, 150, 52), (70, 112, 70)),
    "ashenfall": ((158, 10, 222, 58), (150, 96, 88)),
    "windleaf": ((60, 62, 140, 100), (120, 168, 84)),
    "sunfall": ((158, 68, 222, 112), (226, 170, 70)),
    "flouderland": ((96, 104, 154, 134), (96, 150, 196)),
    "abyss": ((16, 98, 82, 134), (88, 74, 112)),
}


LOCKED = {"whispering_forest", "ashenfall", "sunfall", "flouderland", "abyss"}


def faded(color):
    # Couleur grisée (mélangée avec un gris pierre) pour une région verrouillée.
    grey = sum(color) / 3
    return tuple(int(c * 0.35 + grey * 0.35 + 150 * 0.3) for c in color)


def blob(d, rng, rect, color):
    # Une tache aux bords irréguliers : plusieurs ellipses qui se chevauchent dans le rectangle.
    x0, y0, x1, y1 = rect
    for _ in range(9):
        cx, cy = rng.uniform(x0 + 8, x1 - 8), rng.uniform(y0 + 6, y1 - 6)
        rx, ry = rng.uniform(8, (x1 - x0) / 2.2), rng.uniform(6, (y1 - y0) / 2.2)
        d.ellipse((cx - rx, cy - ry, cx + rx, cy + ry), fill=color)


LOCK = [
    "..###..",
    ".#...#.",
    ".#...#.",
    "#######",
    "#ccccc#",
    "#cc#cc#",
    "#ccccc#",
    "#######",
]


def make_lock():
    img = Image.new("RGBA", (len(LOCK[0]), len(LOCK)), (0, 0, 0, 0))
    for y, row in enumerate(LOCK):
        for x, ch in enumerate(row):
            if ch == "#":
                img.putpixel((x, y), (40, 36, 44, 255))
            elif ch == "c":
                img.putpixel((x, y), (200, 196, 190, 255))
    img.save(OUT.parent / "royal_leap_lock.png")
    print(f"Créé : {OUT.parent / 'royal_leap_lock.png'}")


def main():
    make_lock()
    rng = random.Random(11)  # toujours le même tirage
    img = Image.new("RGB", (W, H), PAPER)
    d = ImageDraw.Draw(img)
    for _ in range(500):
        img.putpixel((rng.randrange(W), rng.randrange(H)), PAPER_SHADE)

    # L'île : une grande terre entourée de falaises.
    d.rounded_rectangle((8, 6, W - 9, H - 7), radius=18, fill=CLIFF)
    d.rounded_rectangle((11, 8, W - 12, H - 11), radius=16, fill=LAND)

    # Les régions sont peintes sur un calque à part, puis découpées à la forme de la terre,
    # avec un fin contour sombre pour bien les distinguer.
    regions = Image.new("RGB", (W, H), LAND)
    rd = ImageDraw.Draw(regions)
    owner = Image.new("L", (W, H), 0)   # numéro de la région de chaque pixel (0 = aucune)
    od = ImageDraw.Draw(owner)
    for number, (region_id, (rect, color)) in enumerate(REGIONS.items(), start=1):
        state = rng.getstate()
        blob(rd, rng, rect, faded(color) if region_id in LOCKED else color)
        rng.setstate(state)
        blob(od, rng, rect, number)
    land = Image.new("L", (W, H), 0)
    ImageDraw.Draw(land).rounded_rectangle((11, 8, W - 12, H - 11), radius=16, fill=255)
    img.paste(regions, (0, 0), land)
    px, ow, lm = img.load(), owner.load(), land.load()
    for y in range(1, H - 1):
        for x in range(1, W - 1):
            if lm[x, y] and ow[x, y] and any(ow[x + dx, y + dy] != ow[x, y] for dx, dy in ((1, 0), (0, 1))):
                px[x, y] = INK
    # Une rivière qui descend vers le lac du bas, par-dessus les régions.
    d.line([(150, 8), (140, 40), (118, 60), (104, 84), (122, 112)], fill=WATER, width=3)

    # Chemins entre les régions jouables : Deervalor -> Windleaf.
    d.line([(60, 50), (78, 66), (96, 80)], fill=ROAD, width=2)

    # Cadre : contour encre et filet doré.
    d.rectangle((0, 0, W - 1, H - 1), outline=(20, 27, 27))
    d.rectangle((2, 2, W - 3, H - 3), outline=(150, 100, 40))
    OUT.parent.mkdir(parents=True, exist_ok=True)
    img.save(OUT)
    print(f"Créé : {OUT}")


if __name__ == "__main__":
    main()
