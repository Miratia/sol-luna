# Réduit les images de la cinématique d'ouverture à la taille du jeu (pixels du jeu = 320 x 180).
#
# Utilisation (depuis le dossier du projet) :
#   python tools/convert_cinematic.py
#
# Lit les grandes images d'origine dans assets/cinematic/sources/ (nommées "01_kingdom.png",
# "02_royal_couple.png"...) et écrit les images réduites dans assets/cinematic/ (même nom).
# La taille dépend du format de l'image :
#   16:9 (format de l'écran)    -> 320 x 180 (image fixe)
#   4:3 (plus haute que l'écran) -> 320 x 240 (l'image peut glisser de haut en bas)
#   21:9 (panoramique)          -> environ 420 x 180 (l'image peut glisser de gauche à droite)
# Chaque pixel du résultat est la moyenne de la zone correspondante de l'original : sur ces images
# très détaillées, c'est ce qui garde le mieux les formes. Godot les affiche ensuite sans lissage.
#
# Le dossier sources/ contient un fichier ".gdignore" : Godot n'importe pas ces grandes images.
from pathlib import Path

from PIL import Image

SOURCES = Path("assets/cinematic/sources")
OUT = Path("assets/cinematic")
GAME_W, GAME_H = 320, 180


def target_size(width, height):
    ratio = width / height
    if ratio < 1.6:
        # Plus haute que l'écran : on garde la largeur du jeu.
        return GAME_W, round(GAME_W / ratio)
    if ratio > 2.0:
        # Panoramique : on garde la hauteur du jeu.
        return round(GAME_H * ratio), GAME_H
    return GAME_W, GAME_H


def crop_to_ratio(img, w, h):
    # Coupe un tout petit peu les bords pour avoir exactement les proportions voulues (pas de déformation).
    ratio = w / h
    if img.width / img.height > ratio:
        new_w = round(img.height * ratio)
        left = (img.width - new_w) // 2
        return img.crop((left, 0, left + new_w, img.height))
    new_h = round(img.width / ratio)
    top = (img.height - new_h) // 2
    return img.crop((0, top, img.width, top + new_h))


def main():
    for src in sorted(SOURCES.glob("*.png")):
        img = Image.open(src).convert("RGB")
        w, h = target_size(img.width, img.height)
        small = crop_to_ratio(img, w, h).resize((w, h), Image.Resampling.BOX)
        small.save(OUT / src.name)
        print(f"Créé : {OUT / src.name} ({w} x {h})")


if __name__ == "__main__":
    main()
