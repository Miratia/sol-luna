# Transforme un plan dessiné en lettres (tools/layouts/*.txt) en carte Godot (.tscn).
#
# Utilisation (depuis le dossier du projet) :
#   python tools/build_map.py tools/layouts/fresco_hall.txt scenes/maps/fresco_hall.tscn
#
# ATTENTION : le fichier .tscn est entièrement réécrit à chaque fois.
# Si vous avez retouché la carte à la main dans Godot, ces retouches seront perdues.
#
# Dans le plan, chaque lettre est une case de 16 x 16 pixels :
#   #  mur (bloque le joueur)           .  sol en terre battue (chemin)
#   F  fresque (bloque le joueur)       g  herbe
#   Z  muraille du royaume (bloque)     x  barrière invisible (bloque)
#   S  escalier                         R  tapis rouge
#   (espace) rien
# Objets (posés sur le sol qui les entoure, la base de l'objet en bas de la case) :
#   T table      b banc        o tonneau     c caisse      C grande caisse
#   p plante     L lampadaire  N bannière    X cheminée    k sac        u panier
#   B grande bibliothèque   n petite bibliothèque   E étagère vide   W longue table   s tabouret
#   K petit meuble   M commode   f plante en pot   P étagère à pots   O four   Q fourneau   w établi
#   1 2 3 4 maisons (petite, large, grande, violette)   V puits   U fontaine   G panneau
#   t arbre rond   r grand arbre   v buisson   j petit buisson
# Fleurs animées (on marche dessus, posées sur le sol qui les entoure) :
#   e massif de fleurs rouges   y massif de fleurs blanches   (2 x 2 cases : la lettre est la case
#                               en haut à gauche, les 3 autres cases restent en "g")
#   i fleur rouge   q fleur blanche   (1 case)
#   A portail de la muraille (5 cases de large, on passe entre les piliers)
#   Y trône      D grande porte (4 cases de large, la lettre sur la 2e case ; sans collision : ajouter une ligne ;door=)
#   H fresque de la légende (10 x 3 cases ; la lettre sur la 5e case de la rangée du bas, les autres en "F")
#   J barrière de musée (8 cases de large ; la lettre sur la 4e case)
# Windleaf (village elfique) :
#   a tente (camp du Raid)   h bosquet de pins (4 cases de large)   l bosquet de feuillus (4 cases)
#   z souche   d rocher   7 drapeau vert   5 maison dans l'arbre (provisoire)
#   6 cible de tir   8 auvent des spectateurs   9 bannière verte (provisoires)
# Packs CraftPix (toutes les lettres sont prises : ce sont des symboles) :
#   & méga-arbre (16 cases de large, la base sur la lettre)   % arbre à boules de lumière   * petit arbre lumineux
#   $ saule   + champignons blancs et rouges   ( buisson à fleurs bleues   ) à fleurs roses   [ à fleurs rouges
#   " fougère   ' petite fougère (on marche dessus, comme les champignons)
#   { râtelier d'armes   } autre râtelier   = étagère de vivres   @ pile de caisses et tonneaux   ~ sacs   0 grand tonneau
#   ! entrée de grotte   ? gros rochers   < rocher moyen   > petit rocher   - champignons noirs   ^ champignons orange
#   / arbre tordu   \ petit arbre tordu   | arbre blanc   _ arbre brûlé
#   ` arche de la fête (provisoire, 5 cases de large, la lettre sur la case du milieu ; on passe sous l'arche)
#   I portail du village (provisoire, 5 cases de large, la lettre sur la case du milieu ; on passe entre les poteaux)
#   m carte du royaume accrochée au mur (la lettre sur la case de sol juste sous le mur ; on la regarde
#     avec la touche d'action, voir scripts/wall_map.gd)
# Les lignes qui commencent par ";" sont des réglages (cases comptées en partant de 0) :
#   ;start=20,21                    case où le joueur apparaît au lancement de la carte
#   ;floor_b=bricks_yellow / ;floor_c=medallion_green : sols des lettres "," et ":" (une carte peut
#                                   donc avoir trois sols différents, par exemple une pièce par sol)
#   ;floor=tiles                    sol utilisé pour la lettre "." (road par défaut : terre battue) ;
#                                   voir FLOOR_PATTERNS (tiles, medallion, motif, bricks_yellow...)
#   ;spawn=FromHall,14,4,down       point d'arrivée : nom, colonne, ligne, direction regardée
#   ;door=13,0,4,1,fresco_hall,FromCourtyard
#        porte : colonne, ligne, largeur, hauteur (en cases), carte de destination
#        (nom du fichier dans scenes/maps/, sans .tscn), point d'arrivée dans cette carte
#   ;npc=Baker,12,10,auberon,ch1_courtyard_baker,bubble,down,36
#        PNJ : nom du nœud (en minuscules, c'est aussi son identifiant dans dialogues/characters.json), colonne, ligne, animations (scenes/characters/<nom>_frames.tres),
#        dialogue (dialogues/<id>.json), mode (conversation ou bubble), direction, hauteur en pixels.
#        Dialogue "-" : personnage de décor (ex. un garde à son poste), on ne peut pas lui parler.
#        Réglages facultatifs à la fin : wander=4 (il se promène dans un rayon de 4 cases autour de sa place),
#        show_if=<drapeaux qui doivent être vrais, séparés par "+">, hide_if=<drapeau qui le fait partir>.
#   ;cutscene=ch1_fresco             scène scriptée (scripts/cutscenes/<nom>.gd), lancée si besoin à l'arrivée
#   ;ambient=#a89c90                 ambiance : couleur qui teinte toute la carte (nœud CanvasModulate).
#                                   Plus elle est sombre, plus les lumières (lampadaires...) ressortent.
#   ;fog=#c7d1d6,0.72               brume épaisse et uniforme sur toute la carte (couleur, opacité), plus claire
#                                   autour des jumeaux (scripts/forest_fog.gd)
#   ;night=windleaf_night,#3c4670   la nuit : quand ce drapeau est vrai, l'ambiance prend cette couleur
#                                   (avec un fondu au noir si ça change pendant le jeu ; voir scripts/day_night.gd)
#   ;valor_gate=24,8,2,1,ch1_archivist_books
#        passage fermé par la jauge de valeur : colonne, ligne, largeur, hauteur (en cases), quête à laquelle
#        il mène. Le passage s'ouvre quand le joueur a le "required_valor" de cette quête (quests.json).
#   ;quest_gate=18,23,4,1,ch1_kingdom_map
#        passage fermé tant qu'une quête est en cours (ex. le tutoriel de la carte) : colonne, ligne, largeur,
#        hauteur (en cases), quête à terminer d'abord. Message : le "gate_notice" de la quête (quests.json).
#   ;search=20,2,archives_1,ch1_archives_search,ch1_archivist_books,ch1_archives_intro_done
#        endroit à fouiller (scenes/props/search_spot.tscn) : colonne, ligne, identifiant unique, dialogue joué,
#        quête qui doit être en cours, drapeau qui doit être vrai (facultatif ; plusieurs : séparés par "+"),
#        puis prompt=take (facultatif) : mot affiché à côté (search par défaut, take, place, hang ; voir quests.json)
#        et zone=4x3 (facultatif) : zone plus grande, en cases, centrée sur la case (ex. tout autour d'une table)
#   ;particles=leaves               particules d'ambiance sur toute la carte : leaves (feuilles qui tombent)
#                                   ou motes (poussière qui flotte) ; voir scripts/ambient_particles.gd
#   ;object=13,6,bread_basket,lift=10,hide_if=has_bread_basket
#        objet de quête (scenes/props/quest_object.tscn) : colonne, ligne, image (assets/placeholders/<image>.png ;
#        avec un « / », ailleurs dans assets/ : ex. ui/items/kingdom_map -> assets/ui/items/kingdom_map.png),
#        (pour un objet posé sur un meuble : la case du meuble, et lift = hauteur du dessus du meuble ; l'objet
#        est rangé juste devant le meuble, le joueur passe donc bien devant ou derrière les deux ensemble),
#        puis des réglages facultatifs : lift=<pixels au-dessus du sol, ex. sur une table>, solid=<largeur>x<hauteur>
#        (collision à la base), show_if=<drapeaux qui doivent être vrais, séparés par "+">, hide_if=<drapeau qui le cache>
#   ;floor=cobble                   "." en pavés clairs (pack CraftPix « Main Characters Home »)
#   ;garden                         tout ce qui suit est une 2e grille (« jardin », mais aussi du décor
#                                   d'intérieur), de la même taille que le plan, posée par-dessus (voir GARDEN_PROPS) :
#        h  haie taillée (bloque le joueur ; les haies voisines se raccordent, avec des bords feuillus)
#        r  massif : rempli de buis et de fleurs (rouges, quelques roses), entouré d'une bordure en pierre ;
#           le buis reste à l'intérieur de la bordure (bloque le joueur)
#        o  petite topiaire (buis rond)   O  grande topiaire   a  pommier   P  pergola (provisoire, 3 cases de large)
#        1  fleurs roses   2  fleurs jaunes   3  fleurs orange   4  fleurs rouges (on marche dessus)
#        Cuisine (pack « Pixel Crawler ») : C grande cheminée à hotte (4 cases de large)   F four à pain (3 cases)
#        S fourneau double   R grande cuisinière (3 cases)   E plan de travail avec évier (6 cases)
#        V vaisselier (4 cases)   T table de travail (4 cases)   b petit tonneau
#        Forge (pack « Pixel Crawler ») : k four de forge animé, avec son soufflet à droite (5 cases)
#        A enclume, établi et baquet (4 cases)   w établi garni d'outils (4 cases)
#        Village de Windleaf : # palissade (les pieux voisins se raccordent ; bloque le joueur)
#        ~ eau (ruisseau ; bloque le joueur ; berges posées tout autour)   = eau sous un pont (on y marche)
#        Y pont de bois (4 cases de large, la lettre sur la 2e case, juste au-dessus de l'eau)
#        q feu de camp animé   M étal du marché (auvent bleu)   N étal (auvent rouge)
#        v légumes du potager (carottes, betteraves, choux... selon la case)
#        Place des jeux : J estrade du juge (5 cases)   L ligne de tir (6 cases)   B banc de spectateurs (4 cases)
#        Grande forêt : G grand arbre rond   D grand arbre touffu   l tronc couché   s grosse souche
#        m gros rocher   p buisson sombre
#        .  rien (on garde ce qu'il y a dans le plan)
# Il peut y avoir plusieurs lignes ;spawn, ;door, ;npc, ;cutscene, ;valor_gate, ;quest_gate, ;search, ;object et ;particles.
import base64
import struct
import sys
from pathlib import Path

