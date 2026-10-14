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

# Objets du pack Fan-tasy (redistribution interdite) : on ne copie pas les images,
# les scènes pointent directement vers assets/tiles/ (que chacun installe de son côté).
# nom : (chemin de l'image, (largeur, hauteur) de la collision à la base)
FANTASY = Path("assets/tiles/Art")
FANTASY_PROPS = {
    "house_small": (FANTASY / "Buildings/House_Hay_1.png", (80, 44)),
    "house_wide": (FANTASY / "Buildings/House_Hay_2.png", (149, 48)),
    "house_big": (FANTASY / "Buildings/House_Hay_3.png", (172, 52)),
    "house_purple": (FANTASY / "Buildings/House_Hay_4_Purple.png", (120, 52)),
    "well": (FANTASY / "Buildings/Well_Hay_1.png", (44, 16)),
    "tree_round": (FANTASY / "Trees and Bushes/Tree_Emerald_1.png", (14, 8)),
    "tree_tall": (FANTASY / "Trees and Bushes/Tree_Emerald_3.png", (14, 8)),
    "bush": (FANTASY / "Trees and Bushes/Bush_Emerald_1.png", (32, 12)),
    "bush_small": (FANTASY / "Trees and Bushes/Bush_Emerald_3.png", (22, 10)),
    "sign": (FANTASY / "Props/Sign_1.png", (6, 4)),
}

# Objets dessinés par nos soins (tools/make_placeholders.py).
OWN_PROPS = {
    "fountain": (Path("assets/placeholders/fountain.png"), (56, 22)),
}


def pascal(text):
    return "".join(part.capitalize() for part in text.split("_"))


# Effets attachés à certains objets : ressources en plus, puis nœuds en plus.
PARTICLES_SCRIPT = '[ext_resource type="Script" path="res://scripts/ambient_particles.gd" id="2_particles"]'
EXTRAS = {
    # Fontaine : gouttelettes autour du haut du jet.
    "fountain": ([PARTICLES_SCRIPT], '''
[node name="Splash" type="CPUParticles2D" parent="."]
position = Vector2(-3, -47)
script = ExtResource("2_particles")
preset = "splash"
'''),
    # Fourneau de la forge : étincelles au-dessus de la cheminée, lumière orange qui vacille à la bouche.
    "kiln": ([PARTICLES_SCRIPT,
              '[ext_resource type="Texture2D" path="res://scenes/props/light_glow.tres" id="3_glow"]',
              '[ext_resource type="Script" path="res://scripts/flicker_light.gd" id="4_flicker"]'], '''
[node name="Sparks" type="CPUParticles2D" parent="."]
position = Vector2(0, -36)
script = ExtResource("2_particles")
preset = "sparks"

[node name="Light" type="PointLight2D" parent="."]
position = Vector2(0, -10)
color = Color(1, 0.6, 0.3, 1)
energy = 0.6
texture = ExtResource("3_glow")
script = ExtResource("4_flicker")
amount = 0.15
'''),
}


# Objets dont le feuillage ondule dans le vent (scenes/props/wind_sway.gdshader) :
# force des vagues de lumière (0.1 = 10 %), vitesse, écart entre deux vagues.
WIND = {
    "tree_round": (0.16, 1.2, 0.25),
    "tree_tall": (0.16, 1.0, 0.25),
    "bush": (0.12, 1.6, 0.35),
    "bush_small": (0.12, 1.8, 0.35),
}


def write_scene(name, texture_path, size, collision):
    w, h = size
    cw, ch = collision
    resources, extra_nodes = EXTRAS.get(name, ([], ""))
    extra_resources = "".join("\n" + line for line in resources)
    # Vent : un "matériau" qui applique le shader au Sprite2D, avec ses réglages.
    wind_material, wind_line = "", ""
    if name in WIND:
        strength, speed, wave_size = WIND[name]
        extra_resources += '\n[ext_resource type="Shader" path="res://scenes/props/wind_sway.gdshader" id="5_wind"]'
        wind_material = f'''
[sub_resource type="ShaderMaterial" id="ShaderMaterial_wind"]
shader = ExtResource("5_wind")
shader_parameter/target = 0
shader_parameter/strength = {strength}
shader_parameter/speed = {speed}
shader_parameter/wave_size = {wave_size}
'''
        wind_line = 'material = SubResource("ShaderMaterial_wind")\n'
    scene = f'''[gd_scene format=3]

[ext_resource type="Texture2D" path="res://{texture_path.as_posix()}" id="1_texture"]{extra_resources}

[sub_resource type="RectangleShape2D" id="RectangleShape2D_base"]
size = Vector2({cw}, {ch})
{wind_material}
[node name="{pascal(name)}" type="StaticBody2D"]

[node name="Sprite2D" type="Sprite2D" parent="."]
{wind_line}texture = ExtResource("1_texture")
centered = false
offset = Vector2({-(w // 2)}, {-h})

[node name="CollisionShape2D" type="CollisionShape2D" parent="."]
position = Vector2(0, {-(ch // 2)})
shape = SubResource("RectangleShape2D_base")
{extra_nodes}'''
    (OUT_SCENES / f"{name}.tscn").write_text(scene, encoding="utf-8", newline="\n")
    print(f"Créé : {name} ({w} x {h})")


def main():
    OUT_IMAGES.mkdir(parents=True, exist_ok=True)
    sheets = {}
    for name, (sheet, box, (cw, ch)) in PROPS.items():
        if sheet not in sheets:
            sheets[sheet] = Image.open(NINJA / sheet).convert("RGBA")
        image = sheets[sheet].crop(box)
        image = image.crop(image.getbbox())  # retire les bords transparents
        image.save(OUT_IMAGES / f"{name}.png")
        write_scene(name, OUT_IMAGES / f"{name}.png", image.size, (cw, ch))
    for name, (path, collision) in {**FANTASY_PROPS, **OWN_PROPS}.items():
        write_scene(name, path, Image.open(path).size, collision)


if __name__ == "__main__":
    main()
