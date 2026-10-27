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

# Objets des packs CraftPix (redistribution interdite) : comme pour Fan-tasy, on ne copie pas les images,
# les scènes pointent vers assets/craftpix/ (que chacun installe de son côté, voir README).
# nom : (chemin de l'image, zone de la planche (x0, y0, x1, y1) ou None pour toute l'image,
#        (largeur, hauteur) de la collision à la base, ou None : pas de collision, on marche dessus)
# L'objet est posé sur le bas de sa partie visible (ombre comprise), centré.
CRAFTPIX = Path("assets/craftpix")
BUSHES = CRAFTPIX / "craftpix-net-141354-free-top-down-bushes-pixel-art/PNG/Assets_shadow"
FOREST = CRAFTPIX / "craftpix-net-505052-free-forest-objects-top-down-pixel-art/PNG/Assets"
DUNGEON = CRAFTPIX / "craftpix-net-218281-free-pixel-art-dungeon-objects-asset-pack/PNG"
ROCKY = CRAFTPIX / "craftpix-net-639143-free-rocky-area-objects-pixel-art/PNG/Objects_separately"
HOME = CRAFTPIX / "craftpix-net-654184-main-characters-home-free-top-down-pixel-art-asset/Tiled_files/exterior.png"
# Pack « Pixel Crawler » (Anokolisa) : même usage, rangé tel quel dans assets/pixel_crawler/ (hors de Git).
PIXEL_CRAWLER_INTERIOR = Path("assets/pixel_crawler/Environment/Structures/Buildings/Interior/Interior_Props_01.png")
PIXEL_CRAWLER_STATIONS = Path("assets/pixel_crawler/Environment/Structures/Stations")
PIXEL_CRAWLER_FARM = Path("assets/pixel_crawler/Environment/Props/Static/Farm.png")
CRAFTPIX_PROPS = {
    # Windleaf : arbres de la forêt elfique
    "mega_tree": (FOREST / "Mega_tree1.png", None, (60, 18)),
    "light_balls_tree": (FOREST / "Light_balls_tree1.png", None, (22, 10)),
    "luminous_tree": (FOREST / "Luminous_tree3.png", None, (14, 8)),
    "willow": (FOREST / "Willow1.png", None, (26, 10)),
    "mushroom_white_red": (FOREST / "White-red_mushroom3.png", None, None),
    # Buissons et fougères (on traverse les petites plantes)
    "bush_blue_flowers": (BUSHES / "Bush_blue_flowers2.png", None, (22, 8)),
    "bush_pink_flowers": (BUSHES / "Bush_pink_flowers2.png", None, (22, 8)),
    "bush_red_flowers": (BUSHES / "Bush_red_flowers2.png", None, (22, 8)),
    "fern": (BUSHES / "Fern1_2.png", None, None),
    "fern_small": (BUSHES / "Fern2_3.png", None, None),
    # Camp du Raid (objets de donjon)
    "weapon_rack": (DUNGEON / "supplies_objects.png", (48, 368, 96, 416), (40, 8)),
    "weapon_rack_2": (DUNGEON / "supplies_objects.png", (96, 368, 144, 416), (40, 8)),
    "supply_shelf": (DUNGEON / "supplies_objects.png", (48, 16, 96, 64), (42, 10)),
    "supply_pile": (DUNGEON / "supplies_objects.png", (144, 272, 208, 320), (44, 12)),
    "sacks": (DUNGEON / "supplies_objects.png", (96, 248, 144, 288), (24, 8)),
    "big_barrel": (DUNGEON / "Other_objects.png", (0, 48, 32, 96), (24, 12)),
    # Chemin des bois des ours : forêt sombre et rocheuse
    "cave_entrance": (ROCKY / "Cave_entrance3_grass_shadow.png", None, (50, 14)),
    "rock_big": (ROCKY / "Oval_rock1_grass_shadow.png", None, (84, 22)),
    "rock_medium": (ROCKY / "Oval_rock2_grass_shadow.png", None, (44, 14)),
    "rock_small": (ROCKY / "Oval_rock4_grass_shadow.png", None, (28, 10)),
    "mushrooms_black": (ROCKY / "Black_mushrooms1_grass_shadow.png", None, None),
    "mushrooms_orange": (ROCKY / "Orange_mushrooms1_grass_shadow.png", None, None),
    "curved_tree": (FOREST / "Curved_tree1.png", None, (20, 10)),
    "curved_tree_small": (FOREST / "Curved_tree3.png", None, (14, 8)),
    "white_tree": (FOREST / "White_tree1.png", None, (14, 8)),
    "burned_tree": (BUSHES / "Burned_tree1.png", None, (12, 6)),
    # Cour du château, jardin à la française (pack « Main Characters Home »)
    "topiary": (HOME, (32, 448, 48, 464), (12, 6)),
    "topiary_big": (HOME, (193, 352, 224, 383), (24, 10)),
    "apple_tree": (HOME, (17, 372, 78, 445), (14, 8)),
    "flowers_pink": (HOME, (50, 866, 62, 888), None),
    "flowers_yellow": (HOME, (98, 866, 109, 878), None),
    "flowers_orange": (HOME, (130, 867, 143, 878), None),
    "flowers_red": (HOME, (164, 867, 173, 876), None),
    # Grande forêt de Windleaf (chemin des bois des ours)
    "big_tree_round": (HOME, (171, 547, 243, 624), (14, 8)),
    "big_tree_dense": (HOME, (195, 686, 252, 751), (14, 8)),
    "fallen_log": (HOME, (104, 678, 140, 700), (30, 8)),
    "stump_big": (HOME, (213, 795, 250, 823), (28, 10)),
    "mossy_rock": (HOME, (16, 704, 74, 774), (50, 14)),
    "dark_bush": (HOME, (19, 658, 62, 701), (32, 10)),
    # Cuisine du château (pack « Pixel Crawler »)
    "kitchen_hood": (PIXEL_CRAWLER_INTERIOR, (320, 48, 384, 144), (60, 12)),
    "brick_oven": (PIXEL_CRAWLER_INTERIOR, (384, 48, 432, 144), (44, 12)),
    "stove_double": (PIXEL_CRAWLER_INTERIOR, (144, 0, 176, 48), (30, 10)),
    "kitchen_range": (PIXEL_CRAWLER_INTERIOR, (176, 0, 224, 64), (46, 12)),
    "kitchen_counter": (PIXEL_CRAWLER_INTERIOR, (112, 222, 210, 256), (94, 12)),
    "plate_cabinet": (PIXEL_CRAWLER_INTERIOR, (176, 147, 237, 176), (58, 10)),
    "work_table": (PIXEL_CRAWLER_INTERIOR, (0, 0, 62, 26), (58, 10)),
    "barrel_small": (PIXEL_CRAWLER_INTERIOR, (224, 121, 240, 146), (14, 8)),
    # Forge du village de Deervalor (pack « Pixel Crawler ») ; le four animé est une scène faite à la main
    # (scenes/props/forge_furnace.tscn).
    "anvil_station": (PIXEL_CRAWLER_STATIONS / "Anvil/Anvil.png", (1, 37, 63, 78), (56, 10)),
    "forge_workbench": (PIXEL_CRAWLER_STATIONS / "Workbench/Workbench.png", (112, 62, 176, 112), (60, 10)),
    # Potagers du village de Windleaf (on marche entre les rangs, pas dessus : petite collision)
    "crop_carrot": (PIXEL_CRAWLER_FARM, (80, 16, 96, 32), (10, 4)),
    "crop_beet": (PIXEL_CRAWLER_FARM, (80, 48, 96, 64), (10, 4)),
    "crop_cabbage": (PIXEL_CRAWLER_FARM, (80, 80, 96, 96), (10, 4)),
    "crop_lettuce": (PIXEL_CRAWLER_FARM, (80, 112, 96, 128), (10, 4)),
    "crop_cauliflower": (PIXEL_CRAWLER_FARM, (80, 144, 96, 160), (10, 4)),
    # Place des jeux de Windleaf : banc de spectateurs (avec dossier)
    "spectator_bench": (Path("assets/pixel_crawler/Environment/Structures/Buildings/Props.png"), (84, 160, 142, 192), (54, 8)),
}

