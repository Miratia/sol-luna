# The Sun and The Moon's Quest

RPG 2D en pixel art, développé avec Godot. Adaptation libre de « Sol, Luna et Thalie » de Giambattista Basile.

Sol et Luna, jumeaux et princes de Deervalor, doivent réciter la légende de la Victoire du Lys devant tout le royaume. Envoyés sur les traces d'une sorcière, ils découvrent que cette légende a été écrite par celui qui avait intérêt à ce qu'elle soit belle.

## Statut
Démo en cours : Deervalor et Windleaf (chapitres 1 à 7).

## ⚠️ Licence des assets : ne pas publier `assets/tiles/`
Le dossier `assets/tiles/` contient le pack **The Fan-tasy Tileset** (version gratuite). Sa licence autorise un usage **non commercial** uniquement et **interdit de redistribuer** les fichiers du pack.

- Ne jamais publier `assets/tiles/` sur un dépôt public (GitHub, GitLab…), ni le partager en dehors de l'équipe.
- Si ce dépôt devient public un jour, retirer d'abord `assets/tiles/` **de tout l'historique Git**, pas seulement du dernier commit.
- Le dossier est ignoré par Git (voir `.gitignore`) : chaque membre de l'équipe télécharge le pack depuis sa page officielle et le décompresse dans `assets/tiles/`, de façon à obtenir `assets/tiles/Art/` et `assets/tiles/Tiled/`.

## Crédits des assets
- **The Fan-tasy Tileset** (version gratuite) : décor et objets, dans `assets/tiles/` (non inclus dans Git, voir plus haut).
- **Ninja Adventure**, de Pixel-boy : boîte de dialogue et bulles « … » (`assets/ui/dialog/dialog_box.png`, `talk_indicator.png`). Licence CC0. Le pack complet (89 Mo) se télécharge sur https://pixel-boy.itch.io/ninja-adventure-asset-pack et se décompresse dans `assets/ninja_adventure/` (non inclus dans Git).
- **CraftPix** (packs gratuits) : « Free Top-Down Bushes », « Free Forest Objects Top-Down », « Free Rocky Area Objects », « Free Pixel Art Dungeon Objects », « Main Characters Home Free Top-Down Pixel Art Asset » (haies, pavés et topiaires de la cour : utilisé aussi par `scenes/maps/castle_tileset.tres`, donc nécessaire pour toutes les cartes). Usage permis dans le jeu, même commercial, sans crédit obligatoire ; **redistribution des images interdite**. Non inclus dans Git : chacun les télécharge (gratuitement, avec un compte) sur https://craftpix.net et décompresse chaque pack tel quel dans `assets/craftpix/` (ex. `assets/craftpix/craftpix-net-505052-free-forest-objects-top-down-pixel-art/`).
- **Pixel Crawler** (Anokolisa, gratuit) : usage permis, même commercial, sans crédit obligatoire ; **revente des images interdite**. Non inclus dans Git : chacun le télécharge sur https://anokolisa.itch.io/free-pixel-art-asset-pack-topdown-tileset-rpg-16x16-sprites et copie le contenu du dossier « Pixel Crawler - Free Pack » dans `assets/pixel_crawler/` (sert aux meubles de la cuisine du château).
- **Pixel Operator**, de Jayvee Enaguas : police d'écriture, dans `assets/ui/fonts/`. Licence CC0 (domaine public), voir `assets/ui/fonts/LICENSE.txt`.

## Lancer le projet
1. Installer Godot 4.7.
2. Ouvrir le dossier du projet dans Godot.
3. Lancer la scène principale.

## Documentation
- `docs/PRD.md` : spécifications de la démo.
- `docs/PLAN.md` : plan de travail et avancement.
- `CLAUDE.md` : instructions pour Claude Code.

## Équipe
À compléter.
