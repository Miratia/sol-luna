# Présentation « Dev Update » : The Sun and The Moon's Quest

Deck de slides web piloté par la voix (Chrome), avec le clavier en secours.
Un seul fichier : `index.html`. Les images et vidéos vont dans `assets/`.

## Lancer

Le micro ne fonctionne pas bien en ouvrant le fichier directement (`file://`) : il faut un petit serveur local.

- **Le plus simple** : double-cliquer sur `lancer.bat` (ouvre Chrome et garde le serveur ouvert).
- **À la main**, dans un terminal placé dans `presentation/` :

```powershell
python -m http.server 8000
```

Puis ouvrir dans **Chrome** : <http://localhost:8000/>
Pour répéter avec le panneau de debug affiché en permanence : <http://localhost:8000/?test>

Au premier lancement, Chrome demande l'autorisation du micro : cliquer sur « Autoriser ».
La reconnaissance vocale de Chrome passe par les serveurs de Google : **il faut une connexion internet** pour la voix. Sans internet, le clavier marche toujours (le point devient rouge).

Astuce : l'adresse garde le numéro de la slide (`#7`). Recharger la page (F5) revient donc à la même slide.

## Raccourcis clavier

| Touche | Action |
|---|---|
| `→`, `Espace`, `PageDown`, `Entrée` | slide suivante (marche avec une télécommande de présentation) |
| `←`, `PageUp`, `Retour arrière` | slide précédente |
| `Début` / `Fin` | première / dernière slide |
| `M` | couper / réactiver le micro |
| `D` | afficher / masquer le panneau de debug |
| `F` | plein écran |

