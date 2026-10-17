# Convertit une planche de personnage (générée sur fond magenta) au format du jeu.
#
# Utilisation (depuis le dossier du projet) :
#   python tools/convert_sheet.py <planche_source.png> <sortie.png> [hauteur] [--inverser]
# Exemple :
#   python tools/convert_sheet.py assets/characters/sources/sol/sol_walk1.png assets/characters/sol_walk_40x48.png 36
#
# Planche source attendue : fond magenta uni (#FF00FF), personnages sur une grille régulière.
#   - Marche : 4 lignes (face, dos, gauche, droite) x 4 images.
#   - Attente : 1 ligne de 4 poses (face, dos, gauche, droite).
# Sortie : cases de 40 x 48 px, lignes dans l'ordre du jeu (gauche, droite, haut, bas).
#   - Marche : 4 colonnes x 4 lignes. Attente : 1 colonne x 4 lignes.
# Hauteur : taille du personnage en pixels dans le jeu (36 pour les jumeaux, par défaut).
# --inverser : à ajouter si, sur la planche, la ligne "gauche" et la ligne "droite" sont échangées.
# Planche de marche carrée dont les rangées se touchent : elle est découpée en 4 bandes égales.
#
# Ce que fait le programme pour chaque personnage de la planche :
#   1. retire le fond magenta (et les bords teintés de magenta) ;
#   2. réduit le personnage (même échelle pour toute la planche) ;
#   3. rend les bords nets (chaque pixel est soit plein, soit transparent) ;
#   4. pose les pieds sur la ligne 41 de la case et centre la tête horizontalement.
import sys

import numpy as np
from PIL import Image

CELL_W, CELL_H = 40, 48
FEET_Y = 41  # dernière ligne des pieds dans la case (même réglage que player.tscn)
# Ligne de la planche source -> ligne dans le jeu : face -> bas, dos -> haut, gauche, droite.
SRC_TO_DST_ROW = {0: 3, 1: 2, 2: 0, 3: 1}


def segments(flags, min_len=20, min_gap=15):
    # Repère les bandes "pleines" (où il y a un personnage) le long d'un axe.
    segs, start = [], None
    for i, flag in enumerate(flags):
        if flag and start is None:
            start = i
        if not flag and start is not None:
            segs.append([start, i - 1])
            start = None
    if start is not None:
        segs.append([start, len(flags) - 1])
    merged = []
    for seg in segs:
        if merged and seg[0] - merged[-1][1] <= min_gap:
            merged[-1][1] = seg[1]
        else:
            merged.append(seg)
    return [s for s in merged if s[1] - s[0] >= min_len]


def remove_magenta(path):
    # Renvoie l'image avec le fond magenta rendu transparent, et le masque du personnage.
    rgb = np.asarray(Image.open(path).convert("RGB")).astype(int)
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    background = (r > 170) & (b > 170) & (g < 110)
    pink_edge = (~background) & (r - g > 90) & (b - g > 90)
    character = ~(background | pink_edge)
    rgba = np.dstack([rgb, np.where(character, 255, 0)]).astype(np.uint8)
    return Image.fromarray(rgba, "RGBA"), character


def convert(src, dst, target_height=36, swap_left_right=False):
    img, mask = remove_magenta(src)
    cols = segments(mask.sum(0) > 2)
    rows = segments(mask.sum(1) > 2)
    # Planche de marche carrée dont les rangées se touchent presque (on n'en trouve pas 4) :
    # on la découpe en 4 bandes égales (chaque personnage est ensuite recadré au plus juste).
    # Une planche carrée avec UNE seule ligne de personnages est une planche d'attente : pas de bandes.
    height, width = mask.shape
    equal_bands = len(rows) not in (1, 4) and abs(height - width) < width * 0.1
    if equal_bands:
        rows = [(i * height // 4, (i + 1) * height // 4 - 1) for i in range(4)]
    if len(cols) != 4 or len(rows) not in (1, 4):
        sys.exit(f"Grille non reconnue dans {src} : {len(cols)} colonnes, {len(rows)} lignes")

    crops = {}
    for r, (y0, y1) in enumerate(rows):
        for c, (x0, x1) in enumerate(cols):
            cell = img.crop((x0, y0, x1 + 1, y1 + 1))
            if equal_bands:
                # Bandes égales : un morceau du personnage voisin (chapeau, pieds) peut dépasser dans la case.
                # On ne garde que la plus grande bande verticale pleine : le personnage de la case.
                filled = np.asarray(cell.getchannel("A")).sum(1) > 0
                top, bottom = max(segments(filled, min_len=1, min_gap=2), key=lambda seg: seg[1] - seg[0])
                cell = cell.crop((0, top, cell.width, bottom + 1))
                y0 += top
            box = cell.getchannel("A").getbbox()
            crops[(r, c)] = img.crop((x0 + box[0], y0 + box[1], x0 + box[2], y0 + box[3]))

    scale = target_height / max(crop.height for crop in crops.values())
    is_idle = len(rows) == 1
    out = Image.new("RGBA", (CELL_W * (1 if is_idle else 4), CELL_H * 4), (0, 0, 0, 0))
    for (r, c), crop in crops.items():
        w, h = max(1, round(crop.width * scale)), max(1, round(crop.height * scale))
        small = crop.resize((w, h), Image.Resampling.BOX)
        alpha = small.getchannel("A").point(lambda v: 255 if v >= 128 else 0)
        small.putalpha(alpha)
        # Centre de la tête (quart haut du personnage), pour qu'il ne "tremble" pas d'une image à l'autre.
        px = alpha.load()
        xs = [x for y in range(max(1, h // 4)) for x in range(w) if px[x, y]]
        head_x = (min(xs) + max(xs)) / 2 if xs else w / 2
        left = min(max(round(CELL_W / 2 - head_x), 0), CELL_W - w)
        top = FEET_Y + 1 - h
        direction = c if is_idle else r
        # Planche dont la gauche et la droite sont dans l'autre ordre (option --inverser) : on les échange.
        if swap_left_right and direction in (2, 3):
            direction = 5 - direction
        column = 0 if is_idle else c
        out.alpha_composite(small, (column * CELL_W + left, SRC_TO_DST_ROW[direction] * CELL_H + top))
    out.save(dst)
    print(f"Créé : {dst} (personnage de {target_height} px)")


if __name__ == "__main__":
    args = [a for a in sys.argv[1:] if a != "--inverser"]
    if len(args) not in (2, 3):
        sys.exit("Utilisation : python tools/convert_sheet.py <source.png> <sortie.png> [hauteur] [--inverser]")
    convert(args[0], args[1], int(args[2]) if len(args) == 3 else 36, "--inverser" in sys.argv)
