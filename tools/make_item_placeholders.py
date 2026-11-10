# Crée les icônes PROVISOIRES des objets de l'inventaire : des carrés de couleur de 16 x 16 pixels,
# avec un contour foncé et un reflet, dans assets/placeholders/item_<id>.png.
# À remplacer par de vraies icônes (mêmes noms de fichiers, ou changer "icon" dans dialogues/items.json).
# Utilisation (depuis le dossier du projet) : python tools/make_item_placeholders.py
from pathlib import Path

from PIL import Image

OUT = Path("assets/placeholders")
# Objet -> couleur du carré.
ITEMS = {
    "lily_crown": (240, 200, 80),      # doré
    "bread_basket": (200, 140, 80),    # brun clair
    "ladder": (150, 100, 60),          # bois
    "ribbon": (220, 90, 130),          # rose
    "wooden_sword": (190, 160, 110),   # bois clair
    "swords": (170, 180, 195),         # acier
    "lumen_lantern": (255, 170, 60),   # orange
    "lumen_seeds": (150, 230, 140),    # vert clair
    "kingdom_map": (225, 205, 160),    # parchemin
}
OUTLINE = (20, 27, 27, 255)


def square(color):
    img = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    light = tuple(min(255, c + 45) for c in color) + (255,)
    dark = tuple(max(0, c - 55) for c in color) + (255,)
    for y in range(1, 15):
        for x in range(1, 15):
            edge = x in (1, 14) or y in (1, 14)
            img.putpixel((x, y), OUTLINE if edge else color + (255,))
    for i in range(2, 14):
        img.putpixel((i, 2), light)
        img.putpixel((2, i), light)
        img.putpixel((i, 13), dark)
        img.putpixel((13, i), dark)
    return img


if __name__ == "__main__":
    for item_id, color in ITEMS.items():
        square(color).save(OUT / f"item_{item_id}.png")
    print("Créé :", ", ".join(f"item_{i}" for i in ITEMS))
