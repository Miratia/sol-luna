# Icône PROVISOIRE du bouton d'aide « ? » (en haut à gauche, sous la boussole du Royal Leap),
# en attendant une vraie icône. Utilisation (depuis le dossier du projet) :
#   python tools/make_help_icon.py
# Résultat : assets/placeholders/help_icon.png (16 x 16), même taille que quest_icon.png et royal_leap_icon.png.
from pathlib import Path

from PIL import Image

OUT = Path("assets/placeholders/help_icon.png")

# Dessin en pixels : . vide, o contour foncé, g or, l or clair (reflet), d or foncé, ? lettre.
PIXELS = [
    "................",
    ".....oooooo.....",
    "...oogggggloo...",
    "..oggg????gllo..",
    "..ogg??gg??glo..",
    ".ogggggggg??glo.",
    ".oggggggg??ggdo.",
    ".ogggggg??gggdo.",
    ".ogggggg??gggdo.",
    ".oggggggggggddo.",
    "..ogggg??gggdo..",
    "..odggg??ggddo..",
    "...ooddddddoo...",
    ".....oooooo.....",
    "................",
    "................",
]
COLORS = {
    "o": (70, 42, 20, 255),
    "g": (232, 186, 92, 255),
    "l": (255, 232, 160, 255),
    "d": (176, 124, 52, 255),
    "?": (70, 42, 20, 255),
}


def main():
    img = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    for y, row in enumerate(PIXELS):
        for x, c in enumerate(row):
            if c in COLORS:
                img.putpixel((x, y), COLORS[c])
    OUT.parent.mkdir(parents=True, exist_ok=True)
    img.save(OUT)
    print(f"Créé : {OUT}")


if __name__ == "__main__":
    main()