# Objets dessinés par nos soins (tools/make_placeholders.py).
OWN_PROPS = {
    "fountain": (Path("assets/placeholders/fountain.png"), (56, 22)),
    # Windleaf (tools/make_windleaf_placeholders.py)
    "treehouse": (Path("assets/placeholders/treehouse.png"), (20, 10)),
    "archery_target": (Path("assets/placeholders/archery_target.png"), (18, 6)),
    "canopy": (Path("assets/placeholders/canopy.png"), (52, 8)),
    "banner_green": (Path("assets/placeholders/banner_green.png"), (6, 4)),
    # Village de Windleaf (tools/make_windleaf_village_placeholders.py)
    "market_stall_blue": (Path("assets/placeholders/market_stall_blue.png"), (44, 10)),
    "market_stall_red": (Path("assets/placeholders/market_stall_red.png"), (44, 10)),
    "judge_stand": (Path("assets/placeholders/judge_stand.png"), (74, 12)),
    "shooting_line": (Path("assets/placeholders/shooting_line.png"), None),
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
    "mega_tree": ("wind_sway", {"target": 0, "strength": 0.08, "speed": 0.6, "wave_size": 0.2}),
    "light_balls_tree": ("wind_sway", {"target": 0, "strength": 0.1, "speed": 0.9, "wave_size": 0.25}),
    "luminous_tree": ("wind_sway", {"target": 0, "strength": 0.1, "speed": 1.0, "wave_size": 0.25}),
    "willow": ("wind_sway", {"target": 0, "strength": 0.12, "speed": 0.8, "wave_size": 0.3}),
    "apple_tree": ("wind_sway", {"target": 0, "strength": 0.1, "speed": 1.0, "wave_size": 0.25}),
    "big_tree_round": ("wind_sway", {"target": 0, "strength": 0.08, "speed": 0.8, "wave_size": 0.25}),
    "big_tree_dense": ("wind_sway", {"target": 0, "strength": 0.08, "speed": 0.9, "wave_size": 0.25}),
    "fern": ("wind_sway", {"target": 0, "strength": 0.12, "speed": 1.6, "wave_size": 0.35}),
    "bush_blue_flowers": ("wind_sway", {"target": 0, "strength": 0.1, "speed": 1.6, "wave_size": 0.35}),
    "bush_pink_flowers": ("wind_sway", {"target": 0, "strength": 0.1, "speed": 1.7, "wave_size": 0.35}),
    "bush_red_flowers": ("wind_sway", {"target": 0, "strength": 0.1, "speed": 1.5, "wave_size": 0.35}),
    "curved_tree": ("wind_sway", {"target": 0, "strength": 0.08, "speed": 0.7, "wave_size": 0.25}),
    "curved_tree_small": ("wind_sway", {"target": 0, "strength": 0.08, "speed": 0.8, "wave_size": 0.25}),
    "forest_pines": ("wind_sway", {"target": 0, "strength": 0.12, "speed": 0.9, "wave_size": 0.25}),
    "forest_oaks": ("wind_sway", {"target": 0, "strength": 0.12, "speed": 0.8, "wave_size": 0.25}),
}


