# The Sun and The Moon's Quest : instructions pour Claude Code

RPG 2D en pixel art (Godot), adapté du conte « Sol, Luna et Thalie » de Basile. Deux jumeaux, Sol et Luna, découvrent que la légende officielle de leur royaume est un mensonge. Pas de combat : exploration, dialogues, quêtes et mini-jeux.

Statut : **démo en cours** (chapitres 1 à 7). Tout ce qui est en dehors de la démo est hors périmètre.

## À lire avant de coder une nouvelle fonction
- `docs/PRD.md` : ce que la démo doit faire (fonctions, contenu, critères de réussite).
- `docs/PLAN.md` : l'ordre des tâches et l'avancement. Mets-le à jour quand une tâche est terminée.

## Stack et réglages
- Moteur : Godot 4.7, la même version pour toute l'équipe (utiliser `TileMapLayer`, pas l'ancien `TileMap`). Langage : GDScript.
- Résolution de référence : 320 x 180, mise à l'échelle en nombres entiers.
- Taille de tuile : 16 x 16 px (décidé).
- Pixel art : filtre de texture par défaut sur **Nearest**, `snap 2D transforms to pixel` activé. Ne jamais activer le lissage.
- Planche de sprites d'un personnage : cases de 40 x 48 px, 4 lignes (gauche, droite, haut, bas) x 4 images de marche, comme le personnage du pack.
- Le pack *The Fan-tasy Tileset* (version gratuite, usage non commercial, **redistribution interdite**) est rangé tel quel dans `assets/tiles/`, y compris le personnage (`assets/tiles/Art/Characters/`). `assets/characters/` est réservé à nos propres sprites.

## Structure du projet
```
assets/
  tiles/         tuiles du décor (PNG, fond transparent)
  characters/    planches de sprites au format du jeu (cases 40 x 48), une marche et une attente par personnage
    sources/     planches d'origine (fond magenta), converties avec tools/convert_sheet.py
  ui/            boîte de dialogue, portraits, icônes
  audio/
  placeholders/  tuiles provisoires (carrés de couleur), à remplacer par de vrais assets
scenes/
  maps/          une scène par carte
  characters/    joueur, PNJ
  props/         objets du décor avec collision (une scène par type d'objet)
  ui/
scripts/
tools/           petits programmes Python (plan en lettres -> carte, tuiles provisoires, conversion des planches)
  layouts/       plans des cartes en lettres (voir tools/build_map.py)
dialogues/       fichiers JSON des textes du jeu, écrits par l'équipe ou proposés par Claude puis validés (voir PRD, section 8)
debug/           outils de test (points de départ du menu F9 : checkpoints.json)
docs/
```

## Conventions
- Fichiers et dossiers en `snake_case`. Nœuds en `PascalCase`. Variables et fonctions en `snake_case`.
- Textes visibles (dialogues, noms, objectifs) : jamais écrits en dur dans le code. Ils viennent de `dialogues/`.
- Langue : le jeu est en **anglais** (dialogues, noms, interface, textes provisoires). La documentation, les commentaires du code et nos échanges restent en français.
- Une scène par carte, une scène par type de personnage. Réutiliser plutôt que dupliquer.
- Noms de personnages et de lieux : respecter l'orthographe de `docs/PRD.md` (Deervalor, Windleaf, Sunfall, Whispering Forest, FlouderLand, Abyss, Ashenfall).

## Règles de collaboration
- Textes et dialogues : Claude peut **proposer** des textes et des dialogues (répliques, descriptions d'objets, messages du tutoriel, textes d'interface), mais **toujours en deux temps** :
  1. il les montre d'abord dans la conversation (en anglais, avec le personnage qui parle) et demande ce que l'équipe en pense ;
  2. il attend une autorisation claire (par exemple « c'est bon, implémente ») avant de les écrire dans `dialogues/`.
  Ne jamais réécrire un texte déjà écrit par l'équipe sans le proposer d'abord de la même façon. `[PLACEHOLDER]` reste possible pour un texte que l'équipe veut écrire elle-même.
- N'invente pas d'éléments d'histoire importants (événements, révélations, liens entre personnages) sans en parler d'abord : les proposer, puis attendre l'accord.
- Ne modifie pas les fichiers de `assets/` sans demander. Si un asset manque, crée un placeholder simple (carré de couleur) et signale-le.
- Avant un changement qui touche plusieurs fichiers ou la structure du projet, explique le plan en quelques lignes et attends mon accord.
- Petits changements, un commit par tâche, message de commit clair.
- Ne révèle pas dans le jeu le twist de l'histoire (voir PRD, section 4) avant le chapitre concerné.

## Vérifier que le projet charge
`godot --headless --path . --quit` (à adapter selon l'installation de Godot).

## Tester une scène sans tout rejouer
Quand on lance le jeu depuis Godot, la touche ² (sous Échap) ou F9 ouvre le menu « Aller à… » (`scripts/debug_menu.gd`) : il met la partie dans l'état d'un moment de l'histoire et place le joueur au bon endroit. Pour chaque nouvelle scène, ajouter un point de départ dans `debug/checkpoints.json` (copier le plus proche et l'adapter).
