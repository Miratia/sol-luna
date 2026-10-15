# Convertit les portraits des personnages (boîte de dialogue) au format du jeu.
#
# Utilisation (depuis le dossier du projet) :
#   python tools/convert_portraits.py
#
# Lit les portraits d'origine dans assets/characters/portraits/sources/ (fond magenta, ex. "sol.png")
# et écrit les portraits du jeu dans assets/characters/portraits/ (même nom), en 36 x 36 pixels,
# fond transparent.
# Chaque pixel du résultat prend la couleur DOMINANTE de sa zone dans l'original (et non la moyenne) :
# les couleurs restent franches et les contours nets, comme du vrai pixel art.
# Le dossier sources/ contient un fichier ".gdignore" : Godot n'importe pas les grandes images.
from collections import Counter
from pathlib import Path

import numpy as np
from PIL import Image

SOURCES = Path("assets/characters/portraits/sources")
OUT = Path("assets/characters/portraits")
SIZE = 36


def remove_magenta(img):
    # Le fond magenta (et la bordure rosée laissée autour du personnage) devient transparent.
    rgb = np.asarray(img.convert("RGB")).astype(int)
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    background = (r > 170) & (b > 170) & (g < 110)
    pink_edge = (~background) & (r - g > 90) & (b - g > 90)
    alpha = np.where(background | pink_edge, 0, 255)
    return np.dstack([rgb, alpha]).astype(np.uint8)


def dominant_resize(pixels, size):
    # Chaque pixel de sortie : la couleur la plus fréquente de sa zone (on ignore le bord de la zone,
    # souvent flou), ou transparent si la zone est surtout transparente.
    height, width = pixels.shape[:2]
    out = np.zeros((size, size, 4), np.uint8)
    for y in range(size):
        for x in range(size):
            y0, y1 = y * height // size, max((y + 1) * height // size, y * height // size + 1)
            x0, x1 = x * width // size, max((x + 1) * width // size, x * width // size + 1)
            my, mx = (y1 - y0) // 4, (x1 - x0) // 4
            zone = pixels[y0 + my:y1 - my, x0 + mx:x1 - mx].reshape(-1, 4)
            opaque = zone[zone[:, 3] > 128]
            if len(opaque) * 2 < len(zone):
                continue
            rounded = (opaque[:, :3] // 8) * 8
            key = Counter(map(tuple, rounded)).most_common(1)[0][0]
            out[y, x, :3] = opaque[(rounded == key).all(1)][:, :3].mean(0)
            out[y, x, 3] = 255
    return Image.fromarray(out, "RGBA")


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for src in sorted(SOURCES.glob("*.png")):
        portrait = dominant_resize(remove_magenta(Image.open(src)), SIZE)
        portrait.save(OUT / src.name)
        print(f"Créé : {OUT / src.name} ({SIZE} x {SIZE})")


if __name__ == "__main__":
    main()
