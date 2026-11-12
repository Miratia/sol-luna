# PLAN : démo de The Sun and The Moon's Quest

Cocher une tâche quand elle est terminée, et mettre à jour la date en haut du fichier.
Dernière mise à jour : 13 octobre 2026.

## Étape 0 : mise en place
- [x] Créer le projet Godot et le dépôt Git
- [x] Régler le filtre Nearest, la résolution 320 x 180, l'échelle entière
- [x] Créer l'arborescence de `CLAUDE.md`
- [x] Décider de la taille des tuiles (16 ou 32 px) : 16 px
- [ ] Valider le format JSON des dialogues avec l'équipe (format utilisé : voir notes du 13 octobre)

## Étape 1 : un personnage qui marche
- [x] Planche de sprites de Sol (4 directions x 4 images)
- [x] Scène du joueur : mouvement, animation, collisions, caméra (collision aux pieds testée contre les murs et les objets)
- [x] Première carte de test avec quelques tuiles (placeholders acceptés)

## Étape 1 bis : ouverture du jeu
- [x] Cinématique d'ouverture : moteur complet (tableaux à calques en parallaxe, textes, fondus, particules, titre du jeu) ; contenu provisoire
- [x] Écran de choix du jumeau (Sol ou Luna)
- [x] Le jumeau choisi est le personnage joué sur toutes les cartes
- [ ] Textes et illustrations définitifs de la cinématique (équipe)
- [x] Sprites de Luna (avec et sans couronne)
- [x] L'autre jumeau accompagne le joueur (il suit ses traces à 20 px, sur toutes les cartes)