TILE = 16

# Numéros des sources dans scenes/maps/castle_tileset.tres
SOURCE_FLOOR = 0         # Tileset_Road.png du pack
SOURCE_PLACEHOLDERS = 1  # assets/placeholders/castle_placeholders.png
SOURCE_GRASS = 2         # Tileset_Ground.png du pack
SOURCE_INTERIOR = 3      # assets/tiles_ninja/interior_floor.png (Ninja Adventure, CC0)
SOURCE_WALLS = 4         # assets/placeholders/castle_walls.png (16 versions de mur, voir make_placeholders.py)
SOURCE_FLOWERS_RED = 5   # Flowers_Red.png du pack (tuiles animées, 8 images)
SOURCE_FLOWERS_WHITE = 6 # Flowers_White.png du pack
SOURCE_CARPET = 7        # assets/placeholders/carpet.png (16 versions du tapis à motifs, voir make_placeholders.py)
SOURCE_HOME = 8          # exterior.png du pack CraftPix « Main Characters Home » (pavés clairs)

# Les tuiles "pleines" du pack, utilisées en alternance pour un sol moins répétitif.
FLOOR_VARIANTS = [(0, 8), (1, 8), (2, 8), (0, 9), (1, 9), (2, 9)]
GRASS_VARIANTS = [(x, y) for y in (8, 9) for x in range(6)]

