# Petit cadenas PROVISOIRE (7 x 8) posé à côté du nom des régions verrouillées, dans le menu
# « The Royal Leap » (voir scripts/royal_leap.gd).
# Utilisation (depuis le dossier du projet) : python tools/make_royal_leap_lock.py
# Résultat : assets/placeholders/royal_leap_lock.png
from pathlib import Path

from PIL import Image

OUT = Path("assets/placeholders/royal_leap_lock.png")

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


def main():
    img = Image.new("RGBA", (len(LOCK[0]), len(LOCK)), (0, 0, 0, 0))
    for y, row in enumerate(LOCK):
        for x, ch in enumerate(row):
            if ch == "#":
                img.putpixel((x, y), (40, 36, 44, 255))
            elif ch == "c":
                img.putpixel((x, y), (200, 196, 190, 255))
    img.save(OUT)
    print(f"Créé : {OUT}")


if __name__ == "__main__":
    main()
