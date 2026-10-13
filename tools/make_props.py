# Découpe des objets dans les planches de Ninja Adventure (CC0) et crée une scène d'objet pour chacun.
# Utilisation (depuis le dossier du projet) : python tools/make_props.py
# Il faut le pack complet dans assets/ninja_adventure/ (voir README).
# Résultat :
#   assets/tiles_ninja/props/<nom>.png      l'image de l'objet (enregistrée dans Git)
#   scenes/props/<nom>.tscn                 la scène : StaticBody2D, origine à la base, collision à la base
from pathlib import Path

from PIL import Image

NINJA = Path("assets/ninja_adventure/Ninja Adventure - Asset Pack/Backgrounds/Tilesets")
OUT_IMAGES = Path("assets/tiles_ninja/props")
OUT_SCENES = Path("scenes/props")

# nom : (planche, (x0, y0, x1, y1) en pixels, (largeur, hauteur) de la collision à la base)
PROPS = {
    # Archives
    "bookshelf_wide": ("TilesetElement.png", (128, 112, 160, 142), (30, 10)),
    "bookshelf_narrow": ("TilesetElement.png", (48, 113, 64, 142), (14, 10)),
    "shelf_empty": ("TilesetElement.png", (160, 113, 192, 142), (30, 10)),
    "long_table": ("TilesetElement.png", (33, 162, 78, 175), (43, 9)),
    "stool": ("TilesetElement.png", (80, 119, 96, 131), (10, 4)),
    "cabinet": ("TilesetElement.png", (32, 120, 48, 144), (14, 10)),
    "dresser": ("TilesetElement.png", (96, 121, 128, 144), (30, 10)),
    "potted_plant": ("TilesetElement.png", (0, 120, 15, 144), (10, 6)),
    # Cuisine
    "shelf_pots": ("TilesetElement.png", (64, 113, 80, 142), (14, 10)),
    "oven": ("TilesetHouse.png", (466, 178, 494, 206), (26, 12)),
    # Forge (pour le village)
    "kiln": ("TilesetHouse.png", (498, 199, 526, 238), (26, 12)),
    "workbench": ("TilesetHouse.png", (466, 132, 494, 155), (26, 10)),
}


def pascal(text):
    return "".join(part.capitalize() for part in text.split("_"))


def main():
    OUT_IMAGES.mkdir(parents=True, exist_ok=True)
    sheets = {}
    for name, (sheet, box, (cw, ch)) in PROPS.items():
        if sheet not in sheets:
            sheets[sheet] = Image.open(NINJA / sheet).convert("RGBA")
        image = sheets[sheet].crop(box)
        image = image.crop(image.getbbox())  # retire les bords transparents
        image.save(OUT_IMAGES / f"{name}.png")
        w, h = image.size
        scene = f'''[gd_scene format=3]

[ext_resource type="Texture2D" path="res://assets/tiles_ninja/props/{name}.png" id="1_texture"]

[sub_resource type="RectangleShape2D" id="RectangleShape2D_base"]
size = Vector2({cw}, {ch})

[node name="{pascal(name)}" type="StaticBody2D"]

[node name="Sprite2D" type="Sprite2D" parent="."]
texture = ExtResource("1_texture")
centered = false
offset = Vector2({-(w // 2)}, {-h})

[node name="CollisionShape2D" type="CollisionShape2D" parent="."]
position = Vector2(0, {-(ch // 2)})
shape = SubResource("RectangleShape2D_base")
'''
        (OUT_SCENES / f"{name}.tscn").write_text(scene, encoding="utf-8", newline="\n")
        print(f"Créé : {name} ({w} x {h})")


if __name__ == "__main__":
    main()