# Sols d'intérieur de Ninja Adventure : des panneaux de plusieurs tuiles, répétés sur toute la carte.
# Nom : (colonne, ligne, largeur, hauteur) du panneau dans interior_floor.png.
FLOOR_PATTERNS = {
    "tiles": (11, 0, 3, 3),            # carreaux beiges (hall de la fresque)
    "medallion": (15, 0, 4, 4),        # grands médaillons beiges (salle du trône)
    "motif": (20, 2, 2, 2),            # petits motifs beiges (couloirs)
    "bricks_yellow": (0, 12, 3, 4),    # briques jaunes (cuisine)
    "bricks_dark": (11, 12, 3, 4),     # briques sombres
    "medallion_green": (15, 6, 4, 4),  # médaillons verts (archives)
}
# Sols faits de tuiles pleines d'un pack, choisies en alternance (même usage que ;floor=).
FLOOR_VARIANT_SETS = {
    "cobble": (SOURCE_HOME, [(4, 10), (5, 10), (6, 10), (7, 10), (9, 12), (10, 12), (11, 12), (2, 11)]),
}

# Grille « jardin » (ligne ;garden) : objets posés par-dessus le plan.
GARDEN_PROPS = {
    "o": "topiary", "O": "topiary_big", "a": "apple_tree", "P": "pergola",
    "1": "flowers_pink", "2": "flowers_yellow", "3": "flowers_orange", "4": "flowers_red",
    "C": "kitchen_hood", "F": "brick_oven", "S": "stove_double", "R": "kitchen_range", "E": "kitchen_counter",
    "V": "plate_cabinet", "T": "work_table", "b": "barrel_small",
    "k": "forge_furnace", "A": "anvil_station", "w": "forge_workbench",
    "Y": "wooden_bridge", "q": "campfire", "M": "market_stall_blue", "N": "market_stall_red",
    "J": "judge_stand", "L": "shooting_line", "B": "spectator_bench",
    "G": "big_tree_round", "D": "big_tree_dense", "l": "fallen_log", "s": "stump_big", "m": "mossy_rock",
    "p": "dark_bush",
}
# Haies : dessinées avec des tuiles de 8 px (scenes/maps/garden_tileset.tres, image du pack « Home »).
# Chaque case de haie est pleine de feuillage, et déborde de 8 px sur les cases voisines (bords feuillus) :
# on calcule donc les haies sur une grille de quarts de case (8 px). Positions dans l'image, en quarts :
HEDGE_BODY = (3, 29)               # feuillage plein : 4 x 4 quarts à partir de là
HEDGE_TOP, HEDGE_BOTTOM = 28, 33   # rangées des bords du haut et du bas
HEDGE_LEFT, HEDGE_RIGHT = 2, 7     # colonnes des bords de gauche et de droite
HEDGE_HOLE = (10, 30)              # coins intérieurs : le quart en bas à droite du « trou » de la planche
# Bordure en pierre des massifs (assets/placeholders/stone_curb.png, source 1 de garden_tileset.tres) :
# un morceau de 8 px par combinaison de voisins (haut = 1, droite = 2, bas = 4, gauche = 8).
SOURCE_CURB = 1
# Berges du ruisseau (assets/placeholders/water_bank.png, source 2 de garden_tileset.tres), même rangement.
SOURCE_BANK = 2
# Palissade (assets/placeholders/palisade.png) et eau animée (pack « Pixel Crawler ») : sources 10 et 11
# de castle_tileset.tres.
SOURCE_PALISADE = 10
SOURCE_WATER = 11
WATER_TILE = (5, 2)
CROPS = ["crop_carrot", "crop_beet", "crop_cabbage", "crop_lettuce", "crop_cauliflower"]

# Lettres qui comptent comme "mur" pour raccorder les murs entre eux.
WALL_LETTERS = "#F"

# Lettre -> (calque, source, tuile). La tuile est une position dans l'image,
# ou une liste de positions parmi lesquelles on choisit (sol varié).
LEGEND = {
    "#": ("Walls", SOURCE_PLACEHOLDERS, (0, 0)),
    "F": ("Walls", SOURCE_PLACEHOLDERS, (3, 0)),
    "Z": ("Walls", SOURCE_PLACEHOLDERS, (8, 0)),   # muraille (la bonne pièce est choisie plus bas)
    "x": ("Walls", SOURCE_PLACEHOLDERS, (6, 0)),   # barrière invisible
    "S": ("Floor", SOURCE_PLACEHOLDERS, (1, 0)),
    "R": ("Floor", SOURCE_PLACEHOLDERS, (2, 0)),
    ".": ("Floor", SOURCE_FLOOR, FLOOR_VARIANTS),
    ",": ("Floor", SOURCE_FLOOR, FLOOR_VARIANTS),
    ":": ("Floor", SOURCE_FLOOR, FLOOR_VARIANTS),
    "g": ("Floor", SOURCE_GRASS, GRASS_VARIANTS),
}
# Sols sur lesquels un objet peut être posé (on reprend celui qui l'entoure).
GROUND_LETTERS = ".gR,:"
# Calques, du dessous vers le dessus : sol, décor posé sur le sol (fleurs), murs.
LAYERS = ["Floor", "Decor", "Walls"]

