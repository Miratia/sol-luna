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
#   particles/*.png         particules : pétale, braise, poussière, pluie, feuille, gouttelette
#   shadow.png              ombre sous les pieds des personnages (18 x 6, noir transparent)
#   dialog/portrait_frame.png  cadre du portrait dans la boîte de dialogue (42 x 42)
#   journal_paper.png       papier du panneau des quêtes (16 x 16, à étirer en "9-slice", marges de 5 px)
#   event_emblem.png        emblème des bandeaux d'événement (23 x 23) : étoile dorée à 4 branches, pierre rouge au centre
#   quest_shields.png       icônes des quêtes, 4 images de 7 x 9 : principale (rouge), secondaire (vert), terminée (gris), toutes (losange doré)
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


# Petites images des particules de la cinématique (quelques pixels chacune), en blanc ou en
# couleur : Godot peut ensuite les teinter.
PARTICLES_OUT = Path("assets/ui/particles")
PARTICLES = {
    # pétale de lys : blanc avec une pointe rosée
    "petal": (["..ww.", ".wwwp", "wwwp.", ".wp.."], {"w": (255, 255, 255, 255), "p": (255, 210, 225, 255)}),
    # braise : un cœur clair entouré d'orange
    "ember": ([".o.", "oYo", ".o."], {"o": (255, 140, 40, 255), "Y": (255, 230, 120, 255)}),
    # poussière dorée : un seul pixel brillant
    "dust": (["Y"], {"Y": (255, 236, 160, 255)}),
    # goutte de pluie : un trait vertical
    "rain": (["b", "b", "B", "B"], {"b": (170, 200, 240, 160), "B": (200, 225, 255, 220)}),
    # feuille (cartes) : petite feuille verte en biais
    "leaf": (["..gg", ".gGg", "gGg.", "g..."], {"g": (96, 160, 64, 255), "G": (150, 205, 90, 255)}),
    # gouttelette (fontaine) : un point clair sur un point bleu
    "droplet": (["B", "b"], {"B": (225, 242, 255, 255), "b": (120, 180, 240, 220)}),
}


def make_particles():
    PARTICLES_OUT.mkdir(parents=True, exist_ok=True)
    for name, (rows, colors) in PARTICLES.items():
        img = Image.new("RGBA", (len(rows[0]), len(rows)), (0, 0, 0, 0))
        for y, row in enumerate(rows):
            for x, ch in enumerate(row):
                if ch != ".":
                    img.putpixel((x, y), colors[ch])
        img.save(PARTICLES_OUT / f"{name}.png")
        print(f"Créé : {PARTICLES_OUT / name}.png")


# Ombre au sol : une ellipse noire transparente, plus foncée au centre ("o") qu'au bord ("e").
SHADOW = [
    "...eeeeeeeeeeee...",
    ".eeeooooooooooeee.",
    "eeooooooooooooooee",
    "eeooooooooooooooee",
    ".eeeooooooooooeee.",
    "...eeeeeeeeeeee...",
]
SHADOW_PALETTE = {".": CLEAR, "e": (0, 0, 0, 60), "o": (0, 0, 0, 110)}


def portrait_frame(size=42):
    # Cadre du portrait, dans le style de la boîte de dialogue : contour foncé, bordure orange
    # avec une ombre brune en bas, fond crème. Coins arrondis d'un pixel.
    img = Image.new("RGBA", (size, size), CLEAR)
    last = size - 1
    for y in range(size):
        for x in range(size):
            edge = min(x, y, last - x, last - y)
            corner = (x in (0, last)) and (y in (0, last))
            if corner:
                continue
            if edge == 0:
                color = OUTLINE
            elif edge <= 2:
                color = BROWN if y >= last - 2 else ORANGE
            else:
                color = CREAM
            img.putpixel((x, y), color)
    return img


# Papier du panneau des quêtes : parchemin beige, bordure brune, coins arrondis d'un pixel.
PAPER = (232, 214, 172, 255)
PAPER_SHADE = (214, 192, 146, 255)
PAPER_EDGE = (120, 82, 52, 255)


def journal_paper(size=16):
    img = Image.new("RGBA", (size, size), CLEAR)
    last = size - 1
    for y in range(size):
        for x in range(size):
            if x in (0, last) and y in (0, last):
                continue
            edge = min(x, y, last - x, last - y)
            if edge == 0:
                color = OUTLINE
            elif edge == 1:
                color = PAPER_EDGE
            elif edge == 2:
                color = PAPER_SHADE
            else:
                color = PAPER
            img.putpixel((x, y), color)
    return img