def write_scene(name, texture_path, size, collision, region=None, offset=None):
    # region : (x0, y0, x1, y1), la partie de l'image à montrer (None = toute l'image).
    # offset : décalage de l'image par rapport à l'origine (None = image centrée, posée sur l'origine).
    # collision : (largeur, hauteur) à la base, ou None (pas de collision : on marche dessus).
    w, h = size
    cw, ch = collision if collision else (0, 0)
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
    ox, oy = offset if offset else (-(w // 2), -h)
    shape_resource = f'''
[sub_resource type="RectangleShape2D" id="RectangleShape2D_base"]
size = Vector2({cw}, {ch})
''' if collision else ""
    shape_node = f'''
[node name="CollisionShape2D" type="CollisionShape2D" parent="."]
position = Vector2(0, {-(ch // 2)})
shape = SubResource("RectangleShape2D_base")
''' if collision else ""
    region_lines = ""
    if region:
        x0, y0, x1, y1 = region
        region_lines = f"region_enabled = true\nregion_rect = Rect2({x0}, {y0}, {x1 - x0}, {y1 - y0})\n"
    scene = f'''[gd_scene format=3]

[ext_resource type="Texture2D" path="res://{texture_path.as_posix()}" id="1_texture"]{extra_resources}
{shape_resource}{shader_material}
[node name="{pascal(name)}" type="StaticBody2D"]

[node name="Sprite2D" type="Sprite2D" parent="."]
{material_line}texture = ExtResource("1_texture")
centered = false
offset = Vector2({ox}, {oy})
{region_lines}{shape_node}{extra_nodes}'''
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
    for name, (path, region, collision) in CRAFTPIX_PROPS.items():
        image = Image.open(path).convert("RGBA")
        if region:
            image = image.crop(region)
        # Partie visible : l'objet est centré dessus et posé sur son bas.
        x0, y0, x1, y1 = image.getbbox()
        offset = (-((x0 + x1) // 2), -y1)
        write_scene(name, path, image.size, collision, region, offset)


if __name__ == "__main__":
    main()
