# Transforme un plan dessiné en lettres (tools/layouts/*.txt) en carte Godot (.tscn).
#
# Utilisation (depuis le dossier du projet) :
#   python tools/build_map.py tools/layouts/fresco_hall.txt scenes/maps/fresco_hall.tscn
#
# ATTENTION : le fichier .tscn est entièrement réécrit à chaque fois.
# Si vous avez retouché la carte à la main dans Godot, ces retouches seront perdues.
#
# Dans le plan, chaque lettre est une case de 16 x 16 pixels :
#   #  mur (bloque le joueur)           .  sol
#   F  fresque (bloque le joueur)       S  escalier
#   R  tapis rouge                      (espace) rien
# Les lignes qui commencent par ";" sont des réglages, par exemple :
#   ;start=20,21   case où le joueur apparaît (colonne, ligne, en partant de 0)
import base64
import struct
import sys
from pathlib import Path

TILE = 16

# Numéros des sources dans scenes/maps/castle_tileset.tres
SOURCE_FLOOR = 0         # Tileset_Road.png du pack
SOURCE_PLACEHOLDERS = 1  # assets/placeholders/castle_placeholders.png

# Les tuiles de sol "pleines" du pack, utilisées en alternance pour un sol moins répétitif.
FLOOR_VARIANTS = [(0, 8), (1, 8), (2, 8), (0, 9), (1, 9), (2, 9)]

# Lettre -> (calque, source, position de la tuile dans l'image). None = tuile de sol variée.
LEGEND = {
    "#": ("Walls", SOURCE_PLACEHOLDERS, (0, 0)),
    "F": ("Walls", SOURCE_PLACEHOLDERS, (3, 0)),
    "S": ("Floor", SOURCE_PLACEHOLDERS, (1, 0)),
    "R": ("Floor", SOURCE_PLACEHOLDERS, (2, 0)),
    ".": ("Floor", SOURCE_FLOOR, None),
}
LAYERS = ["Floor", "Walls"]


def read_layout(path):
    settings, rows = {}, []
    for line in Path(path).read_text(encoding="utf-8").splitlines():
        if line.startswith(";"):
            key, _, value = line[1:].partition("=")
            settings[key.strip()] = value.strip()
        elif line.strip() or rows:
            rows.append(line)
    while rows and not rows[-1].strip():
        rows.pop()
    return settings, rows


def encode_cells(cells):
    # Format interne de Godot pour TileMapLayer : 2 octets de version (0),
    # puis 12 octets par case : x, y, source, atlas x, atlas y, variante.
    data = bytearray(struct.pack("<H", 0))
    for x, y, source, (ax, ay) in cells:
        data += struct.pack("<hhHHHH", x, y, source, ax, ay, 0)
    return base64.b64encode(bytes(data)).decode("ascii")


def build(layout_path, out_path):
    settings, rows = read_layout(layout_path)
    cells = {name: [] for name in LAYERS}
    for y, row in enumerate(rows):
        for x, char in enumerate(row):
            if char == " ":
                continue
            if char not in LEGEND:
                sys.exit(f"Lettre inconnue {char!r} ligne {y + 1}, colonne {x + 1}")
            layer, source, atlas = LEGEND[char]
            if atlas is None:
                atlas = FLOOR_VARIANTS[(x * 7 + y * 13) % len(FLOOR_VARIANTS)]
            cells[layer].append((x, y, source, atlas))

    start_x, start_y = (int(v) for v in settings.get("start", "1,1").split(","))
    # Le point d'origine du joueur est à ses pieds : on le place en bas du centre de la case.
    player_pos = (start_x * TILE + TILE // 2, start_y * TILE + TILE - 4)

    name = "".join(part.capitalize() for part in Path(out_path).stem.split("_"))
    lines = [
        "[gd_scene format=3]",
        "",
        '[ext_resource type="TileSet" path="res://scenes/maps/castle_tileset.tres" id="1_tileset"]',
        '[ext_resource type="PackedScene" path="res://scenes/characters/player.tscn" id="2_player"]',
        "",
        f'[node name="{name}" type="Node2D"]',
        "y_sort_enabled = true",
    ]
    for layer in LAYERS:
        lines += [
            "",
            f'[node name="{layer}" type="TileMapLayer" parent="."]',
            f'tile_map_data = PackedByteArray("{encode_cells(cells[layer])}")',
            'tile_set = ExtResource("1_tileset")',
        ]
    lines += [
        "",
        '[node name="Player" parent="." instance=ExtResource("2_player")]',
        f"position = Vector2({player_pos[0]}, {player_pos[1]})",
        "",
    ]
    Path(out_path).write_text("\n".join(lines), encoding="utf-8", newline="\n")
    size = f"{max(len(r) for r in rows)} x {len(rows)} cases"
    print(f"Carte créée : {out_path} ({size})")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit("Utilisation : python tools/build_map.py <plan.txt> <carte.tscn>")
    build(sys.argv[1], sys.argv[2])