# Fleurs : lettre -> (source, tuiles à poser : (décalage x, décalage y, tuile dans l'image)).
FLOWERS = {
    "e": (SOURCE_FLOWERS_RED, [(0, 0, (0, 0)), (1, 0, (1, 0)), (0, 1, (0, 1)), (1, 1, (1, 1))]),
    "y": (SOURCE_FLOWERS_WHITE, [(0, 0, (0, 0)), (1, 0, (1, 0)), (0, 1, (0, 1)), (1, 1, (1, 1))]),
    "i": (SOURCE_FLOWERS_RED, [(0, 0, (5, 0))]),
    "q": (SOURCE_FLOWERS_WHITE, [(0, 0, (5, 0))]),
}

# Tuiles d'escalier avec rampe (collision fine sur le côté), dans castle_placeholders.png
STAIRS_LEFT_RAIL = (4, 0)
STAIRS_RIGHT_RAIL = (5, 0)

# Lettre -> scène de l'objet (dans scenes/props/). Une tuile de sol est posée dessous.
PROPS = {
    "T": "table", "b": "bench", "o": "barrel", "c": "crate", "C": "crate_large",
    "p": "plant", "L": "lamp_post", "N": "banner", "X": "fireplace", "k": "sack", "u": "basket",
    "Y": "throne", "D": "big_door",
    "B": "bookshelf_wide", "n": "bookshelf_narrow", "E": "shelf_empty", "W": "long_table", "s": "stool",
    "K": "cabinet", "M": "dresser", "f": "potted_plant", "P": "shelf_pots", "O": "oven",
    "Q": "kiln", "w": "workbench",
    "1": "house_small", "2": "house_wide", "3": "house_big", "4": "house_purple", "V": "well",
    "A": "city_gate",
    "t": "tree_round", "r": "tree_tall", "v": "bush", "j": "bush_small", "G": "sign", "U": "fountain",
    "H": "fresco", "J": "museum_rope", "m": "wall_map",
    "a": "tent", "h": "forest_pines", "l": "forest_oaks", "z": "stump", "d": "rock_brown",
    "I": "elf_gate", "5": "treehouse", "7": "flag_green",
    "6": "archery_target", "8": "canopy", "9": "banner_green",
    # Packs CraftPix (forêt magique, buissons, objets de donjon)
    "&": "mega_tree", "%": "light_balls_tree", "*": "luminous_tree", "$": "willow", "+": "mushroom_white_red",
    "(": "bush_blue_flowers", ")": "bush_pink_flowers", "[": "bush_red_flowers", '"': "fern", "'": "fern_small",
    "{": "weapon_rack", "}": "weapon_rack_2", "=": "supply_shelf", "@": "supply_pile", "~": "sacks", "0": "big_barrel",
    "!": "cave_entrance", "?": "rock_big", "<": "rock_medium", ">": "rock_small", "-": "mushrooms_black",
    "^": "mushrooms_orange", "/": "curved_tree", "\\": "curved_tree_small", "|": "white_tree", "_": "burned_tree",
    "`": "festival_arch",
}


def read_layout(path):
    settings, rows = {"spawn": [], "door": [], "npc": [], "cutscene": [], "particles": [], "valor_gate": [], "quest_gate": [], "search": [], "object": []}, []
    garden = None  # grille jardin (après la ligne ;garden)
    for line in Path(path).read_text(encoding="utf-8").splitlines():
        # L'éditeur de texte de Godot remplace 4 espaces par une tabulation : on les remet.
        line = line.expandtabs(4)
        if line.strip() == ";garden":
            garden = []
            continue
        if garden is not None:
            if line.strip():
                garden.append(line)
            continue
        if line.startswith(";"):
            key, _, value = line[1:].partition("=")
            key, value = key.strip(), value.strip()
            if key in ("spawn", "door", "npc", "cutscene", "particles", "valor_gate", "quest_gate", "search", "object"):
                settings[key].append([v.strip() for v in value.split(",")])
            else:
                settings[key] = value
        elif line.strip() or rows:
            rows.append(line)
    while rows and not rows[-1].strip():
        rows.pop()
    settings["garden"] = garden or []
    return settings, rows


def ground_around(rows, x, y):
    # Le sol le plus fréquent parmi les 4 cases voisines (chemin par défaut).
    counts = {}
    for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
        if 0 <= ny < len(rows) and 0 <= nx < len(rows[ny]) and rows[ny][nx] in GROUND_LETTERS:
            counts[rows[ny][nx]] = counts.get(rows[ny][nx], 0) + 1
    return max(counts, key=counts.get) if counts else "."


def encode_cells(cells):
    # Format interne de Godot pour TileMapLayer : 2 octets de version (0),
    # puis 12 octets par case : x, y, source, atlas x, atlas y, variante.
    data = bytearray(struct.pack("<H", 0))
    for x, y, source, (ax, ay) in cells:
        data += struct.pack("<hhHHHH", x, y, source, ax, ay, 0)
    return base64.b64encode(bytes(data)).decode("ascii")


