# Réduit la carte du monde du Royal Leap (image de l'équipe) à la taille du jeu : 320 x 180.
#
# Utilisation (depuis le dossier du projet) :
#   python tools/convert_world_map.py
#
# Lit assets/ui/sources/royal_leap_map.png (la grande image d'origine, 16:9) et écrit
# assets/ui/royal_leap_map.png (320 x 180). Chaque pixel du résultat est la moyenne de la zone
# correspondante de l'original, comme pour la cinématique (tools/convert_cinematic.py) ; Godot
# l'affiche ensuite sans lissage.
# Les noms des régions ne sont pas sur l'image : le jeu les écrit (dialogues/royal_leap.json, qui
# donne aussi leur place sur cette image de 320 x 180).
# Le dossier sources/ contient un fichier ".gdignore" : Godot n'importe pas la grande image.
from pathlib import Path

from PIL import Image

SOURCE = Path("assets/ui/sources/royal_leap_map.png")
OUT = Path("assets/ui/royal_leap_map.png")
SIZE = (320, 180)


def main():
    image = Image.open(SOURCE).convert("RGB")
    image.resize(SIZE, Image.Resampling.BOX).save(OUT)
    print(f"Créé : {OUT} {SIZE[0]} x {SIZE[1]}")


if __name__ == "__main__":
    main()
