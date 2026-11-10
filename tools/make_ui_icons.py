# Crée les petites icônes de l'interface en pixel art (assets/ui/).
#   valor_icon.png (9 x 9) : l'icône de la Valor, en haut à droite de l'écran (scenes/ui/valor_bar.tscn).
#   buttons/<nom>_normal.png et buttons/<nom>_hover.png (20 x 20) : les 4 boutons en haut à gauche
#     (scenes/ui/quest_hud.tscn) : un cadre bleu-gris foncé dessiné ici (contour doré au survol), avec au centre
#     le symbole de 16 x 16 de buttons/sources/<nom>.png (fait avec PixelLab).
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


# Les boutons : nom -> symbole (buttons/sources/<nom>.png).
BUTTONS = ["quests", "royal_leap", "inventory", "help"]
BUTTON_SIZE = 20
FRAME = {
    False: {"edge": (20, 27, 27), "top": (66, 78, 104), "fill": (46, 56, 78), "bottom": (32, 38, 54)},
    True: {"edge": (232, 176, 72), "top": (88, 102, 132), "fill": (60, 72, 98), "bottom": (32, 38, 54)},
}


def button(symbol_path, hover):
    # Carré aux coins arrondis : contour, reflet en haut, ombre en bas ; le symbole au centre.
    colors = FRAME[hover]
    img = Image.new("RGBA", (BUTTON_SIZE, BUTTON_SIZE), (0, 0, 0, 0))
    last = BUTTON_SIZE - 1
    for y in range(BUTTON_SIZE):
        for x in range(BUTTON_SIZE):
            if x in (0, last) and y in (0, last):
                continue
            if x in (0, last) or y in (0, last):
                color = colors["edge"]
            elif y == 1:
                color = colors["top"]
            elif y == last - 1:
                color = colors["bottom"]
            else:
                color = colors["fill"]
            img.putpixel((x, y), color + (255,))
    symbol = Image.open(symbol_path).convert("RGBA")
    img.alpha_composite(symbol, ((BUTTON_SIZE - symbol.width) // 2, (BUTTON_SIZE - symbol.height) // 2))
    return img


def draw(rows):
    img = Image.new("RGBA", (len(rows[0]), len(rows)), (0, 0, 0, 0))
    for y, row in enumerate(rows):
        for x, letter in enumerate(row):
            if letter != ".":
                img.putpixel((x, y), PALETTE[letter] + (255,))
    return img


if __name__ == "__main__":
    draw(VALOR).save(OUT / "valor_icon.png")
    for name in BUTTONS:
        for hover in (False, True):
            button(OUT / "buttons" / "sources" / f"{name}.png", hover).save(
                OUT / "buttons" / f"{name}_{'hover' if hover else 'normal'}.png")
    print("Créé : valor_icon, boutons", ", ".join(BUTTONS))