def hedge_tiles(hedge_cells, grow=True):
    # Haies : chaque case de haie = 2 x 2 quarts de feuillage, plus un quart de bordure tout autour.
    # grow=False : pas de bordure en plus, le feuillage reste dans ses cases (buis des massifs, dans la bordure en pierre).
    # Pour chaque quart, on choisit le morceau de la planche selon ses voisins (bord, coin, coin intérieur).
    body = {(2 * x + a, 2 * y + b) for x, y in hedge_cells for a in (0, 1) for b in (0, 1)}
    shape = {(qx + a, qy + b) for qx, qy in body for a in (-1, 0, 1) for b in (-1, 0, 1)} if grow else body
    tiles = []
    for qx, qy in sorted(shape):
        if qx < 0 or qy < 0:
            continue

        def has(dx, dy):
            return (qx + dx, qy + dy) in shape
        up, down, left, right = has(0, -1), has(0, 1), has(-1, 0), has(1, 0)
        # Feuillage plein : on varie avec la position, pour ne pas voir de répétition.
        fx, fy = HEDGE_BODY[0] + qx % 4, HEDGE_BODY[1] + qy % 4
        if not up and not left:
            atlas = (HEDGE_LEFT, HEDGE_TOP)
        elif not up and not right:
            atlas = (HEDGE_RIGHT, HEDGE_TOP)
        elif not down and not left:
            atlas = (HEDGE_LEFT, HEDGE_BOTTOM)
        elif not down and not right:
            atlas = (HEDGE_RIGHT, HEDGE_BOTTOM)
        elif not up:
            atlas = (fx, HEDGE_TOP)
        elif not down:
            atlas = (fx, HEDGE_BOTTOM)
        elif not left:
            atlas = (HEDGE_LEFT, fy)
        elif not right:
            atlas = (HEDGE_RIGHT, fy)
        elif not has(-1, -1):
            atlas = HEDGE_HOLE
        elif not has(1, -1):
            atlas = (HEDGE_HOLE[0] - 1, HEDGE_HOLE[1])
        elif not has(-1, 1):
            atlas = (HEDGE_HOLE[0], HEDGE_HOLE[1] - 1)
        elif not has(1, 1):
            atlas = (HEDGE_HOLE[0] - 1, HEDGE_HOLE[1] - 1)
        else:
            atlas = (fx, fy)
        tiles.append((qx, qy, 0, atlas))
    return tiles


