# Crée l'ours provisoire (chapitre 7, l'attaque des ours dans la grande forêt de Windleaf), au format des
# personnages du jeu : cases de 40 x 48 px, lignes gauche, droite, haut, bas.
#   assets/placeholders/bear_walk_40x48.png  (4 images de marche par ligne)
#   assets/placeholders/bear_idle_40x48.png  (1 image par ligne)
# Un ours brun dessiné simplement (formes pleines + contour), à remplacer par un vrai sprite.
# Utilisation (depuis le dossier du projet) : python tools/make_bear_placeholder.py
from PIL import Image, ImageDraw

W, H = 40, 48
OUTLINE = (43, 26, 16, 255)
FUR = (107, 66, 38, 255)
FUR_LIGHT = (138, 90, 54, 255)
MUZZLE = (196, 154, 108, 255)
BLACK = (20, 12, 8, 255)


def side(d, step):
    # Ours vu de profil, tourné vers la droite. step : 0 à 3 (les pattes avancent et reculent).
    swing = [0, 2, 0, -2][step]
    for (x, front) in ((4, False), (10, True), (20, False), (26, True)):
        dx = swing if front else -swing
        d.rectangle((x + dx, 32, x + dx + 4, 42), fill=FUR, outline=OUTLINE)
    bob = 1 if step in (1, 3) else 0
    d.ellipse((1, 14 + bob, 31, 38 + bob), fill=FUR, outline=OUTLINE)
    d.ellipse((5, 17 + bob, 23, 26 + bob), fill=FUR_LIGHT)
    d.ellipse((24, 6 + bob, 29, 12 + bob), fill=FUR, outline=OUTLINE)
    d.ellipse((21, 9 + bob, 36, 26 + bob), fill=FUR, outline=OUTLINE)
    d.ellipse((30, 16 + bob, 39, 24 + bob), fill=MUZZLE, outline=OUTLINE)
    d.rectangle((37, 18 + bob, 38, 19 + bob), fill=BLACK)
    d.rectangle((29, 13 + bob, 30, 14 + bob), fill=BLACK)


def front(d, step, back=False):
    # Ours vu de face (ou de dos).
    swing = [0, 2, 0, -2][step]
    d.rectangle((9, 34 - max(swing, 0), 15, 42 - max(swing, 0)), fill=FUR, outline=OUTLINE)
    d.rectangle((25, 34 - max(-swing, 0), 31, 42 - max(-swing, 0)), fill=FUR, outline=OUTLINE)
    d.ellipse((4, 16, 36, 41), fill=FUR, outline=OUTLINE)
    if not back:
        d.ellipse((12, 24, 28, 38), fill=FUR_LIGHT)
    d.ellipse((7, 4, 14, 11), fill=FUR, outline=OUTLINE)
    d.ellipse((26, 4, 33, 11), fill=FUR, outline=OUTLINE)
    d.ellipse((9, 6, 31, 27), fill=FUR, outline=OUTLINE)
    if not back:
        d.ellipse((14, 16, 26, 25), fill=MUZZLE, outline=OUTLINE)
        d.rectangle((19, 17, 21, 19), fill=BLACK)
        d.rectangle((14, 12, 15, 13), fill=BLACK)
        d.rectangle((25, 12, 26, 13), fill=BLACK)


def cell(row, step):
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    if row in ("left", "right"):
        side(d, step)
        if row == "left":
            img = img.transpose(Image.FLIP_LEFT_RIGHT)
    else:
        front(d, step, back=(row == "up"))
    return img


ROWS = ["left", "right", "up", "down"]
walk = Image.new("RGBA", (W * 4, H * 4), (0, 0, 0, 0))
idle = Image.new("RGBA", (W, H * 4), (0, 0, 0, 0))
for r, row in enumerate(ROWS):
    for step in range(4):
        walk.paste(cell(row, step), (step * W, r * H))
    idle.paste(cell(row, 0), (0, r * H))
walk.save("assets/placeholders/bear_walk_40x48.png")
idle.save("assets/placeholders/bear_idle_40x48.png")
print("ok")
