# Dessine les petits éléments d'interface du jeu, dans les couleurs de la boîte de dialogue
# de Ninja Adventure, et copie les images de ce pack utilisées par le jeu.
# Utilisation (depuis le dossier du projet) : python tools/make_ui.py
# Résultat dans assets/ui/dialog/ :
#   speech_bubble.png       bulle au-dessus d'un PNJ (12 x 12, à étirer en "9-slice", marges de 4 px)
#   speech_bubble_tail.png  pointe de la bulle (9 x 5), posée sous la bulle
#   next_arrow.png          petite flèche "appuyez pour continuer" (7 x 5)
#   dialog_box.png          boîte de dialogue avec onglet du nom (copie de Ninja Adventure, CC0)
#   talk_indicator.png      bulles "..." animées, 4 images de 20 x 16 (copie de Ninja Adventure, CC0)
# et dans assets/ui/ :
#   quest_icon.png          parchemin du bouton des objectifs (copie de Ninja Adventure, CC0)
import shutil
from pathlib import Path

from PIL import Image

OUT = Path("assets/ui/dialog")
NINJA_UI = Path("assets/ninja_adventure/Ninja Adventure - Asset Pack/Ui/Dialog")
NINJA_ITEMS = Path("assets/ninja_adventure/Ninja Adventure - Asset Pack/Items")

# Couleurs relevées dans la boîte de dialogue de Ninja Adventure.
OUTLINE = (20, 27, 27, 255)
BROWN = (150, 83, 64, 255)
ORANGE = (255, 173, 93, 255)
SHADE = (211, 134, 95, 255)
CREAM = (242, 234, 241, 255)
CLEAR = (0, 0, 0, 0)


def draw(rows, palette):
    # Dessine une image à partir de lignes de caractères (un caractère = un pixel).
    img = Image.new("RGBA", (len(rows[0]), len(rows)), CLEAR)
    for y, row in enumerate(rows):
        for x, ch in enumerate(row):
            img.putpixel((x, y), palette[ch])
    return img


PALETTE = {".": CLEAR, "#": OUTLINE, "c": CREAM, "s": SHADE, "o": ORANGE, "b": BROWN}

# Bulle : contour foncé, coins arrondis, fond crème, ombre orangée en bas pour le relief.
BUBBLE = [
    "..########..",
    ".#cccccccc#.",
    "#cccccccccc#",
    "#cccccccccc#",
    "#cccccccccc#",
    "#cccccccccc#",
    "#cccccccccc#",
    "#cccccccccc#",
    "#cccccccccc#",
    "#ssssssssss#",
    ".#ssssssss#.",
    "..########..",
]

# Pointe de la bulle : elle se pose sur le bas de la bulle (la 1re ligne recouvre le contour).
TAIL = [
    "#sssssss#",
    ".#ccccc#.",
    "..#ccc#..",
    "...#c#...",
    "....#....",
]

# Flèche "suivant" : petit triangle orange avec ombre brune.
ARROW = [
    "#######",
    "#ooooo#",
    ".#oob#.",
    "..#b#..",
    "...#...",
]


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    draw(BUBBLE, PALETTE).save(OUT / "speech_bubble.png")
    draw(TAIL, PALETTE).save(OUT / "speech_bubble_tail.png")
    draw(ARROW, PALETTE).save(OUT / "next_arrow.png")
    shutil.copyfile(NINJA_UI / "DialogBox.png", OUT / "dialog_box.png")
    shutil.copyfile(NINJA_UI / "DialogInfo.png", OUT / "talk_indicator.png")
    shutil.copyfile(NINJA_ITEMS / "Scroll/ScrollEmpty.png", OUT.parent / "quest_icon.png")
    print("Créé : assets/ui/quest_icon.png")
    for f in sorted(OUT.glob("*.png")):
        print(f"Créé : {f}")


if __name__ == "__main__":
    main()