Le petit point en bas à droite : **vert** = le micro écoute, **gris** = micro coupé, **rouge** = erreur (micro refusé, pas d'internet, ou navigateur autre que Chrome).

Le panneau de debug (pour la régie, jamais visible du public sauf si on l'affiche) montre :
la partie et l'intervenant en cours (et le suivant quand la partie change), le numéro de slide,
les mots attendus pour la slide suivante (ou « CLAVIER (régie) »), l'état du micro et la dernière phrase entendue.

## Comment marche la voix

- Le deck n'écoute **que les mots de la slide suivante**. Il n'avance que d'une slide à la fois et ne recule jamais par la voix.
- Chaque slide a une liste de synonymes : la slide avance dès que **l'un d'eux** est entendu, n'importe où dans la phrase.
- Le mot doit être **entier**, avec le pluriel en -s/-x accepté. Majuscules et accents ne comptent pas.
- Après chaque changement de slide, la voix est ignorée pendant 2,5 s (anti-rebond).
- Les slides 0 à 2 n'avancent qu'au clavier (`motCle: null`) : c'est la régie qui donne le top.
- Pendant le motion design (slide 2), la voix est en pause ; elle reprend à la fin de la séquence.

| Slide | Partie | Déclenchement |
|---|---|---|
| 0 Titre | Introduction | clavier |
| 1 « De ça… » (le premier output du jeu) | Introduction | **clavier (régie)** |
| 2 « …à ça » (motion design, avec la musique) | Introduction | **clavier (régie)** |
| 3 Contexte | Partie 1 | voix : « contexte » |
| 4 Beat sheet (les 10 beats du scénario) | Partie 1 | voix : « beat sheet » (aussi « bit sheet ») |
| 5 Travail d'équipe | Partie 2 | voix : « coordination », « organisés » |
| 6 Game design | Partie 3 | voix : « workflow » |

Sur les slides 3 à 6, les blocs apparaissent tout seuls l'un après l'autre (environ 0,4 s d'écart) : aucun déclencheur à prévoir.

### Changer un mot-clé, un intervenant ou un texte

Tout est en haut de `index.html`, dans le tableau `SLIDES` :

```js
{ type: "equipe", motCle: ["coordination", "organisés"], ... }   // synonymes
{ type: "archive", motCle: null, ... }                          // clavier uniquement
{ partie: "Partie 1 — Contexte", intervenant: "Fitia", ... }    // sur la 1re slide d'une partie
```

Pour voir ce que Chrome entend vraiment, appuyer sur `D` (ou ouvrir avec `?test`) et regarder la ligne « entendu ».
Éviter les mots très courants : le deck n'écoute que la slide suivante, mais un mot qu'on dit souvent peut faire avancer trop tôt.

## Lien itch.io et QR code

Dans `index.html`, tout en haut du script : `const ITCH_URL = "https://miratia.itch.io/the-smq";` La page étant protégée, le mot de passe (`ITCH_MOT_DE_PASSE`, juste en dessous) est affiché à côté du QR code ; le mettre à `""` pour le masquer. Le QR code (slide 6, en bas à droite) est généré automatiquement (bibliothèque qrcode.js chargée depuis internet ; sans internet, l'adresse reste affichée en texte).

## Médias à fournir dans `assets/`

Tant qu'un fichier manque, la slide affiche un cadre avec le nom attendu : rien ne plante.
Les vidéos se lancent toutes seules en boucle et sans son, sauf `motion_demo.mp4` (avec le son, une seule fois).

| Fichier | Slide | Conseil |
|---|---|---|
| `premiere_frame.mp4` | 1 « De ça… » | **fourni** : le premier output du jeu filmé au téléphone (vertical, son coupé dans le deck) |
| `motion/…` | 2 « …à ça » | les clips du motion design, **tournés dans le jeu** (voir la section suivante) |
| `motion_demo.mp4` | 2 « …à ça » | copie de secours **générée** par `render_motion.py` |
| `equipe_miratia.png`, `equipe_fitia.png`, `equipe_roja.png` | 3 et 5 | facultatif : photo ou avatar pixel, carré. Sans fichier, les initiales s'affichent dans un médaillon. Un rôle ou des tâches peuvent être ajoutés sous chaque nom (`role`, `taches` dans `SLIDES`) |
| `livre_basile.png` | 3 Contexte | facultatif : sans lui, une couverture de livre ancien est dessinée |

**Logos des outils (slides 5 et 6), tous facultatifs** : sans logo, le nom de l'outil est écrit en texte stylisé.
`logo_godot.png`, `logo_claude_code.png`, `logo_hero_forge.png`, `logo_gpt_sol_astra.png`, `logo_itch_io.png`,
`logo_opengameart.png`, `logo_craftpix.png`, `logo_pixellab.png`, `logo_pixabay.png`, `logo_drive.png`, `logo_outlook.png`, `logo_docs.png`
(PNG à fond transparent, environ 30 px de haut).

Formats acceptés : `.png`, `.jpg`, `.gif`, `.webp` pour les images ; `.mp4`, `.webm` pour les vidéos.

## Motion design de la slide 2 (« …à ça »)

La slide 2 joue une bande-annonce animée d'environ 30 s, avec la musique :
le monde → les héros → la couronne (flash vert puis violet) → montée rapide → titre.

- **Le déroulé** (ordre, durées, textes, mouvements de caméra) est dans `motion.json`. On peut le modifier sans toucher au code.
- **Les images** vont dans `assets/motion/`. Un plan dont le fichier manque est simplement **sauté**.
- Pendant la séquence, la **voix est en pause** (la musique ne fait pas avancer) ; elle reprend à la fin.
- `→` pendant la séquence : on passe à la slide 3 (la musique s'arrête).
- Dans le panneau de debug (`D` ou `?test`) : le plan en cours, le temps, et les plans sautés.

**Les clips sont tournés dans le jeu lui-même**, par Godot, sans rien filmer à la main :

```powershell
python presentation/capture/monter.py
```

(à lancer depuis la racine du projet ; ajouter `--retourner` pour tout retourner après un changement dans le jeu).
`capture/film_trailer.gd` place la partie à un moment de l'histoire (comme le menu F9), fait marcher les jumeaux,
avance les dialogues et présente la couronne, pendant que chaque image est enregistrée (jeu ×5, puis ×6 en 1920 × 1080, pixels nets).
`capture/monter.py` choisit ensuite les passages (tableau `MONTAGE`) et écrit les clips ci-dessous.
Pour changer un plan : modifier ses étapes dans `PLANS` (film_trailer.gd) ou ses images de début et de fin dans `MONTAGE` (monter.py).

| Fichier dans `assets/motion/` | Plan | Conseil |
|---|---|---|
| `musique.mp3` | toute la séquence | **composée** par `capture/composer_musique.py` (voir plus bas) ; peut être remplacée par un autre .mp3 |
| `deervalor.mp4` | la ville peinte de la cinématique d'ouverture | |
| `fresque.mp4` | Auberon et Lily, la légende officielle | |
| `chateau.mp4` | la salle du trône | |
| `choix.mp4` | l'écran du choix du jumeau : Sol, puis Luna, puis Sol | |
| `heros.mp4` (ou `.png`) | Sol et Luna en mouvement dans la cour | |
| `exploration.mp4` (ou `.png`) | exploration | |
| `couronne_verte.mp4`, `couronne_violette.mp4` | la perle verte (la doyenne dit vrai), puis violette (le villageois ment) | |
| `plan_01` à `plan_08` (`.mp4` ou `.png`) | montée rapide, plans de 1 s puis 0,5 s | |

Les captures sont agrandies sans lissage : les prendre en taille de jeu ×N (320 × 180, 640 × 360, 1280 × 720…).
Les clips `.mp4` sont lus sans leur son (seule la musique s'entend).

**La musique** est une composition originale, synthétisée par `capture/composer_musique.py` (rien n'est téléchargé) :
bande-annonce épique en ré mineur à 120 BPM, avec cuivres graves sur chaque carton, tambours qui s'intensifient, ostinato de cordes,
cloche sur la couronne (claire pour le vert, dissonante pour le violet), montées de tension et gros impact sur le titre.
Elle se cale toute seule sur `motion.json` : après avoir changé le déroulé, relancer

```powershell
python presentation/capture/composer_musique.py
```

**Copie de secours en vidéo.** Une fois les images en place, dans `presentation/` :

```powershell
python render_motion.py
```

Le script écrit `assets/motion_demo.mp4` (1920 × 1080, environ 35 s de calcul), à partir des mêmes fichiers et du même `motion.json`.
Il faut Python avec Pillow, et ffmpeg (celui du module `imageio-ffmpeg` suffit). Les textes y utilisent les polices installées sur le PC (Cinzel si elle est installée).
Pour lire cette vidéo au lieu de l'animation : ouvrir <http://localhost:8000/?video>, ou mettre `MOTION_MODE = "video"` en haut de `index.html`.
Si `motion.json` est illisible, le deck lit automatiquement la vidéo.

## À compléter avant la présentation

- Les intervenants de chaque partie (`intervenant: "[À COMPLÉTER]"`, visibles seulement dans le panneau de debug).
- Le chiffre clé de la slide 5 (103 tâches, 42 % terminées) vient du fichier de suivi à la date de sa dernière mise à jour.

## Polices

Cinzel (titres), Press Start 2P et VT323 (labels pixel), chargées depuis Google Fonts. Sans internet, le navigateur prend une police de secours : tout reste lisible.
