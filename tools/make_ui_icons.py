# Crée les petites icônes de l'interface en pixel art (assets/ui/).
#   valor_icon.png (9 x 9) : l'icône de la Valor, en haut à droite de l'écran (scenes/ui/valor_bar.tscn).
# Chaque icône est dessinée à la main, lettre par lettre : "." = transparent, les autres lettres = PALETTE.
# Utilisation (depuis le dossier du projet) : python tools/make_ui_icons.py
from pathlib import Path

from PIL import Image

OUT = Path("assets/ui")
PALETTE = {
    "k": (20, 27, 27),      # contour
    "g": (255, 181, 61),    # or
    "l": (255, 232, 153),   # or clair (reflet)
    "d": (201, 122, 32),    # or foncé (ombre)
}

# La Valor : une étoile dorée à quatre branches (comme l'emblème des bandeaux de quête).
VALOR = [
    "....k....",
    "...klk...",
    "...klk...",
    ".kklggkk.",
    "klllgdddk",
    ".kkggdkk.",
    "...kdk...",
    "...kdk...",
    "....k....",
]


def draw(rows):
    img = Image.new("RGBA", (len(rows[0]), len(rows)), (0, 0, 0, 0))
    for y, row in enumerate(rows):
        for x, letter in enumerate(row):
            if letter != ".":
                img.putpixel((x, y), PALETTE[letter] + (255,))
    return img


if __name__ == "__main__":
    draw(VALOR).save(OUT / "valor_icon.png")
    print("Créé : valor_icon")