## Étape 2 : Deervalor
- [ ] Tuiles de Deervalor (sol, murs, bannières de lys, fresque) : sols de Ninja Adventure, murs, muraille, trône, porte et fontaine dessinés ; restent provisoires : fresque, tapis, escaliers, bannières (violettes)
- [ ] Cartes : hall de la fresque (avec la galerie et la grande porte), salle du trône, aile du château (cuisine, archives), cour, village (fontaine, forge, muraille et portail du royaume) — faites avec des tuiles en partie provisoires ; reste : salle du conseil, chambres
- [x] Transitions entre cartes (portes, points d'arrivée, fondu au noir)
- [x] Système de dialogues (boîte de texte, lecture des JSON, bulles au-dessus des PNJ, nom des PNJ) — portraits à ajouter plus tard
- [x] Système de quêtes et objectif affiché (et progression : drapeaux, dialogues selon l'avancement)
- [ ] PNJ du château (placeholders puis sprites définitifs) : PNJ réutilisable prêt (`scenes/characters/npc.tscn`), sprites d'Auberon prêts

## Étape 3 : la couronne
- [x] Objet « couronne » récupérable aux archives
- [x] Action « présenter la couronne » et lecture du champ `crown`
- [x] Effet visuel de la perle (vert, violet) et sons (sons provisoires)
- [x] Test avec le villageois voleur de pâtisserie (chapitre 3, scène 4)

## Étape 4 : Windleaf
- [x] Tuiles et cartes de Windleaf (village, place du tournoi, forêt) : village, terrain d'archerie et chemin des bois des ours (sans eau pour l'instant)
- [x] Mini-jeu de tir à l'arc
- [ ] Scène du soldat ivre
- [ ] Scène de l'attaque des ours
- [ ] Sortie du village avec la doyenne

## Étape 4b : « The Royal Leap » (carte du monde et voyage rapide)
- [x] Données (`dialogues/royal_leap.json`), cartes visitées (`Progress.visited_maps`), carte provisoire
- [x] Menu : affichage, navigation clavier et souris
- [x] Confirmation, voyage et règles (Valor minimum, destinations verrouillées, moments interdits)
- [x] Icône (boussole) en haut à gauche, et tutoriel pendant la scène du départ
- [ ] Destinations de Windleaf (village, place du tournoi), avec l'étape 4
- [x] Vraie image de la carte du monde (équipe)

## Étape 5 : finitions de la démo
- [ ] Sons et musique
- [ ] Écran titre et menu minimal
- [ ] Test de bout en bout (critères de réussite du PRD, section 9)
- [ ] Correction des bugs trouvés

## Notes de suivi
À compléter au fil de l'eau (décisions prises, problèmes rencontrés).

### 10 octobre 2026 : première séance
**Décisions**
- Tuiles de 16 x 16 px et résolution de référence de 320 x 180, pour correspondre au pack *The Fan-tasy Tileset* et à `project.godot`. CLAUDE.md, le PRD et ce plan ont été corrigés (ils parlaient de 32 x 32 et de 640 x 360).
- Planches de personnage : cases de 40 x 48 px, lignes dans l'ordre gauche, droite, haut, bas (format du pack).
- Version de Godot commune à l'équipe : 4.7 (4.7.2 utilisée).
- Sol est représenté provisoirement par le personnage du pack.
- `assets/tiles/` est ignoré par Git, parce que la licence du pack interdit de le redistribuer. Chacun télécharge le pack et le place dans `assets/tiles/` (voir README).
- Touches de déplacement : flèches et ZQSD (réglées par position, donc WASD sur un clavier anglais). Les diagonales sont autorisées ; les animations n'utilisent que 4 directions, et la gauche ou la droite l'emporte en diagonale exacte.
- La caméra suit le joueur sans lissage, pour éviter les tremblements en pixel art.

**Fait**
- Mise en place : dossiers (avec `.gitkeep`), `.gitignore`, avertissement de licence dans le README, dépôt Git.
- Étape 1 : `scenes/maps/test_map.tscn` (sol d'herbe), `scenes/characters/player.tscn` et `scripts/player.gd` (déplacement, 8 animations, collision aux pieds, caméra).

**Problèmes rencontrés**
- Après l'installation de Git, il faut fermer et rouvrir le terminal (ou l'application Claude) pour que la commande `git` soit reconnue.
- Godot se trouve dans `C:\Users\Miratia\Downloads\Godot_v4.7.2-stable_win64.exe\`, qui est un dossier et non un fichier. Pour les vérifications en ligne de commande, utiliser `Godot_v4.7.2-stable_win64_console.exe` qui se trouve dedans.
- Quand Claude modifie `project.godot` pendant que Godot est ouvert, faire **Projet → Recharger le projet actuel**.

**Pour la suite**
- La carte de test pèse 3,5 Mo, car une très grande zone a été peinte. Pour les vraies cartes, ne peindre que la zone utile.
- Tester la collision du joueur contre des murs (étape 2).
- Valider le format JSON des dialogues avec l'équipe.

### 10 octobre 2026 : sprites de Sol (provisoires)
- Planches d'origine : `assets/characters/sol_walk.png` et `sol_idle.png`, générées par IA à partir d'un splash art Hero Forge. Format irrégulier (grille non régulière, personnage d'environ 120 px de haut).
- Converties au format du jeu (cases de 40 x 48, personnage de 36 px de haut, pieds sur la ligne 41) : `sol_walk_40x48.png` et `sol_idle_40x48.png`. Les originaux sont conservés.
- Attente : une seule image fixe par direction, car les 4 images d'attente tremblaient, et la 4e image « droite » regardait à gauche.
- Marche : la planche d'origine n'a pas de vrais pas (toujours le même pied devant). Cycle provisoire fabriqué dans `sol_walk_cycle_40x48.png` : pas, passage (image d'attente remontée de 1 px), autre pas, passage. Bien de profil, plus discret de face et de dos.
- À faire : obtenir une vraie planche de marche avec un cycle complet, puis la convertir au même format.

### 12 octobre 2026 : hall de la fresque
**Décisions**
- Le pack gratuit n'a pas de tuiles d'intérieur de château. Sol du hall : tuiles de chemin du pack. Murs, escaliers, tapis et fresque : tuiles provisoires (`assets/placeholders/castle_placeholders.png`, créées par `tools/make_placeholders.py`).
- Les cartes sont décrites par un plan en lettres (`tools/layouts/*.txt`) et générées par `tools/build_map.py`. Le programme réécrit toute la carte : retoucher au pinceau dans Godot seulement quand le plan est définitif.
- Objets du décor : une scène par type dans `scenes/props/` (StaticBody2D, origine à la base, collision seulement à la base). Tri en profondeur (Y-sort) activé sur la carte.
- Escaliers : une rampe est posée automatiquement sur les bords gauche et droit, on n'y entre que par le haut ou par le bas.
- Nouveaux dossiers ajoutés à CLAUDE.md : `assets/placeholders/`, `scenes/props/`, `tools/`.

**Fait**
- `scenes/maps/fresco_hall.tscn` (40 x 26 cases) d'après l'image de référence (partie haute) : grand hall avec fresque, tapis, escaliers, lampadaires, bannières ; 6 petites salles meublées. C'est la scène principale pour l'instant.

**Pour la suite**
- Bannières violettes et feu de camp (à la place de la cheminée) : à remplacer par des bannières bleues à fleur de lys et une vraie cheminée.
- La partie basse de l'image de référence (forge, marché, alentours) fera une autre carte.
- Les escaliers latéraux du hall ne mènent nulle part pour l'instant.

### 12 octobre 2026 : passages entre cartes
**Décisions**
- Deuxième carte : une cour de test (`tools/layouts/courtyard.txt`), à refaire plus tard d'après la partie basse de l'image de référence.
- Portes : zone invisible réutilisable (`scenes/maps/door.tscn`, `scripts/door.gd`) avec carte de destination, point d'arrivée et taille. Seuls les corps du groupe `player` les déclenchent.
- Points d'arrivée : des `Marker2D` dans le nœud `SpawnPoints` de chaque carte, nommés en PascalCase (`FromHall`, `FromCourtyard`), avec la direction regardée dans la métadonnée `facing`.
- Autoload `Game` (`scripts/game.gd`) : change de carte avec un fondu au noir de 0,5 s dans chaque sens (réglable avec `FADE_DURATION`).
- `scripts/map.gd` est attaché à chaque carte générée : il place le joueur sur le point d'arrivée.
- Dans les plans en lettres : réglages `;door=` et `;spawn=` (voir l'en-tête de `tools/build_map.py`).

**Problèmes rencontrés**
- L'éditeur de texte de Godot remplace 4 espaces par une tabulation à l'enregistrement. `build_map.py` accepte maintenant les tabulations (1 tabulation = 4 espaces).
- Godot s'ouvre parfois sur l'onglet **Script** : cliquer sur **2D** en haut pour voir la carte. **F6** lance la scène ouverte, **F5** la scène principale.

### 12 octobre 2026 : ouverture du jeu
**Décisions**
- Au lancement : cinématique d'ouverture → choix du jumeau → hall de la fresque. Pas de sauvegarde dans la démo : la cinématique passe à chaque lancement (Échap pour la passer). Plus tard, l'écran titre mènera à la cinématique avec « Nouvelle partie ».
- Cinématique : diapositives (image fixe, texte facultatif) décrites dans `dialogues/intro.json`. Images conseillées : 320 x 180 px dans `assets/ui/intro/`. Textes à écrire par l'équipe.
- Choix du jumeau : textes dans `dialogues/twin_choice.json`. Le choix est retenu dans `Game.chosen_twin` ("sol" ou "luna").
- Chaque jumeau a ses animations dans un fichier SpriteFrames (`scenes/characters/sol_frames.tres`, `luna_frames.tres`), avec les mêmes noms d'animations. Luna est provisoirement le personnage du pack.
- L'autre jumeau qui accompagne le joueur : reporté.
- Police : Pixel Operator (CC0), variante `PixelOperator8.ttf` en taille 8, import sans lissage, appliquée à tout le projet par le thème `scenes/ui/main_theme.tres`.

**Problèmes rencontrés**
- La police par défaut de Godot est floue en 320 x 180 : il faut une police pixel art, importée sans lissage, ni hinting, ni placement entre deux pixels.
- Lancer l'import de Godot en ligne de commande pendant que l'éditeur importe les mêmes fichiers peut faire planter l'import : relancer suffit.

**À penser pour l'export du jeu**
- Les fichiers JSON de `dialogues/` sont lus avec FileAccess : il faudra les inclure dans l'export (filtre « *.json » dans les réglages d'export).

### 13 octobre 2026 : sprites définitifs de Sol, Luna et Auberon
**Décisions**
- Planches d'origine (générées par IA d'après le prompt, fond magenta) rangées dans `assets/characters/sources/<personnage>/`, pour qu'elles soient dans Git (le dossier du pack `assets/tiles/` est exclu de Git).
- Conversion avec `tools/convert_sheet.py` : cases de 40 x 48, pieds sur la ligne 41, lignes gauche/droite/haut/bas. On utilise walk1 (walk2 est une variante presque identique, gardée dans `sources/`).
- Tailles : jumeaux 36 px, Auberon 42 px (adulte, une demi-tête de plus).
- Animations : un fichier SpriteFrames par personnage (`sol_frames`, `luna_frames` = sans couronne, `luna_crown_frames`, `auberon_frames`). Attente : 1 image fixe ; marche : 4 images à 8 images/s.
- Les anciens sprites provisoires de Sol (`sol_walk.png`, `sol_idle.png`, `sol_walk_cycle_40x48.png`) ont été retirés (Corbeille + historique Git).

**À décider (histoire)**
- Quand utiliser Luna avec couronne ou sans couronne.

**Packs gratuits repérés (pas encore téléchargés)**
- Ninja Adventure (CC0, 16 x 16) : tuiles d'intérieur et d'extérieur, personnages avec portraits, ours, interface, musiques et sons. Attention : ses personnages font 16 px de haut (deux fois plus petits que les jumeaux).
- Spritehold (roi, prince, 36 civils, 40 portraits), Animals Character Asset Pack de ComfyMattres (ours en 16 x 16).
- Aucun pack gratuit d'intérieur de château dans le style de Fan-tasy n'a été trouvé ; Medieval Interiors (Ventilatore) est payant (7,99 $).

### 13 octobre 2026 : système de dialogues
**Décisions**
- Le jeu est en anglais (dialogues, noms, interface). Documentation, commentaires et échanges restent en français.
- Dialogues de l'équipe : `docs/dialogues_corrige_claude.docx` (version corrigée avec modifications suivies, à relire par l'équipe). Les textes sont recopiés mot pour mot dans les JSON.
- Format d'un dialogue (`dialogues/<id>.json`) : `{"id", "mode": "conversation" ou "bubble", "lines": [{"speaker", "text", "crown"}]}`. Noms affichés des PNJ : `dialogues/characters.json`.
- Deux façons de parler :
  - conversation : boîte en bas de l'écran (Ninja Adventure, CC0), sans portrait pour l'instant, texte lettre par lettre, touche `interact` (Espace, Entrée, E) pour avancer ; le joueur ne bouge pas pendant ce temps ;
  - bulle : au-dessus du PNJ quand le héros n'a pas besoin de répondre ; apparaît quand on s'approche, disparaît toute seule (2 s + 0,05 s par lettre).
- PNJ réutilisable (`scenes/characters/npc.tscn`) : apparence, direction, dialogue, mode, hauteur, identifiant de personnage. Bulles « … » quand le joueur est proche (mode conversation), nom au-dessus de la tête, se tourne vers le joueur puis revient à sa direction de départ.
- Dans les plans en lettres : réglage `;npc=Nom,colonne,ligne,animations,dialogue,mode,direction,hauteur`.
- Éléments d'interface dessinés par `tools/make_ui.py` (bulle, pointe, flèche) ; la bulle d'icelivin a été écartée.
- Ninja Adventure (CC0) est téléchargé dans `assets/ninja_adventure/` mais exclu de Git (89 Mo) : on copie seulement les fichiers utilisés.

**Problèmes rencontrés**
- « Identifier not found: Dialogue » dans l'éditeur : l'éditeur ne relit pas `project.godot` tout seul. Après chaque ajout d'autoload ou de touche, faire **Projet → Recharger le projet actuel** (sinon l'éditeur risque même d'effacer la ligne en enregistrant les réglages).

**Pour la suite**
- Portraits des personnages (environ 40 x 40 px) pour la boîte avec portrait.
- Les deux PNJ de la cour sont des tests (sprites d'Auberon) : à remplacer par les vrais personnages et dialogues du chapitre 1.
- L'autre jumeau doit accompagner le joueur : les deux jumeaux parlent dans presque toutes les scènes.

### 13 octobre 2026 : nouveaux personnages
- Sprites ajoutés (walk1, convertis à 42 px) : la reine Lily, l'archiviste, le forgeron, le villageois. Animations dans `scenes/characters/<nom>_frames.tres`, noms affichés dans `dialogues/characters.json`.
- L'archiviste est une femme : document de dialogues corrigé en conséquence (« She asked… », « She said… »).
- Le PNJ de test « Villager » de la cour utilise le sprite du villageois ; « Baker » garde provisoirement celui d'Auberon.
- Encore sans sprite : la boulangère, la fleuriste, le petit garçon, les sages, les soldats du Raid, la doyenne, le champion, la cuisinière.

### 13 octobre 2026 : nouveaux lieux
**Décisions**
- Style du château : sols de Ninja Adventure (panneaux répétés, réglages `;floor=`, `;floor_b=` pour `,`, `;floor_c=` pour `:`), murs en pierre brune dessinés par `tools/make_placeholders.py` (16 versions raccordées automatiquement).
- Salle du trône au-dessus du hall : dans le hall, les deux escaliers montent à une **galerie** dont la façade est la fresque ; la grande porte de la galerie mène à la salle du trône (entrée unique, en bas). Le palier séparé a été supprimé.
- Aile du château (accès : ouverture dans la salle du milieu à gauche du hall) : cuisine et archives reliées par un couloir. Les chambres viendront plus tard.
- Village (accès : bas de la cour) : 4 maisons de Fan-tasy, place avec fontaine, forge (fourneau, établi, feu), haie tout autour, **muraille et portail** du royaume en bas. Au-delà du portail, une barrière invisible (lettre `x`) en attendant la route vers Windleaf.
- Objets : `tools/make_props.py` découpe les objets de Ninja Adventure (copiés dans `assets/tiles_ninja/props/`, CC0) et crée les scènes ; les objets Fan-tasy pointent vers `assets/tiles/` (non redistribuables).
- Dessinés par nos soins (provisoires) : trône, grande porte, fontaine, muraille.
- Nouvelles lettres des plans : voir l'en-tête de `tools/build_map.py`.

**Problèmes rencontrés**
- Les murs et sols de Ninja Adventure sont faits de quarts de tuiles ou de grands panneaux : ils ne collent pas au système « une lettre = une tuile », d'où les murs redessinés et les sols en panneaux répétés.
- Un point d'arrivée trop près d'une porte renvoie le joueur aussitôt : garder au moins une case d'écart.

**Pour la suite**
- Personnages à placer dans les nouveaux lieux (archiviste, cuisinière, forgeron, villageois) avec les dialogues des chapitres concernés.
- Entrer dans les maisons et la forge ; salle du conseil ; chambres.
- Remplacer la barrière invisible du portail par la route vers Windleaf.

### 13 octobre 2026 : le jumeau compagnon
- Le jumeau non choisi suit le joueur sur sa trace (`scripts/companion.gd`, `scenes/characters/companion.tscn`) : le joueur enregistre ses dernières positions (`trail` dans `player.gd`) et le compagnon se place 20 px derrière, mesurés le long du chemin.
- Pas de collision pour le compagnon (il ne bloque pas le joueur et ne se coince pas). Les PNJ ne réagissent qu'au joueur (groupe `player`).
- Chaque carte l'ajoute automatiquement derrière le joueur à l'arrivée (`scripts/map.gd`) ; il s'arrête pendant les dialogues puisque le joueur ne bouge plus.

### 13 octobre 2026 : quêtes et progression
- Autoload `Progress` (`scripts/progress.gd`) : états des quêtes (pas commencée, en cours, terminée), compteurs, drapeaux. Pas de sauvegarde sur disque (PRD).
- Quêtes décrites dans `dialogues/quests.json` : objectif, `goal` (compteur), `auto_complete` (false = il faut revenir voir quelqu'un), `objective_done`, `next`. Objectifs en `[PLACEHOLDER]`.
- Objectifs à l'écran : bouton parchemin en haut à gauche ; clic, Tab ou J pour ouvrir ; ouverture automatique 4 s quand une quête change.
- Dialogues : versions (`variants`) avec conditions (`if` : quête, état, compteur, drapeau) et effets (`on_end` : start/advance/complete_quest, set_flag).
- Quête 1 du chapitre 1 jouable dans la cour : villageois, boulangère, fleuriste, petit garçon (sprite provisoire du villageois). Textes de l'équipe recopiés ; répliques supplémentaires en `[PLACEHOLDER]`. (20 octobre : vraies actions, voir plus bas.)
- Touches de test (mode debug) : 1 / 2 / 3 de la rangée du haut (& é " en AZERTY) pour commencer, avancer, terminer une quête. Pas F1-F3 : pris par l'éditeur et les portables.
- Idée pour plus tard : un tutoriel qui présente les touches (déplacement, parler, objectifs).

### 13 octobre 2026 : scène d'ouverture (Acte I, scène I) et scènes scriptées
**Décisions**
- Au début du jeu, après le choix du jumeau : carton de titre « Act I - Scene I / The Fresco » (`dialogues/titles.json`), puis scène scriptée dans le hall :
  scène 1 de l'équipe (la légende) face à face à l'entrée, montée du tapis côte à côte, scène 2 devant la fresque, l'archiviste arrive de l'aile et demande de l'aide pour les livres oubliés, fin de la scène 2.
- La scène de l'archiviste a été écrite par Claude (avec accord) et ajoutée au document de l'équipe en modification suivie (`docs/dialogues_corrige_claude.docx`), à relire.
- La quête des livres (`ch3_books`) commence dès cette scène ; celle des villageois commence en parlant au villageois de la cour.
- Système de scènes scriptées : autoload `Cutscene` (`scripts/cutscene.gd`) avec start/finish, talk, walk, walk_together, wait, title_card, spawn_npc. Une scène = un script dans `scripts/cutscenes/`, attaché à une carte par `;cutscene=<nom>` ; un drapeau empêche de la rejouer.
- Pendant une scène : le joueur n'a plus le contrôle, les PNJ ne réagissent pas, le compagnon peut arrêter de suivre (`stop_following`) et marcher seul.
- Objectifs : Tab ou J ouvre toujours le cadre (message « No current objective » s'il n'y a pas de quête).

**Problèmes rencontrés**
- En GDScript, une fonction « lambda » reçoit une copie des nombres : pour un compteur partagé, utiliser un dictionnaire.
- Godot utilise Tab pour la navigation au clavier : lire la touche dans `_input()` et retirer le focus du bouton.

### 14 octobre 2026 : moteur de la cinématique d'ouverture
**Décisions**
- Images fixes animées dans Godot plutôt que des vidéos (style pixel art cohérent, textes modifiables, pas de format vidéo à gérer).
- `dialogues/intro.json` : une liste de tableaux. Chaque tableau a des calques (`layers` : image ou couleur, glissement de `from` à `to` ; les calques lointains bougent moins = parallaxe), des textes (`captions`, plusieurs par tableau), une transition (`crossfade` ou `black`) et des particules (`petals`, `embers`, `dust`, `rain`). `auto_advance_seconds` : pause après chaque texte (0 = attendre une touche).
- Pas de zoom sur les images (un zoom fait trembler les pixels) : seulement des glissements.
- Défilement fluide : pendant la cinématique seulement, rendu à la taille de l'écran (`content_scale_mode = canvas_items`) et pas d'arrondi des positions au pixel ; mouvement en courbe douce (TRANS_SINE, EASE_IN_OUT). Les réglages normaux reviennent à la sortie.
- Fin de la cinématique : carton « The Sun and The Moon's Quest » (`game_title` dans `dialogues/titles.json`), puis choix du jumeau. Flèche clignotante quand un texte est complet. Échap passe tout (titre compris).
- Calques provisoires dans `assets/placeholders/intro/` ; particules dans `assets/ui/particles/`.

**Pour la suite**
- L'équipe prépare le storyboard (tableaux, ce qu'on voit, calques, textes, ambiance), puis les images en 320 x 180 (ou plus larges pour glisser).
- Idée : un programme de conversion des images au format de la cinématique, comme `convert_sheet.py`.

### 14 octobre 2026 : cinématique d'ouverture (storyboard de l'équipe)
**Décisions**
- Storyboard : 15 tableaux en 4 actes, dans un document partagé (https://claude.ai/code/artifact/28862921-52a9-45b1-b8b5-2f43ebc04022), avec la traduction anglaise proposée par Claude (à valider).
- Cohérence avec l'histoire (option b) : la légende dit que les jumeaux ont été trouvés abandonnés ; la révélation des chapitres 6 et 12 devient l'enlèvement. Passages ajustés en modification suivie dans `docs/dialogues_corrige_claude.docx`.
- Pas de nom d'acte à l'écran : un passage par le noir marque chaque début d'acte (tableaux 1, 5, 9, 14), fondu enchaîné ailleurs.
- Rythme : `auto_advance_seconds` = 4, soit 5,5 à 7,3 s par tableau, environ 1 min 40 au total.
- Images encore provisoires (calques de test et fonds de couleur) ; chaque tableau porte une `_note` en français pour s'y retrouver.

### 14 octobre 2026 (suite) : effets visuels, GitHub, images de la cinématique
**Décisions**
- Âge des jumeaux (décision de l'équipe) : ils sont trouvés bébés (tableaux 6 à 8) ; la guerre et la mort de Lily ont lieu quand ils ont 3 ou 4 ans (tableaux 9 à 13). Trop jeunes pour en garder de vrais souvenirs, ce qui va avec « I wish I could remember her better » / « You were very young » (chapitre 1). Les images 9 et 11 sont gardées telles quelles.
- Images de la cinématique : tableaux 1 à 11 faits par l'équipe. Originaux dans `assets/cinematic/sources/` (non importés par Godot), réduits par `tools/convert_cinematic.py` en 320 x 180 (16:9), 320 x 240 (4:3, tableau 1 qui descend) ou 420 x 180 (panoramique, tableaux 5 et 10 qui glissent). Tableaux 12 à 15 : couleurs provisoires en attendant les images. Prompts : `docs/prompts_cinematique.md`.
- Cinématique centrée (bandes noires des deux côtés) quand la fenêtre n'est pas en 16:9.
- Effets visuels (étape 12, un commit par effet) : ombre sous les personnages ; ambiance de couleur par carte (`;ambient=`) ; lumières des lanternes et des feux qui vacillent ; brillance (glow, `hdr_2d`) ; vignette sur les cartes ; particules d'ambiance (`;particles=`, fontaine, forge, feux) ; contour doré des PNJ à qui on peut parler ; foyers allumés ; vent (vagues de lumière sur le feuillage et les bannières) ; fleurs animées (lettres e, y, i, q) ; reflets sur l'eau de la fontaine.
- Dépôt privé GitHub : https://github.com/Miratia/sol-luna (push après chaque commit). Les packs Fan-tasy et Ninja Adventure complet restent hors du dépôt.

**Problèmes rencontrés**
- Dans un shader `canvas_item`, `COLOR` contient déjà la couleur de l'image : la multiplier encore par `texture(TEXTURE, UV)` assombrit tout.
- Avec `hdr_2d`, une capture d'écran faite par script est en couleurs « linéaires » (trop sombre) : la convertir avec `linear_to_srgb()`.
- Déplacer des lignes de pixels pour simuler le vent donne un effet saccadé : on fait varier la lumière à la place.

**Pour la suite**
- Plus tard : conversion plus nette des planches de personnages (couleurs dominantes au lieu de la moyenne).

### 15 octobre 2026 : cinématique terminée
**Décisions**
- Les 15 tableaux ont leurs images (équipe). Tableau 1 fixe, cadré sur le château, après un fondu depuis le blanc (`opening_color`, `opening_fade_seconds`). Glissements : tableaux 5 et 10 vers la droite, 13 vers la gauche. Pas de pluie au tableau 14 (scène d'intérieur).
- Temps de lecture : chaque texte reste affiché selon sa longueur (`reading_letters_per_second` = 12, au moins `auto_advance_seconds` = 4 s) ; un tableau peut ajuster ce temps (`hold_adjust_seconds`, tableau 1 : -1 s). Durée totale : environ 2 min 03.
- Musique : *The Village Watch* (musique de l'équipe, Suno), version prolongée de 2 min 05, du tout début jusqu'à l'écran de choix (bloc `music` de `intro.json` : fichier, tableau de départ, fondu, volume). Fondu de sortie à la fin ou avec Échap.

**Problèmes rencontrés**
- Faire défiler une image en pixel art quand la fenêtre n'est pas un multiple exact de 320 x 180 la fait scintiller : le tableau 1 est resté fixe.
- Fermer Godot pendant que la musique joue affiche « resources still in use at exit » : sans conséquence (particularité de Godot).

### 15 octobre 2026 (suite) : quêtes du chapitre 1, jauge de valeur, portraits
**Décisions**
- Jauge de valeur (*Valor*, en haut à droite) : sur 100, seuil de 70 pour gagner à la fin. Points par quête (`valor` dans `quests.json`), effet de dialogue `add_valor`, 2 points par objet ramassé (objets pas encore choisis).
- Seuils d'accès : une quête peut demander un minimum de valeur (`required_valor`). Le passage qui y mène reste fermé jusque-là (ligne `;valor_gate=` des plans) : archives à 15, salle du trône à 30. La cour et le village sont toujours ouverts.
- Nouvel ordre du chapitre 1 : fresque (l'archiviste donne la quête des livres) → villageois (+15) → archives : 3 étagères à fouiller, couronne de Lily, retour des livres (+15) → salle du trône : présage puis appel du roi (+20) → forge : épées et marque H qui coule (+10) → cuisinière : demande de cyrthantus (+15). Total : 75.
- Répliques ajoutées ou adaptées pour ce nouvel ordre, et chapitre 2 scène 2 réécrit : en modification suivie dans `docs/dialogues_corrige_claude.docx`, à relire par l'équipe.
- Tutoriel : messages montrés une fois chacun (`dialogues/tutorial.json`), avec les touches du clavier du joueur.
- Boîte de dialogue plus petite avec le portrait de celui qui parle (`tools/convert_portraits.py`, 36 x 36). Le portrait et les sprites « Agatha the witch » ne servent pas avant le chapitre de la révélation.
- Hall : fresque de la légende (tableau 15), bannières, barrière de musée, tapis à motifs.

**Pour la suite**
- Objets à ramasser (+2) : quand l'équipe aura choisi les objets.
- Pâtisserie volée (chapitre 3, scène 4) : mécanique « présenter la couronne » (F4).
- Sprite du garde (pour le présage).

### 16 octobre 2026 : interface façon Genshin Impact
**Décisions**
- Affichage en mode `canvas_items` (project.godot) : le décor et les personnages restent en pixel art, mais l'interface est dessinée à la résolution de l'écran (texte fin et lisse).
- Polices : Montserrat pour les textes (thème `main_theme.tres`, taille 7), Cinzel pour les grands titres (bandeaux, carton de titre). Licence OFL, fichiers dans `assets/ui/fonts/`.
- Boîte de dialogue sur 2 lignes ; une réplique trop longue est coupée en pages automatiquement (phrases entières, puis après une virgule).
- Panneau des quêtes (Tab ou J) : fond flouté, onglets en icônes, cartes de quête par catégorie, détail à droite (lieu, objectif, description, récompense). Champs `title`, `category`, `location`, `description` dans `quests.json`.
- Bandeaux d'événement : début ou fin d'une quête principale, objet trouvé (`dialogues/items.json`, effet `find_item`).
- Suivi de quête en haut à gauche : une bande glisse quand une quête commence, avance ou se termine.
- Tutoriel du panneau des quêtes à la première ouverture : 6 étapes, tout s'assombrit sauf la zone expliquée (shader `spotlight.gdshader`), Échap pour passer. Textes dans `tutorial.json` (`journal_steps`).

**Problèmes rencontrés**
- Une police pixel ne se réduit pas sans abîmer les lettres : d'où le passage à des polices lisses en haute définition.
- Dans un conteneur horizontal, un texte avec retour à la ligne reçoit une largeur nulle (lettres en colonne) : ne l'activer que pour les textes qui ont une largeur.

**Pour la suite**
- Titres, lieux et descriptions des quêtes à écrire par l'équipe (`[PLACEHOLDER]` dans `quests.json`).
- Textes du tutoriel du panneau des quêtes à écrire par l'équipe (`journal_steps` dans `tutorial.json`).

### 16 octobre 2026 (suite) : carte du royaume
**Décisions**
- Plan de masse de Deervalor (vu de dessus, sur parchemin) dessiné par `tools/make_ui.py` (`assets/ui/kingdom_map.png`), d'après les cartes du jeu : salle du trône, hall, aile (cuisines, archives), cour, village (fontaine, forge), muraille et portail. Les noms sont écrits par le jeu (`dialogues/kingdom_map.json`, avec leur position sur l'image) : l'équipe peut remplacer l'image par une illustration, en ajustant les positions.
- Tableau accroché au mur de la petite salle en haut à droite du hall (lettre `m` dans les plans, `scenes/props/wall_map.tscn`) : contour doré quand on est devant, touche d'action pour ouvrir la carte en grand, repère « You are here ».
- Tutoriel : à la fin de la scène de la fresque, quête secondaire `ch1_kingdom_map` (0 point de valeur) ; la première fois qu'on regarde la carte, un encadré explique qu'on peut revenir s'y repérer, puis la quête est terminée.

- Quête de la carte obligatoire : les sorties du hall (cour, aile) restent fermées tant qu'elle est en cours (ligne `;quest_gate=` des plans, message `gate_notice` de la quête).
- Flèches de guidage (`scripts/quest_guide.gd`) : pour une quête en cours qui a un champ `guide` (carte, nœud visé, hauteur), une flèche dorée rebondit au-dessus de la cible, ou se colle au bord de l'écran quand la cible est hors de vue.

- Indication d'interaction (`scripts/interact_prompt.gd`) : une pastille « E › Talk / Search / Look » à côté de l'objet le plus proche avec lequel on peut interagir (groupe `interactable`, fonctions `prompt_kind()` et `prompt_anchor()`). Textes : `prompt_*` dans `quests.json` (`ui`). Les bulles « … » au-dessus des PNJ sont retirées (le contour doré reste).

**Pour la suite**
- Titre de la carte, quête et texte de l'encadré à écrire par l'équipe (`[PLACEHOLDER]`).
- Flèches vers une autre carte (pointer la bonne porte) : pas encore géré.

### 16 octobre 2026 (suite) : mécanique de la couronne
**Décisions**
- Touche C (action `present_crown`), seulement quand le joueur a la couronne (`lily_crown`) : pendant une réplique, la couronne apparaît au-dessus de la boîte de dialogue et sa perle s'allume selon le champ `crown` de la réplique : vert (`green`), violet (`purple`), blanc (`null`, rien à révéler). Halo, étincelles, la couronne tremble pour un mensonge ; son pour chaque cas (`scripts/crown_reveal.gd`).
- Indication « C › Present the crown » en bas à droite de la boîte tant qu'on a la couronne ; message du tutoriel quand on la trouve.
- Ce qu'a montré la perle est noté dans le drapeau `crown_<id du dialogue>` (`green` ou `purple`) : un autre dialogue peut en tenir compte avec ses conditions.
- Image de la couronne et de la perle (`tools/make_ui.py`) et sons (`tools/make_sfx.py`, `assets/audio/sfx/`) : provisoires, à remplacer.

- Dialogue qui en suit un autre selon la perle : champ `on_crown` (ex. `{"purple": "<id>"}`).
- Pâtisserie volée (chapitre 3, scène 4, texte de l'équipe) : scène jouée en arrivant dans la cour après le retour des livres (`scripts/cutscenes/ch1_stolen_pastry.gd`), partie 1 puis partie 2 si la perle devient violette. Sinon, quête secondaire `ch1_stolen_pastry` (+5 de valeur, flèche vers le villageois) : il répète ses deux mensonges jusqu'à ce qu'on lui présente la couronne. Total possible du chapitre 1 : 80 points.

**Problèmes rencontrés**
- Dans une condition de dialogue, comparer un drapeau absent (false) à un texte ("purple") faisait planter Godot : on compare d'abord le type.

**Pour la suite**
- Titre et objectif de la quête de la pâtisserie à écrire par l'équipe (`[PLACEHOLDER]`).

### 17 octobre 2026 : nom de Windleaf, nouveaux personnages
**Décisions**
- Le village de l'acte II s'appelle **Windleaf** (décision de l'équipe) : corrigé partout (PRD, PLAN, CLAUDE.md, quests.json, et document de dialogues en modification suivie).
- Nouveaux personnages convertis (`tools/convert_sheet.py`, 42 px de haut) : soldat de Deervalor (`soldier`, pour le Raid et les gardes), champion, doyenne (`elder`) et villageois de Windleaf (`windleaf_villager`), avec leurs portraits. Planches d'origine dans `assets/characters/sources/<nom>/` ; pour le soldat et la doyenne, la planche de marche la plus récente est utilisée.
- Roi Leon et princesse de Sunfall : pas importés (chapitre 8, hors de la démo) ; les fichiers restent chez l'équipe.

**Problèmes rencontrés**
- Une planche d'attente carrée (une seule ligne de personnages, comme celle de la doyenne) était prise pour une planche de marche : corrigé dans `convert_sheet.py`.

**Pour la suite**
- Le sprite de la doyenne est un vieil homme barbu, alors que le PRD et les dialogues parlent d'une femme (« doyenne », « An elderly woman ») : à vérifier par l'équipe.

### 17 octobre 2026 (suite) : la scène du départ
**Décisions**
- Chapitre 5, scène 3 (écrite par Claude avec l'accord de l'équipe, ajoutée en modification suivie dans `docs/dialogues_corrige_claude.docx`) : après la cuisinière, quête principale `ch1_departure` ; en entrant dans le hall, le roi Auberon et trois soldats du Raid (dont le « Raid Captain ») attendent devant la fresque ; dialogue `ch1_departure`, puis tout le monde descend le tapis et l'écran passe au noir (`scripts/cutscenes/ch1_departure.gd`).
- En attendant Windleaf : carton provisoire « To be continued » (`titles.json`), puis retour dans le hall.
- Flèches de guidage : quand le but est sur une autre carte, la flèche montre la porte qui y mène directement.

- Présage : les répliques du garde sont dites par le Raid Captain, présent dans la scène avec les deux sages (modification suivie dans le document).
- Gardes de décor (soldats sans dialogue : `-` à la place du dialogue dans une ligne `;npc=`) : deux de chaque côté du roi dans la salle du trône, deux à l'escalier de la cour qui monte au hall.
- Départ : le Raid (le chef et trois soldats) guide les jumeaux vers la sortie, deux devant, deux derrière.

**Pour la suite**
- Étape 4 : remplacer le carton provisoire par l'arrivée à Windleaf.

### 17 octobre 2026 (suite) : « The Royal Leap », étape 1
**Décisions**
- Menu de carte du monde et de voyage rapide, ouvert avec la touche M (la lettre M, quel que soit le clavier).
- Chaque destination demande un minimum de Valor, sans dépense (la jauge reste une jauge de progression).
- Régions hors de la démo (Sunfall, Whispering Forest, FlouderLand, Abyss, Ashenfall) : visibles et nommées, mais verrouillées.
- Destinations de la démo : hall de la fresque, cour, village de Deervalor ; Windleaf (village, place du tournoi) quand ses cartes existeront. Une destination se débloque à la première visite de sa carte (`Progress.visited_maps`, noté par `map.gd`).
- Carte provisoire : `tools/make_royal_leap_map.py` -> `assets/placeholders/royal_leap_map.png` (une forme de couleur par région).

**Provisoire**
- Coût : 10 Valor par destination.
- Place des régions sur la carte (d'après l'image de référence de l'équipe, à valider).
- Retour à Deervalor après le départ du Raid : permis pour l'instant (question pour l'équipe).

### 17 octobre 2026 (suite) : « The Royal Leap », étape 2
**Décisions**
- Menu `scenes/ui/royal_leap.tscn` (`scripts/royal_leap.gd`), ajouté au-dessus du jeu par `progress.gd` : fond flouté, carte, nom des régions (cadenas et gris hors démo), un repère par destination (gris tant qu'elle n'est pas découverte, « ??? » à la place du nom), « You are here », fiche à droite (nom, région, Valor demandée, Valor du joueur, message).
- Navigation : flèches ou ZQSD (destination la plus proche dans la direction), survol à la souris. Fermer : M ou Échap.
- Touche M définie par sa lettre (et non par sa position) : `keys.gd` affiche maintenant la bonne lettre pour ce genre de touche.

**Problèmes rencontrés**
- `keys.gd` traduisait toujours la position de la touche selon le clavier : la touche M s'affichait « Comma » (la virgule est à la place du M d'un clavier QWERTY sur un AZERTY).

### 17 octobre 2026 (suite) : « The Royal Leap », étape 3
**Décisions**
- Voyager : touche d'action ou clic sur un repère, puis « Leap to … ? Yes / No » (flèches ou souris, Échap = non). Le jeu reprend, fondu au noir (`Game.change_map`) et arrivée au point d'arrivée de la destination. La Valor n'est pas dépensée.
- Refus avec un message (qui clignote) : lieu actuel, lieu pas encore découvert, pas assez de Valor, ou quête en cours qui interdit le voyage (`blocked_during_quests` : le tutoriel de la carte du hall).

**Encore provisoire**
- Coût : 10 Valor par destination.
- Carte du monde (formes de couleur) et place des régions : en attente de l'image de l'équipe.
- Textes marqués `[PLACEHOLDER]` dans `royal_leap.json` (messages de refus, question de confirmation).
- Destinations de Windleaf : à ajouter quand ses cartes existeront.
- Retour à Deervalor après le départ du Raid : permis (question pour l'équipe).
- Pendant le fondu du voyage, le jeu n'est plus en pause : le joueur pourrait faire un pas (très court, sans conséquence connue).

### 17 octobre 2026 (suite) : boussole et tutoriel du Royal Leap
**Décisions**
- Boussole dorée (`assets/ui/royal_leap_icon.png`, `tools/make_ui.py`) sous le parchemin des quêtes, en haut à gauche. Visible dès le début, mais terne et sans effet (touche M comprise) tant que le Royal Leap n'est pas débloqué (drapeau `royal_leap_unlocked`).
- Tutoriel pendant la scène du départ, juste après « Move out » : la boussole s'allume, le menu s'ouvre, et 4 étapes éclairent la boussole, la carte, la fiche, les touches. Textes : `tutorial_steps` dans `royal_leap.json` (`[PLACEHOLDER]`).
- Le tutoriel « projecteur » du panneau des quêtes est devenu commun (`scenes/ui/spotlight_tutorial.tscn`, `scripts/spotlight_tutorial.gd`) : chaque menu donne ses zones à éclairer (`tutorial_target_rect`). Dans ses textes, `{letter:ACTION}` devient la touche du joueur.

### 17 octobre 2026 (suite) : la carte du monde de l'équipe
**Décisions**
- Image de l'équipe (« Floating Realms Fantasy Map ») : originale dans `assets/ui/sources/royal_leap_map.png` (non importée par Godot), réduite en 320 x 180 par `tools/convert_world_map.py` (`assets/ui/royal_leap_map.png`). La carte provisoire et son programme sont supprimés (il reste le cadenas : `tools/make_royal_leap_lock.py`).
- Menu en plein écran : la carte remplit l'écran ; titre en haut à gauche, fiche en bas à droite, touches en bas à gauche, sur des fonds sombres. Noms des régions en blanc avec un contour sombre ; régions verrouillées sous une brume sombre (dégradé rond créé par le script), nom gris et cadenas.
- Place des régions d'après l'image : Deervalor (château, en haut à gauche), Whispering Forest (arbre géant, en haut), Ashenfall (volcan, en haut à droite), Windleaf (cité elfique, au centre), Sunfall (ville dorée, à droite), FlouderLand (lac, en bas), Abyss (ravin, à gauche). Positions des noms et des repères dans `royal_leap.json`.

### 17 octobre 2026 (suite) : Windleaf, le village et l'arrivée du Raid
**Décisions**
- Plans de l'équipe (village, terrain d'archerie, sentier des ours, repères W1 à W9) : option C, on construit avec le pack Fan-tasy et Ninja Adventure, avec des éléments provisoires que l'équipe remplacera.
- Signification des repères, PROVISOIRE (à confirmer par l'équipe) : W9 portail (arrivée du Raid), W1 place, W2 terrain d'archerie (carte à part), W3 grande maison dans l'arbre, W4 camp du Raid, W5 festin, W6 grotte de l'ours, W7 sentier vers les bois, W8 maison perchée.
- Carte `scenes/maps/windleaf_village.tscn` (plan `tools/layouts/windleaf_village.txt`, 40 x 30 cases) : forêt dense autour, portail en bas, place avec drapeaux et lampadaires, camp du Raid (tentes, feu, soldats), deux maisons dans les arbres, festin. Sorties vers le tournoi (est) et vers les bois (sud-est) fermées en attendant leurs cartes.
- Nouveaux objets : tente, bosquets de pins et de feuillus, souche, rocher, drapeau vert animé (Ninja Adventure, `tools/make_props.py`) ; portail elfique et maison dans l'arbre provisoires (`tools/make_windleaf_placeholders.py`). Lettres du plan : `a h l z d 7 5 I` (voir `build_map.py`).
- Fin de la scène du départ : voyage vers Windleaf (le carton « To be continued » est retiré). Arrivée (`scripts/cutscenes/ch6_arrival.gd`) : carton « Act II - Scene I / The Windleaf Tournament », les jumeaux montent jusqu'à la place, le Raid s'installe au camp.
- Royal Leap : destination « Windleaf village ».

**Pour la suite**
- Pas encore d'eau ni de cascade sur les cartes (le programme de cartes ne sait pas encore les dessiner).
- Cabanes perchées, passerelles, cibles, portail : provisoires, à remplacer par les éléments de l'équipe.

### 17 octobre 2026 (suite) : Windleaf, le terrain d'archerie
**Décisions**
- Carte `scenes/maps/windleaf_archery.tscn` (plan `tools/layouts/windleaf_archery.txt`, 32 x 22 cases), reliée au chemin est du village : clairière avec quatre cibles au fond, grand arbre, auvents et bancs des spectateurs, bannières vertes, drapeaux. Personnages : le villageois de Windleaf (près de l'entrée), le champion (près des cibles), trois spectateurs.
- Nouveaux objets provisoires : cible, auvent, bannière verte (lettres `6 8 9`).
- Chapitre 6, scène 1 (texte de l'équipe) : la première fois sur le terrain, les jumeaux s'avancent vers le villageois (`scripts/cutscenes/ch6_tournament_intro.gd`, `dialogues/ch6_tournament_intro.json`) ; à la fin, la quête `ch6_tournament` commence.
- Royal Leap : destination « Archery ground ».

**Pour la suite**
- Le mini-jeu de tir à l'arc (parler au champion pour commencer).

### 17 octobre 2026 (suite) : le mini-jeu de tir à l'arc
**Décisions**
- Lancé en parlant au champion pendant la quête du tournoi (effet de dialogue `"minigame": "archery"`, réutilisable : il ouvre `scenes/ui/<nom>_game.tscn`).
- Duel au tour par tour, 5 flèches chacun ; viseur en 2 temps (touche d'action : arrêter à gauche-droite, puis tirer en haut-bas) ; points 10, 9, 8, 6, 4, 0 selon l'anneau ; le viseur accélère à chaque flèche ; le champion fait environ 40 sur 50 (difficulté moyenne). Égalité = défaite. Échap : abandonner. Réglages en haut de `scripts/archery_game.gd` (SPEED, SPEED_STEP, CHAMPION_SHOTS).
- Défaite : réplique du champion (texte de l'équipe), on peut réessayer. Victoire : texte de l'équipe, la foule sautille, la doyenne sort de la foule (« Well shot, young ones… »), puis la quête du tournoi est terminée.
- Textes de l'écran : `dialogues/archery.json` (`[PLACEHOLDER]`). Grande cible et flèche provisoires (`tools/make_windleaf_placeholders.py`), sons provisoires du tir et de l'impact (`tools/make_sfx.py`).

**Problèmes rencontrés**
- Après la partie, le mini-jeu (caché mais encore là pendant les dialogues) gardait toutes les touches : le dialogue ne pouvait plus avancer. Il les ignore maintenant dès qu'il est caché.

### 17 octobre 2026 (suite) : menu de test « Aller à… »
**Décisions**
- La touche ² (sous Échap ; F9 aussi, mais sur beaucoup de portables F9 coupe le son) ouvre, seulement quand on lance le jeu depuis Godot, une liste de points de départ (`debug/checkpoints.json`) : choisir un point remet la partie à zéro (`Progress.reset()`), met les quêtes, drapeaux, valeur, objets et cartes visitées de ce moment, et place le joueur sur la bonne carte. Marche aussi depuis la cinématique d'ouverture.
- 9 points pour l'instant : début du jeu, archives, pâtisserie volée, appel du roi, cuisinière, départ, arrivée à Windleaf, tournoi, après le tournoi. Règle (ajoutée à CLAUDE.md) : un point de départ par nouvelle scène.
- La barre de valeur n'affiche plus « +0 » quand la valeur est remise à jour d'un coup.

### 19 octobre 2026 : décoration avec les packs CraftPix, village de Windleaf
**Décisions**
- Nouveaux packs (CraftPix, gratuits) : buissons, forêt magique, zone rocheuse, objets de donjon. Licence : usage permis, même commercial, sans crédit ; redistribution des images interdite. Rangés tels quels dans `assets/craftpix/`, hors de Git (comme Fan-tasy) ; chacun les télécharge (voir README). Le pack d'icônes gothiques (AssetSmithy) n'est pas utilisé : illustrations peintes, pas du pixel art.
- Écartés pour ne pas ajouter de lore : squelettes de dragon, statues, idoles dans les arbres, Ents ; et crânes, pièges, cactus, palmiers, neige, coquillages.
- `tools/make_props.py` crée aussi les objets CraftPix (scènes qui pointent vers les images d'origine, zone d'une planche si besoin, posés sur le bas de leur partie visible, collision facultative pour les petites plantes). 16 objets : méga-arbre, arbre à boules de lumière, petit arbre lumineux, saule, champignons, 3 buissons à fleurs, 2 fougères, 2 râteliers d'armes, étagère de vivres, pile de caisses, sacs, grand tonneau. Lettres du plan : des symboles (`& % * $ + ( ) [ " ' { } = @ ~ 0`, voir `build_map.py`).
- Village de Windleaf : méga-arbre au bout de l'allée nord (à la place de la grande maison provisoire W3), arbres lumineux autour, saules sur les bords, buissons à fleurs le long des chemins, fougères et champignons au pied de la forêt, bivouac au camp du Raid.

- Terrain d'archerie : arbre à boules de lumière derrière les cibles (à la place de la maison provisoire), deux râteliers d'arcs sur la ligne de tir, vivres sous un auvent, tonneau, sacs, pile de caisses, buissons à fleurs à l'entrée, petits arbres lumineux, fougères et champignons au pied de la forêt.

- Chemin des bois des ours (`scenes/maps/windleaf_bear_path.tscn`, plan `tools/layouts/windleaf_bear_path.txt`, 36 x 30 cases), relié à la sortie sud-est du village (W7) : sentier en lacets jusqu'à la clairière de la grotte de l'ours (W6, en haut à droite) ; forêt sombre (ambiance plus foncée) : arbres tordus, arbres blancs dénudés, arbres brûlés, gros rochers, champignons noirs et orange, fougères. Les grands éléments sont tenus à l'écart du sentier pour qu'il reste lisible. Écartées : les grottes en forme de crâne ou de visage (lore). Pas encore d'eau ni de cascade (le programme de cartes ne sait pas les dessiner). Point de départ 10 du menu de test.

- Village de Deervalor (préparatifs de la fête, style Fan-tasy gardé : pas d'arbres magiques) : jardins fleuris devant les maisons, deux petits stands de marché au bord de la place (étagère de vivres, sacs, caisses), râteliers d'armes et grand tonneau à la forge, fougères au pied des haies ; un arbre déplacé pour ne pas cacher un stand.

- Cour du château (les tables de la fête) : massifs de fleurs le long de l'allée centrale, coin fleuri autour de la fleuriste, stand de vivres derrière la boulangère, provisions près des tonneaux, deux arbres et des fougères dans les coins. La place centrale reste dégagée (scène de la pâtisserie).

- Cuisine, rangée (demande de l'équipe : moins chargée) : à gauche le four, les deux placards et le grand tonneau ; au centre deux longues tables avec leurs tabourets (la cuisinière derrière celle de gauche) ; à droite trois étagères de vivres alignées contre le mur du fond. Les petits objets en vrac sont retirés ; une plante en pot et une plante verte dans chaque coin du bas.

**Bilan de la décoration**
- Assets non utilisés : icônes gothiques (pas du pixel art) ; dans les packs CraftPix : cactus, neige, palmiers, fougères arborescentes, coquillages, yourtes, tipis, ponts de lianes (il faudrait de l'eau ou un ravin), pièges, crânes, bannières rouges et bleues, piédestaux, saule et arbres « gazebo », arbres à boules bleues.
- Écartés (lore) : squelettes de dragon, statues, idoles, Ents, grottes en forme de crâne ou de visage.
- Problèmes : style plus détaillé et trait plus épais dans les packs forêt et rochers (gardés pour Windleaf) ; tous les caractères simples des plans en lettres sont maintenant pris (il faudra peut-être des noms d'objets sur plusieurs caractères) ; dans le village de Deervalor, un petit buisson et deux bancs gênent un peu le passage autour de la fontaine (déjà là avant).
- Idées : eau et cascades (programme de cartes à compléter), ponts de lianes au-dessus de l'eau sur le sentier des ours, lumières douces sur les arbres lumineux de Windleaf le soir, hall et salle du trône laissés tels quels (risque de symboles).
- Eau et cascades (sentier des ours, village de Windleaf) : il faudra apprendre au programme de cartes à poser les tuiles d'eau.

### 20 octobre 2026 : quêtes des villageois avec de vraies actions (chapitre 1)
**Décisions**
- Les trois villageois de la cour donnent maintenant une vraie tâche (avant : parler suffisait). Répliques de l'équipe gardées ; répliques ajoutées écrites par Claude (avec accord), à relire dans `docs/dialogues_corrige_claude.docx`.
  - Boulangère : le panier de pain est sur la grande table de la cuisine (aile du château) ; on le pose sur la table de la fête de la cour, les pains y restent.
  - Fleuriste : l'échelle dans la réserve et les rubans dans l'atelier de couture (salles du hall), puis on accroche les guirlandes sur l'arche de la fête (nouvelle, dans la cour). Les guirlandes restent accrochées.
  - Petit garçon : près du puits, des traces de pas mènent au château ; l'épée en bois est dans la salle d'entraînement des gardes (salle du hall), avec les épées d'entraînement. On la lui rapporte.
- Les 6 salles du hall : en haut à gauche salle du conseil (cheminée, tables, bibliothèques), en haut à droite salle des cartes, au milieu à gauche pas touchée (salle de passage), au milieu à droite réserve de la fête, en bas à gauche atelier de couture, en bas à droite salle d'entraînement (râteliers, mannequins).
- Nouveaux outils : `scenes/props/quest_object.tscn` (objet qui apparaît ou disparaît selon des drapeaux : `show_if`, `hide_if`), ligne `;object=` des plans de cartes ; un endroit à fouiller peut demander plusieurs drapeaux (`has_ladder+has_ribbon`). Signal `Progress.flag_changed`.
- Images provisoires (`tools/make_festival_placeholders.py`) : arche, guirlandes, panier et pile de pains, échelle, rubans, rouleaux de tissu, mannequin, épée en bois, traces de pas. À remplacer par de vrais assets.
- Point de départ « 1b. Quêtes des villageois » dans le menu de test.

**Problème rencontré**
- GDScript ne devine pas le type d'une expression qui mélange `and` et une valeur de drapeau (Variant) : écrire `var shown: bool = ...` au lieu de `var shown := ...`.

### 20 octobre 2026 : la cour devient un jardin à la française
**Décisions**
- Nouvelle architecture de la cour d'après le plan de jardin envoyé par l'équipe : grand dallage de pavés (les pavés jaunes de la cuisine, pack Ninja Adventure) entouré d'une haie, quatre massifs en quart de cercle remplis de buis et de fleurs, avec une bordure en pierre (demande de l'équipe : le buis reste à l'intérieur de la bordure, sans déborder), massif rond au centre avec une grande topiaire, arche devant l'entrée du hall, arche de la fête devant la sortie vers le village, pergola avec la table de la fête à gauche (boulangère), coin salon à droite (bancs et table), bandes de pelouse fleurie le long des murs, topiaires en pot aux coins. Le puits reste dans le coin en bas à droite (quête du petit garçon).
- La carte passe de 30 x 20 à 35 x 28 cases (allées plus larges). Les PNJ, les objets et endroits à fouiller des quêtes et la scène de la pâtisserie volée sont replacés.
- Nouveau pack CraftPix « Main Characters Home » (pixel art, cases de 16 px) dans `assets/craftpix/`, hors de Git : haies, pavés, topiaires, pommier, petites fleurs. Le pack « Tropical Medieval City » n'est pas utilisé : dessin lisse en grand format, pas du pixel art (et une statue-visage : lore).
- Programme de cartes : ligne `;garden` suivie d'une 2e grille (haies `h`, massifs de buis et de fleurs bordés de pierre `r`, topiaires `o` `O`, pommier `a`, pergola `P`, fleurs `1` à `4`) ; `;floor=cobble` pour des pavés ronds clairs (pack « Home », essayés puis remplacés par les pavés jaunes dans la cour). Les haies sont dessinées en tuiles de 8 px (`scenes/maps/garden_tileset.tres`) : chaque case de haie est pleine et déborde de 8 px de feuillage sur ses voisines, ce qui donne des bords arrondis et touffus.
- Bordure en pierre : aucun pack n'en a ; image provisoire `assets/placeholders/stone_curb.png` (16 morceaux de 8 px, un par combinaison de voisins), posée tout autour des cases `r`.
- Pergola : image provisoire (`tools/make_festival_placeholders.py`), scène faite à la main (`scenes/props/pergola.tscn`, 4 poteaux, on passe dessous).

**Problèmes rencontrés**
- Les haies du pack sont faites pour des taches de 3 x 3 cases : une haie d'une case de large, découpée en quarts, ne montrait que les bords (trop fine). Solution : la case entière en feuillage plein, et les bords posés autour.
- Avec 1 case d'écart, la haie du cadre et celle des massifs se collaient : il faut au moins 2 cases de dallage entre deux haies.


### 21 octobre 2026 : textes de la cinématique d'ouverture
- Police IM Fell English (style livre ancien, licence libre OFL, `assets/ui/fonts/im_fell_english/`), taille 12, pour les textes de la cinématique seulement ; les dialogues gardent Montserrat.
- Textes en bas de l'écran, centrés, sans le bandeau noir ni contour, avec une ombre légère, affichés d'un coup (plus d'écriture lettre par lettre). Espace / Entrée passe au texte suivant.
- La musique (2 min 05) est calée sur la durée totale de la cinématique : chaque texte reste affiché le temps qu'il mettait à s'écrire en plus de son temps de lecture, pour garder la même durée.

### 21 octobre 2026 : nouvel écran de choix du jumeau
- Écran coupé en deux : à gauche Sol devant un grand soleil (lever de soleil doré), à droite Luna devant un croissant de lune (nuit étoilée). Soleil, lune et halo : images provisoires (`tools/make_twin_choice_placeholders.py`).
- Le jumeau sélectionné est plus grand, flotte doucement sur un halo de lumière, avec des braises (Sol) ou des étoiles (Luna) ; l'autre côté s'assombrit. Petit « pop » quand on change, éclair de lumière et petit saut quand on confirme.
- Question en IM Fell English, noms en Cinzel (doré pour Sol, argenté pour Luna), aide des touches en bas (`hint` dans `dialogues/twin_choice.json`).
- Cour (demande de l'équipe) : la pergola est retirée (le passage vers la table de la fête était presque invisible), la table reste seule dans l'alcôve de gauche ; le coin salon de droite (bancs et table) est remplacé par une grande topiaire. La pergola reste disponible (lettre `P` de la grille jardin).

### 21 octobre 2026 : villageois qui se promènent (Deervalor)
- Les PNJ peuvent se promener tout seuls (`scripts/npc.gd`, réglage `wander_radius`) : pause, coup d'œil autour, marche vers un point au hasard dans un rayon autour de leur place ; ils butent contre les obstacles et s'arrêtent pendant les dialogues, les scènes scriptées, ou quand le joueur vient leur parler.
- Plan de carte : `wander=4` à la fin d'une ligne `;npc=`. Des teintes différentes par villageois ont été essayées puis retirées (rendu bizarre).
- Village de Deervalor : 8 villageois de décor (on ne leur parle pas) qui se promènent autour de la fontaine, devant le marché, dans les rues et près de la forge. Un seul sprite de villageois pour l'instant : d'autres sprites (femme, enfant, vieillard) rendraient le village plus vivant.

### 21 octobre 2026 : corrections (retours de l'équipe)
- Scène de la pâtisserie volée : les jumeaux ne marchent plus en diagonale (l'image tremblait), seulement à l'horizontale et à la verticale ; le compagnon suit derrière le joueur.
- Objets posés sur un meuble (panier de la cuisine, pains sur la table de la fête, rubans de l'atelier) : placés sur la case du meuble, juste devant lui dans l'ordre d'affichage. Le joueur ne passe plus derrière le panier quand il est devant la table.
- Mot affiché à côté d'un endroit à fouiller : réglable (`prompt=` dans une ligne `;search=`) : « Take » pour prendre (panier, échelle, rubans, épée), « Place » pour poser le pain, « Hang » pour accrocher les guirlandes ; « Search » reste pour fouiller (puits, archives). Textes dans `quests.json` (partie « ui »).

### 22 octobre 2026 : retours des collègues
- Terrain d'archerie de Windleaf : les deux petits buissons posés sur le chemin du bas sont retirés ; les deux spectateurs du bas, cachés sous les grands arbres, sont avancés vers le centre.
- Table de la fête (cour) : on pose le pain depuis tous les côtés libres de la table (zone plus grande : `zone=4x4` dans une ligne `;search=`).
- Flèche de guidage pour toutes les quêtes de la démo qui ont un lieu : un guide peut être une liste d'étapes avec des conditions (ex. la quête des villageois guide vers la boulangère, puis la cuisine, puis la table...) ; sur une autre carte, la flèche montre la porte du chemin le plus court, même en passant par plusieurs cartes. Pas encore de guide pour la quête du cyrthantus (lieu pas encore dans la démo).
- Répliques `[PLACEHOLDER]` des villageois (cour de Deervalor, villageois de Windleaf) écrites par Claude à la demande de l'équipe : phrases d'ambiance (fête, tournoi), en modifications suivies dans `docs/dialogues_corrige_claude.docx`. Le villageois de la cour cite maintenant les trois personnes à aider tant que la quête n'est pas finie.
- Textes `[PLACEHOLDER]` de la Royal Leap (tutoriel en 4 étapes et messages du menu, `dialogues/royal_leap.json`) écrits par Claude à la demande de l'équipe.
- Portrait du villageois de Windleaf : il existait déjà, mais le jeu cherche les portraits par le nom affiché, et « Villager » est aussi le nom du villageois de Deervalor. Un dialogue peut maintenant préciser le portrait : `"portraits": {"Villager": "windleaf_villager"}` (fait pour les dialogues du villageois de Windleaf et de la scène du tournoi).
- Bouton d'aide « ? » (sous la boussole, ou touche H) : un panneau qui reprend les messages du tutoriel déjà vus (avec les touches du clavier du joueur) et permet de revoir les visites guidées du panneau des quêtes et du Royal Leap (`scenes/ui/help_panel.tscn`, textes : « help » dans `tutorial.json`). Icône provisoire : `tools/make_help_icon.py`.
- Salle du trône : plus de place devant le roi pour la scène de l'appel (présage puis appel des jumeaux). Les lampadaires du haut sont plus bas et plus écartés ; les sages, le chef du Raid et les jumeaux sont placés un peu plus loin du roi, et le chef du Raid n'est plus caché par la boîte de dialogue.
- Hall de la fresque : un vestibule devant la salle du trône, en haut des escaliers (demande des collègues : l'espace était trop étroit). 6 rangées en plus en haut de la carte (40 x 32 cases), le vestibule fait 7 cases de profondeur et 32 de large (au-dessus des salles latérales) : grande porte au centre, tapis rouge jusqu'à elle, bannières, lampadaires, bancs et plantes. Le mur de la fresque est maintenant un seul mur continu d'un escalier à l'autre, une rangée plus haut que la fresque (avant, il formait une marche) ; les escaliers montent jusqu'en haut de ce mur. Tout le reste du hall est décalé de 6 cases vers le bas (portes, objets des quêtes, scènes de la fresque et du départ).
- Les jumeaux tournent ensemble : quand le joueur est à l'arrêt et se tourne (sur place, ou vers un PNJ à qui il parle), le compagnon se tourne dans la même direction (`scripts/companion.gd`).

### 23 octobre 2026 : nouvelle cuisine du château (pack Pixel Crawler)
- Nouveau pack « Pixel Crawler » (Anokolisa) dans `assets/pixel_crawler/`, hors de Git (voir README). Le pack « Pixel Lands Interiors Demo » (Trislin) est gardé pour plus tard (salons, chambres).
- Cuisine refaite : mur du fond plus haut (4 rangées de plus en haut de l'aile du château, 34 x 17 cases), et contre ce mur le four à pain, la grande cheminée à hotte, le fourneau double, la grande cuisinière et un tonneau ; au milieu un îlot avec évier et la table de travail (le panier de la boulangère) ; en bas un vaisselier, des tonneaux, des sacs et des provisions. La cuisinière se tient devant la cheminée. Les archives et le couloir ne changent pas (seulement décalés de 4 rangées vers le bas).
- Les meubles de cuisine se posent avec la grille de décor (`;garden`) : lettres C, F, S, R, E, V, T, b (voir `tools/build_map.py`).
- Forge du village de Deervalor refaite avec le pack « Pixel Crawler » : établi garni d'outils à gauche du forgeron, four de forge en brique animé (flammes, étincelles, lueur qui vacille) avec son soufflet à droite, enclume avec son établi et son baquet d'eau devant. Le four est une scène faite à la main (`scenes/props/forge_furnace.tscn`). Le râtelier de gauche et deux tonneaux sont déplacés pour laisser passer.

### 27 octobre 2026 : Windleaf réorganisé en 3 zones (d'après les images de l'équipe) — 1. le village
- Village de Windleaf refait (50 x 38 cases) : village rond entouré d'une palissade, au milieu de la forêt. Au centre le puits entouré de fleurs et quatre étals de marché ; quatre maisons au toit de chaume ; en bas à gauche le camp du Raid (deux tentes, feu de camp animé, les quatre soldats) ; en bas à droite un potager ; lampadaires et bannières vertes aux entrées ; villageois qui se promènent ; forêt dense tout autour.
- Les passages sont ceux de l'image : on arrive de Deervalor par le bas (pont sur un ruisseau), la place des jeux est à gauche, la grande forêt (chemin des ours) en haut. La scène d'arrivée du Raid est adaptée (les jumeaux traversent le pont et montent jusqu'au puits, le Raid tourne vers son camp).
- Nouveautés du programme de cartes (grille `;garden`) : `#` palissade, `~` eau (ruisseau, berges posées autour), `=` eau sous un pont, `Y` pont, `q` feu de camp animé, `M` / `N` étals, `v` légumes. L'eau est animée (pack Pixel Crawler).
- Images provisoires : `tools/make_windleaf_village_placeholders.py` (palissade, berges, pont, étals à auvent rayé).
- 2. La place des jeux (terrain d'archerie, 44 x 30 cases) : une clairière clôturée dans la forêt, où l'on entre par la droite (chemin qui vient du village). Cibles en diagonale en haut à gauche, estrade du juge en haut à droite, guirlandes de fanions entre des mâts à bannière verte, aire de tir en terre battue avec la ligne de tir, râteliers d'armes, bancs de spectateurs (pack Pixel Crawler) et spectateurs en bas, petit étal et provisions en bas à gauche. La scène du début du tournoi est adaptée (les jumeaux arrivent par la droite, sans diagonale). Images provisoires : estrade du juge, fanions, ligne de tir.
- 3. La grande forêt (chemin des bois des ours, 30 x 46 cases, plus haute que large comme l'image) : on y entre par le bas, par un portail dans une palissade (bannière verte, lanterne), depuis la sortie du haut du village. Le sentier serpente vers le haut entre de très grands arbres (pack « Home »), des arbres tordus et blancs, des rochers, des troncs couchés, des souches, des buissons sombres, des champignons et des fougères ; des traces de pattes d'ours le jalonnent. En haut à droite, la grotte de l'ours, entourée de rochers. Ambiance plus sombre. Image provisoire : les traces de pattes.
- Brume dans la grande forêt : nouvelles particules d'ambiance « mist » (`scripts/ambient_particles.gd`, ligne `;particles=mist` d'un plan) : de grandes nappes pâles qui dérivent lentement au-dessus des arbres. Image provisoire de la nappe : `assets/placeholders/mist.png`.

### 27 octobre 2026 : nouveau déroulé de Windleaf (chapitres 6-7, décidé par l'équipe) — étape 1 : la journée au village
Déroulé complet prévu : arrivée, le capitaine annonce la nuit au camp → les jumeaux interrogent les villageois sur le cyrthantus (personne n'en a) → la nuit tombe, retour au camp, le soldat ivre (il laisse aussi échapper la mission « rechercher la sorcière ») → le lendemain le soldat ment, le Raid part malgré l'avertissement de la doyenne → les ours déciment le Raid dans la brume, les jumeaux s'échappent → la doyenne demande la lanterne Lumen (chez le forgeron, qui demande de battre le champion au tir à l'arc) et les graines Lumen (chez le marchand de fleurs, payées en Valor) → avec les deux, la doyenne parle de la sorcière et d'Ashenfall → traversée de la forêt dans la brume, éclairée par la lanterne.
- Étape 1 faite : le capitaine parle aux jumeaux à leur arrivée (`dialogues/ch6_arrival_captain.json`) ; quête « Asking Around » : interroger 5 villageois sur le cyrthantus, 2 au village et 3 dans le nouveau **hameau** à l'est (`windleaf_hamlet`, sortie de droite du village : maisons, cabane dans un arbre, mare, potager) ; quête « Back to the Village » : en revenant au village, carton « Night falls » sur fond noir (`scripts/cutscenes/ch6_nightfall.gd`), puis le village de nuit ; quête « Nightfall » : rejoindre le Raid au camp. Tous les textes sont des `[PLACEHOLDER]` écrits par Claude, à remplacer par l'équipe.
- Camp du Raid plus aéré (tentes écartées, une maison retirée, lampadaires reculés) ; on peut parler au capitaine et aux soldats, de jour comme de nuit (`ch6_raid_captain`, `ch6_raid_soldier` : la nuit, les soldats dorment).
- Nouveautés : la nuit (`;night=<drapeau>,<couleur>` dans un plan, `scripts/day_night.gd` : ambiance bleutée, les lampadaires ressortent ; village, hameau, place des jeux et forêt) ; des PNJ présents ou non selon les drapeaux (`show_if=`, `hide_if=` sur une ligne `;npc=` : les villageois rentrent chez eux la nuit) ; menu F9 : compteur d'une quête en cours (`"counts"`).
- Le tournoi ne se lance plus en arrivant sur la place des jeux : il attendra le défi du forgeron (drapeau `ch6_blacksmith_challenge`, étape 6).
- Points de départ F9 : 7b (interroger les villageois), 7b2 (le hameau), 7c (la nuit tombe).
- Étape 2 faite : la nuit au camp. Le soldat ivre (`Raid_soldier_2`, à droite du feu) joue la scène 2 du chapitre 6 de l'équipe (`dialogues/ch6_drunk_soldier.json`), avec 3 répliques `[PLACEHOLDER]` de Claude où la mission « rechercher la sorcière » lui échappe ; les autres (capitaine compris) dorment. Quête « Loose Tongue » : présenter la couronne pendant une réplique verte → la perle est verte, suite de la scène (`ch6_drunk_soldier_crown`). Sans la couronne, on peut lui reparler. Ensuite, carton « The next morning » (`scripts/cutscenes/ch6_morning.gd`) et le village revient de jour, les jumeaux au camp. Points de départ F9 : 7c (la nuit au camp), 7d (le lendemain matin).
- Étape 3 faite : le matin du chapitre 7. Quête « The Morning After » : reparler au soldat, dégrisé (chapitre 7, scène 1 de l'équipe, dans `ch6_drunk_soldier.json`) ; couronne violette → suite (`ch7_sober_soldier_crown`). Ensuite (`scripts/cutscenes/ch7_departure.gd`, `dialogues/ch7_departure.json`, `[PLACEHOLDER]`) : le capitaine annonce le départ, la doyenne descend de la place et prévient que le passage est dangereux en cette saison (attendre le mois prochain) ; le Raid ne l'écoute pas et sort par la route du haut. Quête « Into the Forest » : suivre le Raid dans la forêt. Points de départ F9 : 7d (le soldat dégrisé), 7e (le Raid est parti).
- Étape 4 faite : l'attaque des ours dans la grande forêt (`scripts/cutscenes/ch7_bear_attack.gd`). Les jumeaux rattrapent le Raid dans la brume ; trois ours surgissent de la forêt (« What's happening? » / « Run! », texte de l'équipe) et attaquent le Raid (les soldats disparaissent) ; « The Raid... » / « We have to get out of here! ». Puis la fuite (quête « Run! ») : le joueur doit redescendre le sentier jusqu'au portail ; les ours suivent exactement son chemin, un peu moins vite que lui ; s'ils le rattrapent, écran noir et la fuite recommence. Ours provisoire au format des personnages : `tools/make_bear_placeholder.py` → `assets/placeholders/bear_*_40x48.png`, `scenes/characters/bear_frames.tres` (à remplacer par un vrai sprite). Point de départ F9 : 7f.
- Étape 5 faite : la doyenne et la lanterne Lumen. En sortant de la forêt, la doyenne attend les jumeaux en haut du village (« Quickly. Follow me. ») et les emmène sur la place (`scripts/cutscenes/ch7_elder_rescue.gd`) ; elle leur demande la lanterne et les graines Lumen (quête « The Lumen Lantern », 2 objets). Graines : chez le marchand de fleurs du marché, pour 20 Valor (la **Valor se dépense** : effet `"spend_valor"` et condition `"valor_at_least"` dans les dialogues). Lanterne : chez le forgeron (nouvelle forge en haut à droite de la place, à la place d'une maison) ; il demande de battre le champion au tir à l'arc (le tournoi se lance alors sur la place des jeux) ; après la victoire, il donne la lanterne. Retour à la doyenne : chapitre 7, scène 2 de l'équipe (Ashenfall, la princesse, la guérisseuse Agatha appelée sorcière) ; couronne verte → quête « Through the Mist » (traverser la forêt, étape suivante). Textes `[PLACEHOLDER]` de Claude pour la doyenne, le marchand, le forgeron ; dans les textes de l'équipe, « We met at the tournament » et « We should find the Raid / Yes. Let's go. » sont remplacés par des `[PLACEHOLDER]` (le tournoi a maintenant lieu après l'attaque). Un villageois qui se promenait à côté de la doyenne « volait » la conversation : son point de promenade est déplacé. Points de départ F9 : 7g, 7h, 8, 9, 10 (les anciens 8, 9, 10 ne correspondaient plus au déroulé).
- Étape 6 faite (fin de la démo) : la traversée de la grande forêt (`scripts/cutscenes/ch7_cross_forest.gd`, quête « Through the Mist »). Toute la grande forêt est sous une brume épaisse et uniforme (ligne `;fog=` d'un plan, `scripts/forest_fog.gd`, `scenes/maps/forest_fog.gdshader` : un voile qui ne réagit pas aux lumières, à la place des nappes « mist »), avec un cercle plus clair autour des jumeaux, en gros pixels et par paliers ; quand ils allument la lanterne, le cercle s'agrandit et la route devient bien visible autour d'eux (essais écartés : un voile opaque qui se dissipe pour de bon, puis des nappes plus nombreuses, trop chargées). Quatre ours rôdent dans la brume à côté du sentier et s'enfuient quand les jumeaux approchent avec la lanterne. En haut du sentier : courte scène, carton « To be continued... », puis retour à la cinématique du début (nouvelle partie). Textes `[PLACEHOLDER]` de Claude. PRD mis à jour avec le nouveau déroulé de Windleaf. Point de départ F9 : 11.

### 28 octobre 2026 : premier sprite généré avec PixelLab, l'ours
- L'ours provisoire (carré dessiné par `tools/make_bear_placeholder.py`) est remplacé par un ours généré avec PixelLab (mode standard, modèle « bear », 4 directions, marche « walk-4-frames ») : `assets/characters/bear_walk_56x56.png` (4 lignes gauche, droite, haut, bas x 4 images) et `assets/characters/bear_idle_56x56.png`.
- Exception au format des personnages : **cases de 56 x 56** (l'ours de profil fait 47 px de large, il ne tient pas dans 40 x 48). `scenes/characters/bear_frames.tres` découpe les nouvelles planches. Les pattes sont calées sur la même ligne que l'ancien placeholder (bas des pattes à la ligne 47 de la case), rien à changer dans `npc.tscn` ni dans les cinématiques.
- Les anciennes images `assets/placeholders/bear_*_40x48.png` ne sont plus utilisées (gardées pour l'instant).
- Coût : 5 générations (1 pour l'ours, 1 par direction de marche). Le compte d'essai ne lance qu'une direction à la fois.

### 29 octobre 2026 : tuiles provisoires refaites avec PixelLab
- Nouvelles versions générées avec PixelLab (en partant des anciens dessins pour garder la forme et la place), rangées sous les **mêmes noms** dans `assets/placeholders/` : aucune carte ni scène à changer.
  - `festival_arch.png` (arche de la fête, vrai bois) et `garlands.png` (guirlandes de feuillage, lys blancs et fleurs roses), mêmes tailles, poteaux au même endroit (collisions inchangées).
  - `treehouse.png` (maison dans l'arbre du hameau de Windleaf), même taille.
  - `castle_placeholders.png` : seulement les tuiles 7, 8, 9 (muraille du royaume : créneaux, mur, bas), briques plus nettes ; la bande foncée du bas est celle de l'ancienne version. Les tuiles se raccordent.
  - `stone_curb.png` (bordure des massifs de la cour) : mêmes 16 morceaux et mêmes bords foncés (raccords inchangés), avec une texture de pierre générée posée à l'intérieur.
  - `ribbon.png` (25 x 12 au lieu de 18 x 12), `bread_basket.png` (18 x 13), `bread_pile.png` (30 x 11). Les objets se posent avec `texture` + `lift` (`scripts/quest_object.gd`), une petite différence de taille ne change rien.
- **Attention** : relancer `tools/make_placeholders.py`, `tools/make_festival_placeholders.py` ou `tools/make_windleaf_placeholders.py` écraserait ces nouvelles images avec les anciens dessins.
- Coût : 13 générations (dont 4 essais écartés : muraille au fond transparent, premiers panier et pain trop grands).

### 5 novembre 2026 : nouvelle doyenne et forgeron de Windleaf (planches de l'équipe)
- **Doyenne** : nouvelle planche de l'équipe (vieille femme elfe aux cheveux gris), à la place du vieil homme barbu (le problème noté plus haut est réglé). Mêmes noms de fichiers (`assets/characters/elder_*_40x48.png`, portrait `elder.png`) : toutes les scènes où elle apparaît en profitent. Convertie à 40 px de haut. Planches d'origine dans `assets/characters/sources/elder/` (l'ancienne `elder_walk2.png` est retirée).
- **Forgeron de Windleaf** : nouveau personnage `windleaf_blacksmith` (elfe au marteau), avec son portrait ; 42 px de haut. Planches d'origine dans `assets/characters/sources/windleaf_blacksmith/`. Sur la carte, le PNJ s'appelle maintenant `Windleaf_blacksmith` (la flèche de la quête « The Lumen Lantern » est mise à jour) ; son dialogue utilise son propre portrait (`"portraits"`).

### 5 novembre 2026 : musiques par carte
- Nouveau gestionnaire de musique `scripts/music.gd` (autoload `Music`) : un morceau par carte (tableau `MAP_MUSIC` en haut du script), fondu enchaîné de 1,5 s quand on change de lieu, pas de coupure quand deux cartes ont la même musique ; les morceaux bouclent. `map.gd` demande la musique de la carte à l'arrivée.
- Morceaux de l'équipe copiés dans `assets/audio/music/` : `deervalor_castle.mp3` (« deervalor castle option 1 » : toutes les cartes de Deervalor), `windleaf.mp3` (« windleaf soundtrack » : village, hameau, place des jeux), `windleaf_forest.mp3` (« windleaf option 2 » : grande forêt), `the_end.mp3` (« the end soundtrack » : quand les jumeaux sortent de la forêt, jusqu'au carton de fin). La cinématique d'intro coupe la musique en fondu (elle a la sienne).
- Les autres morceaux (Sunfell, Ashenfall, FlouderLand, Abyss, Whispering Forest) sont hors démo : pas copiés.

### 5 novembre 2026 : le petit garçon de la cour
- Le petit garçon de la cour (`Little_boy`) a maintenant sa propre planche (planches de l'équipe « jeune villageois ») et son portrait (« The boy ») : `assets/characters/little_boy_*_40x48.png`, `scenes/characters/little_boy_frames.tres`, portrait `little_boy.png`. 30 px de haut (les jumeaux font 36 px). Avant, il utilisait le sprite d'un villageois adulte, sans portrait.

### 5 novembre 2026 : passants de Deervalor, garde et noble du château
- Nouveaux personnages (planches de l'équipe, PNJ sans dialogue) : villageoise (`villager_woman`, 40 px, avec son portrait « Woman villager »), noble (`noble`, 42 px) et garde en armure rouge (`castle_guard`, 42 px). Le noble et le garde sont inspirés des voix off (clin d'œil).
- Village de Deervalor : les 8 passants (tous le même homme avant) sont maintenant 3 hommes, 3 femmes et 2 enfants (planche du petit garçon). Cour : 3 passants de plus (2 femmes, 1 homme ; pas d'enfant, pour ne pas le confondre avec le petit garçon de la quête), loin des personnages de quête. Hall de la fresque : le garde en faction à gauche de la porte de la salle du trône, le noble qui attend dans le vestibule.
- `tools/convert_sheet.py` : une planche de marche carrée dont les rangées se touchent complètement (une seule « rangée » trouvée) est maintenant découpée en 4 bandes égales (avant, elle était prise pour une planche d'attente : personnages minuscules). Les anciennes planches donnent le même résultat.
- Cuisinière : nouvelle planche de marche de l'équipe (« Planche de sprites du cuisinier 4×4-3 ») à la place de l'ancienne (`assets/characters/sources/cook/cook_walk.png` → `cook_walk_40x48.png`, 42 px). L'attente ne change pas.

### 10 novembre 2026 : inventaire, carte, boutons et Valor (demande de l'équipe, 6 phases) — phase 1 : la Valor devient une ressource
Décisions de l'équipe : pas de vente d'objets (seulement « Use ») ; le joueur apprend à utiliser « Use » pour chaque objet utilisable ; un passage fermé se **paie une fois** et reste ouvert ; chaque voyage du Royal Leap coûte ; les graines Lumen se comptent ; le tableau mural de la carte reste en décor mais n'affiche plus rien (la carte se trouve dans la même salle) ; ramasser un objet rapporte de la Valor.
- **Un seul endroit gère la Valor** : `scripts/progress.gd` (`add_valor`, `spend_valor`, `can_afford`, signal `valor_changed`). Plus de maximum (100) ni de seuil de fin (70).
- **Tous les montants sont dans `dialogues/economy.json`** (valeurs provisoires) : récompenses des quêtes (`quest_rewards`), objet ramassé (`pickup_reward`), prix des passages (`gate_costs`), prix des voyages (`royal_leap_costs`), prix des achats (`prices`). Les champs `valor` / `required_valor` de `quests.json` et `valor` de `royal_leap.json` sont retirés.
- **Passages** (`scripts/valor_gate.gd`) : quand le joueur s'y présente avec assez de Valor, le prix est dépensé et le passage s'ouvre pour de bon (drapeau `gate_open_<quête>`, `Progress.open_gate`) ; sinon message « You need 15 Valor ». Un passage dont la quête est déjà terminée est ouvert.
- **Royal Leap** : chaque voyage est payé (la question de confirmation affiche le prix).
- **Dialogues** : `"valor_at_least"` et `"spend_valor"` acceptent le nom d'un prix d'`economy.json` (ex. `"lumen_seeds"`), et `{price:lumen_seeds}` dans un texte affiche ce prix (marchand de fleurs).
- **Affichage en haut à droite** : une icône (étoile dorée, `assets/ui/valor_icon.png`, dessinée par `tools/make_ui_icons.py`) suivie du nombre ; quand la Valor change, le nombre défile par entiers, fait un petit saut d'un pixel, et « +12 » (doré) ou « -15 » (rouge) apparaît dessous.
- À surveiller (équilibrage) : la Valor pouvant tomber bas, un joueur qui abuse du Royal Leap pourrait ne plus avoir les 20 Valor des graines Lumen. « +2 par objet ramassé » était prévu mais jamais appliqué : il le sera avec l'inventaire (phase 2).

### 10 novembre 2026 : phase 2 — l'inventaire
- **Nouvel autoload `Inventory`** (`scripts/inventory.gd`) : le seul endroit qui gère les objets (`add_item`, `remove_item`, `has_item`, `get_count`, `can_use`, `use_item`, signaux `changed` et `item_used`, `to_dict` / `from_dict` pour une future sauvegarde). `Progress` ne garde plus de liste d'objets.
- **Objets décrits dans `dialogues/items.json`** : nom, description, icône, `stackable`, `usable`, `announce` (bandeau « Item found »), `pickup_reward` (Valor en le ramassant, montant dans `economy.json` : enfin appliqué). Objets : couronne de Lily, panier de pain, échelle, rubans, épée de bois, épées, lanterne Lumen, graines Lumen (elles se comptent : le marchand en donne 3).
- **Écran** `scenes/ui/inventory.tscn` (`scripts/inventory_screen.gd`) : grille à gauche, fiche à droite (image, nom, quantité, description, bouton « Use » grisé quand l'objet ne peut pas servir ici), touches en bas ; jeu en pause. Clavier (I pour ouvrir/fermer, flèches, touche d'action), souris (clic sur un objet, clic sur « Use »), manette. Pas de vente (décision de l'équipe).
- **Touches** : nouvelle action `inventory` (touche I, bouton X de la manette). Commandes manette ajoutées à toutes les actions : stick gauche / croix (déplacement), A (action), B (fermer), Y (couronne), X (inventaire), Select (quêtes), Start (aide), RB (Royal Leap).
- **Quêtes branchées** : effets de dialogue `"add_item"` et `"remove_item"`. Panier, échelle, rubans, épée de bois : ajoutés quand on les prend, retirés quand on les pose / accroche / rend. Épées : ajoutées à la forge. Les drapeaux `has_...` restent (ils cachent les objets du décor déjà pris).
- **« Use »** : l'inventaire demande aux nœuds du groupe `item_user` (`can_use_item`, `use_item`). Premier objet utilisable : la **lanterne Lumen** dans la grande forêt. Elle ne s'allume plus toute seule : le joueur doit ouvrir l'inventaire et faire « Use » (une graine est consommée) ; tant qu'elle est éteinte, il ne peut pas avancer et un message le lui rappelle. La carte suivra en phase 3.
- Bouton de l'inventaire en haut à gauche (icône provisoire, refaite en phase 4). Icônes provisoires des objets : carrés de couleur 16 x 16, `tools/make_item_placeholders.py` → `assets/placeholders/item_<id>.png`.
- Menu F9 : `"items"` remplit l'inventaire, `"item_counts"` donne les quantités.
- Idée de l'équipe à étudier : un petit système de « farm » pour gagner indéfiniment un peu de Valor (évite de rester bloqué sans Valor).
- **Inventaire en livre** (demande de l'équipe) : l'écran est maintenant un livre ouvert (`assets/ui/inventory_book.png`, généré avec PixelLab, pixels parasites retirés) : page de gauche avec le titre et une grille de 3 x 3 emplacements dessinés sur la page, page de droite avec l'objet en grand, son nom, sa description et le bouton « Use » ; encre brune et rouge. Le livre monte de quelques pixels en apparaissant.
- **Vraies icônes des objets** (PixelLab, 24 x 24) dans `assets/ui/items/<id>.png` : couronne, panier de pain, échelle, rubans, épée de bois, épées, lanterne, graines, carte. Les carrés de couleur provisoires et `tools/make_item_placeholders.py` sont retirés. Coût : 11 générations (dont 2 essais en 16 x 16, trop petits).
- À savoir : la grille tient 9 objets (assez pour la démo) ; au-delà il faudra des pages ou un défilement.

### 11 novembre 2026 : phase 3 — la carte du royaume dans l'inventaire
- La carte est un **objet à trouver** (`kingdom_map`, icône PixelLab) : posée sur la table de la petite salle de droite du hall de la fresque, juste sous le tableau. On la prend (« Take », dialogue `ch1_take_map`, `[PLACEHOLDER]`) : elle entre dans l'inventaire (+2 Valor).
- **Quête « Finding Your Way »** : « Find the kingdom map in the fresco hall », puis « Open your inventory and use the map ». Elle se termine quand on referme la carte la première fois. Les passages du hall restent fermés jusque-là, comme avant ; le Royal Leap reste bloqué pendant la quête.
- **Même mécanique de tutoriel** : en prenant la carte, le message « Press I to open your inventory » ; à la première ouverture de l'inventaire avec la carte, le projecteur montre la grille puis le bouton « Use » (`inventory_steps` de `tutorial.json`, drapeau `tutorial_inventory_tour`) ; à la première utilisation, l'encadré de la carte (texte mis à jour, `[PLACEHOLDER]`).
- **« Use » sur la carte** l'ouvre n'importe où (hors dialogue et scène scriptée), avec le repère « You are here » sur le lieu où l'on est (`map_places` dans `kingdom_map.json` ; pas de repère à Windleaf). La vue de la carte fait maintenant partie de l'interface (ajoutée par `progress.gd`).
- **Le tableau mural** reste en décor mais n'affiche plus rien (`scripts/wall_map.gd` réduit à un décor).
- Aide (touche H) : nouveau sujet « Inventory ». `tools/build_map.py` : une image d'objet peut venir d'ailleurs que `assets/placeholders/` (ex. `ui/items/kingdom_map`).
- Points de départ F9 : la carte est dans l'inventaire dès que sa quête est terminée.

### 11 novembre 2026 : phase 4 — les 4 boutons en haut à gauche
- Nouveaux boutons de 20 x 20 (au lieu de 22 x 24), dans l'ordre : Quests, Royal Leap, Inventory, Help ; 2 pixels d'écart (colonne de 86 pixels de haut). Un cadre bleu-gris foncé aux coins arrondis, contour noir ; au survol (et quand on clique), contour doré et fond un peu plus clair. Le Royal Leap reste terne tant qu'il n'est pas débloqué.
- Symboles de 16 x 16 faits avec PixelLab (4 générations) : parchemin à sceau rouge, boussole, sac à dos, point d'interrogation doré ; gardés dans `assets/ui/buttons/sources/`. Les boutons sont assemblés par `tools/make_ui_icons.py` → `assets/ui/buttons/<nom>_normal.png` / `_hover.png`.
- Le bouton Inventory ouvre l'inventaire (comme la touche I). L'icône de la Valor (étoile dorée) était déjà dans ce style.

### 11 novembre 2026 : phase 5 — le tutoriel de la Valor
- La première fois que le joueur bute contre un passage fermé (normalement l'entrée des archives, pendant la première quête), le jeu se met en pause et un projecteur éclaire le compteur de Valor en haut à droite : 3 étapes (ce qu'est la Valor et où la voir, comment en gagner, comment la dépenser), `valor_steps` de `tutorial.json`, textes `[PLACEHOLDER]`. Une seule fois (drapeau `tutorial_valor_tour`). Ensuite, seul le message « You need 15 Valor to go further » s'affiche.
- Le petit message de la première Valor gagnée (`hints.valor`) est mis à jour (`[PLACEHOLDER]`) : il parlait encore d'une jauge à remplir.
- Menu F9 : les nouveaux tutoriels sont marqués « déjà vus » partout, sauf au point 1 (début du jeu).

**Reste provisoire après les 5 phases** (inventaire, carte, boutons, Valor) :
- Textes `[PLACEHOLDER]` : descriptions des 9 objets ; « You can't use this here. » ; « Open your inventory (I) and use the Lumen Lantern. » ; « You spent {0} Valor. The way is open. » ; les 2 répliques en prenant la carte ; le message « Press I to open your inventory » ; les 2 étapes du tutoriel de l'inventaire ; l'encadré de la carte ; les 3 étapes du tutoriel de la Valor ; le message de la première Valor gagnée.
- Textes écrits par Claude, à valider : noms des objets (Bread Basket, Ladder, Ribbons, Wooden Sword, Swords, Kingdom Map), objectifs de la quête de la carte, « Cost » dans le Royal Leap.
- Montants de Valor : tous dans `dialogues/economy.json` (valeurs provisoires).
- Icônes : faites avec PixelLab (objets, boutons, livre) ; l'étoile de la Valor dessinée par Claude. À remplacer si l'équipe veut ses propres dessins.
- 12 novembre 2026 : textes de l'inventaire, de la carte et de la Valor proposés par Claude puis validés par l'équipe (nouvelle règle de CLAUDE.md) : descriptions des 8 objets (la couronne garde la description de l'équipe), messages « You can't use that here », rappel de la lanterne, passage payé, ours, répliques en prenant la carte, tutoriels de l'inventaire, de la carte et de la Valor. Plus aucun `[PLACEHOLDER]` dans ces textes.

### 12 novembre 2026 : version web pour les testeurs (itch.io)
- Modèles d'export de Godot 4.7.2 installés (téléchargés depuis le miroir officiel de Godot). Réglages d'export dans `export_presets.cfg` (hors de Git) : préréglage « Web », sans threads (marche sur itch.io sans réglage spécial), version « release » (pas de menu de test F9). Les textes `dialogues/*.json` sont inclus ; le pack Ninja Adventure complet, les planches d'origine des personnages, `tools/`, `docs/` et `debug/` sont exclus (173 Mo → 39 Mo de données).
- Fabriquer la version web : `godot --headless --path . --export-release "Web" build/web/index.html`, puis zipper le contenu de `build/web/` (fichier `build/sol_luna_web.zip`, environ 46 Mo). `build/` est hors de Git et ignoré par Godot (`build/.gdignore`).
- Vérifié : le jeu se lance dans un navigateur (intro, choix du jumeau, hall) ; la nuit, la brume, la lanterne et l'inventaire rendent comme dans l'éditeur avec le rendu « Compatibility » utilisé sur le web.
