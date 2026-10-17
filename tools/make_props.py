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
    # Windleaf : camp du Raid et forêt dense autour du village
    "tent": ("tileset_camp.png", (64, 0, 112, 48), (40, 14)),
    "forest_pines": ("TilesetNature.png", (0, 32, 64, 80), (56, 14)),
    "forest_oaks": ("TilesetNature.png", (64, 32, 128, 80), (56, 14)),
    "stump": ("TilesetNature.png", (0, 128, 32, 160), (26, 8)),
    "rock_brown": ("TilesetNature.png", (192, 128, 224, 160), (26, 10)),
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
    # Windleaf (tools/make_windleaf_placeholders.py)
    "treehouse": (Path("assets/placeholders/treehouse.png"), (20, 10)),
    "archery_target": (Path("assets/placeholders/archery_target.png"), (18, 6)),
    "canopy": (Path("assets/placeholders/canopy.png"), (52, 8)),
    "banner_green": (Path("assets/placeholders/banner_green.png"), (6, 4)),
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


# Objets dessinés avec un shader (scenes/props/<shader>.gdshader) : nom du shader et réglages.
#   wind_sway : vagues de lumière sur le feuillage (target 0) ; strength = force (0.1 = 10 %),
#               speed = vitesse, wave_size = écart entre deux vagues.
#   water_shimmer : reflets qui glissent sur l'eau ; strength = force, speed = vitesse.
SHADERS = {
    "tree_round": ("wind_sway", {"target": 0, "strength": 0.16, "speed": 1.2, "wave_size": 0.25}),
    "tree_tall": ("wind_sway", {"target": 0, "strength": 0.16, "speed": 1.0, "wave_size": 0.25}),
    "bush": ("wind_sway", {"target": 0, "strength": 0.12, "speed": 1.6, "wave_size": 0.35}),
    "bush_small": ("wind_sway", {"target": 0, "strength": 0.12, "speed": 1.8, "wave_size": 0.35}),
    "fountain": ("water_shimmer", {"strength": 0.35, "speed": 2.0}),
    "banner_green": ("wind_sway", {"target": 1, "strength": 0.35, "speed": 2.5, "wave_size": 0.35}),
    "forest_pines": ("wind_sway", {"target": 0, "strength": 0.12, "speed": 0.9, "wave_size": 0.25}),
    "forest_oaks": ("wind_sway", {"target": 0, "strength": 0.12, "speed": 0.8, "wave_size": 0.25}),
}


def write_scene(name, texture_path, size, collision):
    w, h = size
    cw, ch = collision
    resources, extra_nodes = EXTRAS.get(name, ([], ""))
    extra_resources = "".join("\n" + line for line in resources)
    # Shader : un "matériau" qui l'applique au Sprite2D, avec ses réglages.
    shader_material, material_line = "", ""
    if name in SHADERS:
        shader, params = SHADERS[name]
        extra_resources += f'\n[ext_resource type="Shader" path="res://scenes/props/{shader}.gdshader" id="5_shader"]'
        shader_material = '\n[sub_resource type="ShaderMaterial" id="ShaderMaterial_props"]\nshader = ExtResource("5_shader")\n'
        shader_material += "".join(f"shader_parameter/{key} = {value}\n" for key, value in params.items())
        material_line = 'material = SubResource("ShaderMaterial_props")\n'
    scene = f'''[gd_scene format=3]

[ext_resource type="Texture2D" path="res://{texture_path.as_posix()}" id="1_texture"]{extra_resources}

[sub_resource type="RectangleShape2D" id="RectangleShape2D_base"]
size = Vector2({cw}, {ch})
{shader_material}
[node name="{pascal(name)}" type="StaticBody2D"]

[node name="Sprite2D" type="Sprite2D" parent="."]
{material_line}texture = ExtResource("1_texture")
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