# Écussons des quêtes (7 x 9) : contour foncé, couleur de la catégorie, reflet clair à gauche.
SHIELD = [
    "#######",
    "#hcccc#",
    "#hcccc#",
    "#hcccc#",
    "#hcccc#",
    ".#hcc#.",
    ".#ccc#.",
    "..#c#..",
    "...#...",
]
SHIELD_COLORS = [((190, 45, 45, 255), (235, 110, 100, 255)),   # principale : rouge
                 ((80, 140, 60, 255), (150, 200, 110, 255)),   # secondaire : vert
                 ((150, 145, 140, 255), (205, 200, 195, 255))]  # terminée : gris
# 4e image : losange doré, l'icône de l'onglet "toutes les quêtes".
ALL_ICON = [
    "...#...",
    "..#h#..",
    ".#hcc#.",
    "#hcccc#",
    ".#ccc#.",
    "..#c#..",
    "...#...",
    ".......",
    ".......",
]


def quest_shields():
    img = Image.new("RGBA", (7 * (len(SHIELD_COLORS) + 1), 9), CLEAR)
    for i, (color, light) in enumerate(SHIELD_COLORS):
        shield = draw(SHIELD, {".": CLEAR, "#": OUTLINE, "c": color, "h": light})
        img.paste(shield, (i * 7, 0))
    diamond = draw(ALL_ICON, {".": CLEAR, "#": OUTLINE, "c": (220, 175, 70, 255), "h": (250, 225, 140, 255)})
    img.paste(diamond, (len(SHIELD_COLORS) * 7, 1))
    return img


# Emblème des bandeaux d'événement (quête commencée ou terminée, objet trouvé) : une étoile dorée
# à 4 branches, avec une petite pierre rouge au centre.
GOLD = (220, 175, 70, 255)
GOLD_LIGHT = (250, 225, 140, 255)
GOLD_DARK = (150, 100, 40, 255)


def event_emblem(size=23):
    img = Image.new("RGBA", (size, size), CLEAR)
    c = size // 2

    def inside(x, y):
        # Un losange plein au centre, et 4 pointes qui s'affinent vers l'extérieur.
        dx, dy = abs(x - c), abs(y - c)
        if dx > c - 1 or dy > c - 1:
            return False
        return dx + dy <= 6 or dy <= (c - 1 - dx) / 2 or dx <= (c - 1 - dy) / 2

    for y in range(size):
        for x in range(size):
            if not inside(x, y):
                continue
            edge = not all(inside(x + ox, y + oy) for ox, oy in ((1, 0), (-1, 0), (0, 1), (0, -1)))
            if edge:
                color = OUTLINE
            elif x - c + y - c < 0:
                color = GOLD_LIGHT       # reflet en haut à gauche
            elif x - c + y - c > 2:
                color = GOLD_DARK        # ombre en bas à droite
            else:
                color = GOLD
            img.putpixel((x, y), color)
    # Une petite pierre au centre : un losange foncé avec un point clair.
    for ox, oy in ((0, -2), (-1, -1), (1, -1), (-2, 0), (2, 0), (-1, 1), (1, 1), (0, 2)):
        img.putpixel((c + ox, c + oy), OUTLINE)
    for ox, oy in ((0, -1), (-1, 0), (1, 0), (0, 1)):
        img.putpixel((c + ox, c + oy), (120, 30, 40, 255))
    img.putpixel((c, c), (240, 120, 110, 255))
    return img


def main():
    make_particles()
    event_emblem().save(OUT.parent / "event_emblem.png")
    print("Créé : assets/ui/event_emblem.png")
    journal_paper().save(OUT.parent / "journal_paper.png")
    quest_shields().save(OUT.parent / "quest_shields.png")
    print("Créé : assets/ui/journal_paper.png, assets/ui/quest_shields.png")
    OUT.mkdir(parents=True, exist_ok=True)
    portrait_frame().save(OUT / "portrait_frame.png")
    draw(SHADOW, SHADOW_PALETTE).save(OUT.parent / "shadow.png")
    print("Créé : assets/ui/shadow.png")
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