def curb_tiles(bed_cells, source=None):
    # Bordure en pierre : une rangée de quarts (8 px) tout autour des massifs, sur le dallage.
    # (Même chose pour les berges du ruisseau, avec source=SOURCE_BANK.)
    inside = {(2 * x + a, 2 * y + b) for x, y in bed_cells for a in (0, 1) for b in (0, 1)}
    ring = {(qx + a, qy + b) for qx, qy in inside for a in (-1, 0, 1) for b in (-1, 0, 1)} - inside
    tiles = []
    for qx, qy in sorted(ring):
        mask = ((qx, qy - 1) in ring) * 1 + ((qx + 1, qy) in ring) * 2 + ((qx, qy + 1) in ring) * 4 + ((qx - 1, qy) in ring) * 8
        if qx >= 0 and qy >= 0:
            tiles.append((qx, qy, SOURCE_CURB if source is None else source, (mask % 4, mask // 4)))
    return tiles


def build(layout_path, out_path):
    settings, rows = read_layout(layout_path)
    # Sol de chaque lettre de sol : "." (;floor=), "," (;floor_b=) et ":" (;floor_c=).
    floors = {".": settings.get("floor", "road"), ",": settings.get("floor_b", "road"), ":": settings.get("floor_c", "road")}

    def is_wall(x, y):
        return 0 <= y < len(rows) and 0 <= x < len(rows[y]) and rows[y][x] in WALL_LETTERS

    def is_carpet(x, y):
        # Tapis, ou objet posé sur le tapis (le tapis continue sous l'objet, sans bordure).
        if not (0 <= y < len(rows) and 0 <= x < len(rows[y])):
            return False
        char = rows[y][x]
        if char in PROPS:
            char = ground_around(rows, x, y)
        return char == "R"

    cells = {name: [] for name in LAYERS}
    props = []  # (scène, x, y)
    for y, row in enumerate(rows):
        for x, char in enumerate(row):
            if char == " ":
                continue
            if char in PROPS:
                props.append((PROPS[char], x, y))
                char = ground_around(rows, x, y)
            if char in FLOWERS:
                source, tiles = FLOWERS[char]
                for dx, dy, atlas in tiles:
                    cells["Decor"].append((x + dx, y + dy, source, atlas))
                char = ground_around(rows, x, y)
            if char not in LEGEND:
                sys.exit(f"Lettre inconnue {char!r} ligne {y + 1}, colonne {x + 1}")
            layer, source, atlas = LEGEND[char]
            if char == "Z":
                # Muraille : créneaux en haut, base en bas, mur au milieu.
                above = y > 0 and x < len(rows[y - 1]) and rows[y - 1][x] == "Z"
                below = y + 1 < len(rows) and x < len(rows[y + 1]) and rows[y + 1][x] == "Z"
                atlas = (8, 0) if above and below else ((7, 0) if not above else (9, 0))
                # De l'herbe dessous : on la voit entre les créneaux.
                cells["Floor"].append((x, y, SOURCE_GRASS, GRASS_VARIANTS[(x * 7 + y * 13) % len(GRASS_VARIANTS)]))
            if char == "x":
                # Barrière invisible : on pose dessous le même sol que ses voisins (herbe ou chemin).
                under = ground_around(rows, x, y)
                _, under_source, under_atlas = LEGEND[under]
                if isinstance(under_atlas, list):
                    under_atlas = under_atlas[(x * 7 + y * 13) % len(under_atlas)]
                cells["Floor"].append((x, y, under_source, under_atlas))
            if char == "#":
                # Mur : on choisit la version qui se raccorde aux murs voisins (haut, droite, bas, gauche).
                mask = is_wall(x, y - 1) * 1 + is_wall(x + 1, y) * 2 + is_wall(x, y + 1) * 4 + is_wall(x - 1, y) * 8
                source, atlas = SOURCE_WALLS, (mask % 4, mask // 4)
            elif char == "R":
                # Tapis : on choisit la version dont la bordure dorée suit les bords libres du tapis.
                mask = is_carpet(x, y - 1) * 1 + is_carpet(x + 1, y) * 2 + is_carpet(x, y + 1) * 4 + is_carpet(x - 1, y) * 8
                source, atlas = SOURCE_CARPET, (mask % 4, mask // 4)
            elif char in floors and floors[char] in FLOOR_VARIANT_SETS:
                source, atlas = FLOOR_VARIANT_SETS[floors[char]]
            elif char in floors and floors[char] in FLOOR_PATTERNS:
                px, py, pw, ph = FLOOR_PATTERNS[floors[char]]
                source, atlas = SOURCE_INTERIOR, (px + x % pw, py + y % ph)
            if char == "S":
                # Rampe automatique sur les bords gauche et droit de chaque escalier :
                # on ne peut y entrer que par le bas ou par le haut.
                if x == 0 or row[x - 1] != "S":
                    atlas = STAIRS_LEFT_RAIL
                elif x + 1 >= len(row) or row[x + 1] != "S":
                    atlas = STAIRS_RIGHT_RAIL
            if isinstance(atlas, list):
                atlas = atlas[(x * 7 + y * 13) % len(atlas)]
            cells[layer].append((x, y, source, atlas))

    # Grille jardin : objets (comme ceux du plan) et haies.
    hedge_cells, bed_cells, water_cells, palisade_cells = set(), set(), set(), set()
    for y, row in enumerate(settings["garden"]):
        for x, char in enumerate(row):
            if char == "#":
                palisade_cells.add((x, y))
            elif char in "~=":
                water_cells.add((x, y))
                cells["Floor"].append((x, y, SOURCE_WATER, WATER_TILE))
                if char == "~":
                    cells["Walls"].append((x, y, SOURCE_PLACEHOLDERS, (6, 0)))
            elif char == "v":
                props.append((CROPS[(x * 3 + y * 2) % len(CROPS)], x, y))
            elif char in GARDEN_PROPS:
                props.append((GARDEN_PROPS[char], x, y))
            elif char == "r":
                bed_cells.add((x, y))
                # Terre sous le buis, des fleurs sur chaque case (roses de temps en temps), et une barrière invisible.
                _, soil_source, soil_atlas = LEGEND[","]
                cells["Floor"].append((x, y, soil_source, soil_atlas[(x * 7 + y * 13) % len(soil_atlas)]))
                props.append(("flowers_pink" if (x * 5 + y * 3) % 4 == 0 else "flowers_red", x, y))
                cells["Walls"].append((x, y, SOURCE_PLACEHOLDERS, (6, 0)))
            elif char == "h":
                hedge_cells.add((x, y))
                # Collision : une barrière invisible sur la case.
                cells["Walls"].append((x, y, SOURCE_PLACEHOLDERS, (6, 0)))
            elif char not in ". ":
                sys.exit(f"Lettre inconnue dans la grille jardin {char!r} ligne {y + 1}, colonne {x + 1}")
    hedge_quarters = hedge_tiles(hedge_cells) + hedge_tiles(bed_cells, grow=False) + curb_tiles(bed_cells) \
        + curb_tiles(water_cells, SOURCE_BANK)
    # Palissade : chaque pieu se raccorde à ses voisins (haut = 1, droite = 2, bas = 4, gauche = 8).
    for x, y in palisade_cells:
        mask = ((x, y - 1) in palisade_cells) * 1 + ((x + 1, y) in palisade_cells) * 2 \
            + ((x, y + 1) in palisade_cells) * 4 + ((x - 1, y) in palisade_cells) * 8
        cells["Walls"].append((x, y, SOURCE_PALISADE, (mask % 4, mask // 4)))

    start_x, start_y = (int(v) for v in settings.get("start", "1,1").split(","))
    # Le point d'origine du joueur est à ses pieds : on le place en bas du centre de la case.
    player_pos = (start_x * TILE + TILE // 2, start_y * TILE + TILE - 4)

    def pascal(text):
        return "".join(part.capitalize() for part in text.split("_"))

    name = pascal(Path(out_path).stem)
    lines = [
        "[gd_scene format=3]",
        "",
        '[ext_resource type="TileSet" path="res://scenes/maps/castle_tileset.tres" id="1_tileset"]',
        '[ext_resource type="PackedScene" path="res://scenes/characters/player.tscn" id="2_player"]',
        '[ext_resource type="Script" path="res://scripts/map.gd" id="3_map_script"]',
        '[ext_resource type="PackedScene" path="res://scenes/maps/door.tscn" id="4_door"]',
        '[ext_resource type="PackedScene" path="res://scenes/characters/npc.tscn" id="5_npc"]',
    ]
    for (cutscene_name,) in settings["cutscene"]:
        lines.append(f'[ext_resource type="Script" path="res://scripts/cutscenes/{cutscene_name}.gd" id="cutscene_{cutscene_name}"]')
    for frames in sorted({n[3] for n in settings["npc"]}):
        lines.append(f'[ext_resource type="SpriteFrames" path="res://scenes/characters/{frames}_frames.tres" id="frames_{frames}"]')
    if hedge_quarters:
        lines.append('[ext_resource type="TileSet" path="res://scenes/maps/garden_tileset.tres" id="10_garden_tileset"]')
    if settings["valor_gate"] or settings["quest_gate"]:
        lines.append('[ext_resource type="PackedScene" path="res://scenes/maps/valor_gate.tscn" id="7_valor_gate"]')
    if settings["search"]:
        lines.append('[ext_resource type="PackedScene" path="res://scenes/props/search_spot.tscn" id="8_search_spot"]')
    if settings["particles"]:
        lines.append('[ext_resource type="Script" path="res://scripts/ambient_particles.gd" id="6_ambient_particles"]')
    if "night" in settings:
        lines.append('[ext_resource type="Script" path="res://scripts/day_night.gd" id="11_day_night"]')
    if "fog" in settings:
        lines.append('[ext_resource type="Script" path="res://scripts/forest_fog.gd" id="12_forest_fog"]')
    if settings["object"]:
        lines.append('[ext_resource type="PackedScene" path="res://scenes/props/quest_object.tscn" id="9_quest_object"]')
        for image in sorted({values[2] for values in settings["object"]}):
            # Image dans assets/placeholders/, ou ailleurs dans assets/ si le nom contient « / » (ex. ui/items/kingdom_map).
            folder = "assets" if "/" in image else "assets/placeholders"
            lines.append(f'[ext_resource type="Texture2D" path="res://{folder}/{image}.png" id="obj_{image.replace("/", "_")}"]')
    used_scenes = sorted({scene for scene, _, _ in props})
    for scene in used_scenes:
        lines.append(f'[ext_resource type="PackedScene" path="res://scenes/props/{scene}.tscn" id="prop_{scene}"]')
    lines += [
        "",
        f'[node name="{name}" type="Node2D"]',
        "y_sort_enabled = true",
        'script = ExtResource("3_map_script")',
    ]
    for layer in LAYERS:
        lines += [
            "",
            f'[node name="{layer}" type="TileMapLayer" parent="."]',
            f'tile_map_data = PackedByteArray("{encode_cells(cells[layer])}")',
            'tile_set = ExtResource("1_tileset")',
        ]
        if layer == "Decor" and hedge_quarters:
            # Les haies et les bordures en pierre des massifs, au-dessus des fleurs (tuiles de 8 px).
            lines += [
                "",
                '[node name="Hedges" type="TileMapLayer" parent="."]',
                f'tile_map_data = PackedByteArray("{encode_cells(hedge_quarters)}")',
                'tile_set = ExtResource("10_garden_tileset")',
            ]
    if "ambient" in settings:
        # Ambiance : teinte toute la carte (sauf l'interface, qui est sur un autre calque).
        r, g, b = (int(settings["ambient"].lstrip("#")[i:i + 2], 16) / 255 for i in (0, 2, 4))
        lines += ["", '[node name="Ambient" type="CanvasModulate" parent="."]', f"color = Color({r:.3f}, {g:.3f}, {b:.3f}, 1)"]
        if "night" in settings:
            night_flag, night_color = (v.strip() for v in settings["night"].split(","))
            nr, ng, nb = (int(night_color.lstrip("#")[i:i + 2], 16) / 255 for i in (0, 2, 4))
            lines += ['script = ExtResource("11_day_night")', f'night_flag = "{night_flag}"',
                      f"night_color = Color({nr:.3f}, {ng:.3f}, {nb:.3f}, 1)"]
    lines += [
        "",
        '[node name="Player" parent="." instance=ExtResource("2_player")]',
        f"position = Vector2({player_pos[0]}, {player_pos[1]})",
    ]
    # Les objets sont des enfants directs de la carte, pour profiter du tri en profondeur (Y-sort).
    counts = {}
    for scene, x, y in props:
        counts[scene] = counts.get(scene, 0) + 1
        lines += [
            "",
            f'[node name="{pascal(scene)}{counts[scene]}" parent="." instance=ExtResource("prop_{scene}")]',
            f"position = Vector2({x * TILE + TILE // 2}, {y * TILE + TILE})",
        ]
    # Points d'arrivée : des repères invisibles, rangés dans SpawnPoints.
    lines += ["", '[node name="SpawnPoints" type="Node2D" parent="."]']
    for spawn_name, sx, sy, facing in settings["spawn"]:
        sx, sy = int(sx), int(sy)
        lines += [
            "",
            f'[node name="{spawn_name}" type="Marker2D" parent="SpawnPoints"]',
            f"position = Vector2({sx * TILE + TILE // 2}, {sy * TILE + TILE - 4})",
            f'metadata/facing = "{facing}"',
        ]
    # Portes : des zones invisibles qui mènent à une autre carte, rangées dans Doors.
    lines += ["", '[node name="Doors" type="Node2D" parent="."]']
    for i, (dx, dy, dw, dh, target, target_spawn) in enumerate(settings["door"], start=1):
        dx, dy, dw, dh = int(dx), int(dy), int(dw), int(dh)
        lines += [
            "",
            f'[node name="To{pascal(target)}{i}" parent="Doors" instance=ExtResource("4_door")]',
            f"position = Vector2({dx * TILE + dw * TILE // 2}, {dy * TILE + dh * TILE // 2})",
            f'target_map = "res://scenes/maps/{target}.tscn"',
            f'target_spawn = "{target_spawn}"',
            f"size = Vector2({dw * TILE}, {dh * TILE})",
        ]
    # Passages fermés (par la jauge de valeur, ou par une quête à finir d'abord), rangés dans Gates.
    if settings["valor_gate"] or settings["quest_gate"]:
        lines += ["", '[node name="Gates" type="Node2D" parent="."]']
        for i, (gx, gy, gw, gh, gate_quest) in enumerate(settings["valor_gate"], start=1):
            gx, gy, gw, gh = int(gx), int(gy), int(gw), int(gh)
            lines += [
                "",
                f'[node name="ValorGate{i}" parent="Gates" instance=ExtResource("7_valor_gate")]',
                f"position = Vector2({gx * TILE + gw * TILE // 2}, {gy * TILE + gh * TILE // 2})",
                f'quest_id = "{gate_quest}"',
                f"size = Vector2({gw * TILE}, {gh * TILE})",
            ]
        for i, (gx, gy, gw, gh, gate_quest) in enumerate(settings["quest_gate"], start=1):
            gx, gy, gw, gh = int(gx), int(gy), int(gw), int(gh)
            lines += [
                "",
                f'[node name="QuestGate{i}" parent="Gates" instance=ExtResource("7_valor_gate")]',
                f"position = Vector2({gx * TILE + gw * TILE // 2}, {gy * TILE + gh * TILE // 2})",
                f'finish_first = "{gate_quest}"',
                f"size = Vector2({gw * TILE}, {gh * TILE})",
            ]
    # Objets de quête (qui apparaissent ou disparaissent selon des drapeaux), enfants directs de la carte (tri en profondeur).
    object_counts = {}
    for values in settings["object"]:
        ox, oy, image = int(values[0]), int(values[1]), values[2]
        options = dict(v.split("=", 1) for v in values[3:] if "=" in v)
        object_counts[image] = object_counts.get(image, 0) + 1
        lines += [
            "",
            f'[node name="{pascal(image.split("/")[-1])}{object_counts[image]}" parent="." instance=ExtResource("9_quest_object")]',
            f"position = Vector2({ox * TILE + TILE // 2}, {oy * TILE + TILE + 1})",
            f'texture = ExtResource("obj_{image.replace("/", "_")}")',
        ]
        if "lift" in options:
            lines.append(f"lift = {int(options['lift'])}")
        if "solid" in options:
            sw, sh = options["solid"].split("x")
            lines.append(f"solid = Vector2({int(sw)}, {int(sh)})")
        for key in ("show_if", "hide_if"):
            if key in options:
                lines.append(f'{key} = "{options[key]}"')
    # Endroits à fouiller, rangés dans SearchSpots.
    if settings["search"]:
        lines += ["", '[node name="SearchSpots" type="Node2D" parent="."]']
        for values in settings["search"]:
            sx, sy, spot_id, dialogue_id, quest_id = values[:5]
            extra = [v for v in values[5:] if "=" not in v]
            spot_options = dict(v.split("=", 1) for v in values[5:] if "=" in v)
            required_flag = extra[0] if extra else ""
            lines += [
                "",
                f'[node name="{pascal(spot_id)}" parent="SearchSpots" instance=ExtResource("8_search_spot")]',
                f"position = Vector2({int(sx) * TILE + TILE // 2}, {int(sy) * TILE + TILE // 2})",
                f'spot_id = "{spot_id}"',
                f'dialogue_id = "{dialogue_id}"',
                f'quest_id = "{quest_id}"',
                f'required_flag = "{required_flag}"',
            ]
            if "prompt" in spot_options:
                lines.append(f'prompt = "{spot_options["prompt"]}"')
            if "zone" in spot_options:
                zw, zh = (int(v) for v in spot_options["zone"].split("x"))
                lines.append(f"zone_size = Vector2({zw * TILE}, {zh * TILE})")
    # PNJ : des instances de scenes/characters/npc.tscn, enfants directs de la carte (tri en profondeur).
    for values in settings["npc"]:
        npc_name, nx, ny, frames, dialogue_id, mode, facing, height = values[:8]
        npc_options = dict(v.split("=", 1) for v in values[8:] if "=" in v)
        nx, ny = int(nx), int(ny)
        lines += [
            "",
            f'[node name="{npc_name}" parent="." instance=ExtResource("5_npc")]',
            f"position = Vector2({nx * TILE + TILE // 2}, {ny * TILE + TILE - 4})",
            f'character_id = "{npc_name.lower()}"',
            f'sprite_frames = ExtResource("frames_{frames}")',
            f'facing = "{facing}"',
            f'dialogue_id = "{"" if dialogue_id == "-" else dialogue_id}"',
            f'mode = "{mode}"',
            f"head_height = {int(height)}",
        ]
        if dialogue_id == "-":
            lines.append("interactive = false")
        if "wander" in npc_options:
            lines.append(f"wander_radius = {int(npc_options['wander'])}")
        for key in ("show_if", "hide_if"):
            if key in npc_options:
                lines.append(f'{key} = "{npc_options[key]}"')
    # Particules d'ambiance : un émetteur qui couvre toute la carte.
    map_w, map_h = max(len(r) for r in rows) * TILE, len(rows) * TILE
    if "fog" in settings:
        fog_color, fog_density = (v.strip() for v in settings["fog"].split(","))
        fr, fg, fb = (int(fog_color.lstrip("#")[i:i + 2], 16) / 255 for i in (0, 2, 4))
        lines += [
            "",
            '[node name="Fog" type="ColorRect" parent="."]',
            f"offset_right = {map_w}.0",
            f"offset_bottom = {map_h}.0",
            'script = ExtResource("12_forest_fog")',
            f"fog_color = Color({fr:.3f}, {fg:.3f}, {fb:.3f}, 1)",
            f"density = {float(fog_density)}",
        ]
    for (preset,) in settings["particles"]:
        lines += [
            "",
            f'[node name="Ambient{pascal(preset)}" type="CPUParticles2D" parent="."]',
            f"position = Vector2({map_w // 2}, {map_h // 2})",
            'script = ExtResource("6_ambient_particles")',
            f'preset = "{preset}"',
            f"area_size = Vector2({map_w}, {map_h})",
        ]
    # Scènes scriptées : un nœud par scène, rangé dans Cutscenes.
    if settings["cutscene"]:
        lines += ["", '[node name="Cutscenes" type="Node" parent="."]']
        for (cutscene_name,) in settings["cutscene"]:
            lines += ["", f'[node name="{pascal(cutscene_name)}" type="Node" parent="Cutscenes"]',
                      f'script = ExtResource("cutscene_{cutscene_name}")']
    lines.append("")
    Path(out_path).write_text("\n".join(lines), encoding="utf-8", newline="\n")
    size = f"{max(len(r) for r in rows)} x {len(rows)} cases"
    print(f"Carte créée : {out_path} ({size})")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit("Utilisation : python tools/build_map.py <plan.txt> <carte.tscn>")
    build(sys.argv[1], sys.argv[2])
