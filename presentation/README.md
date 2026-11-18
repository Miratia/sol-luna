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
- Le mot doit être **entier** : « conte » ne se déclenche pas sur « raconte » ni sur « contexte ». Le pluriel en -s/-x est accepté (« outil » marche pour « outils »). Majuscules et accents ne comptent pas.
- Après chaque changement de slide, la voix est ignorée pendant 2,5 s (anti-rebond).
- Les slides marquées « clavier » (`motCle: null`) n'avancent qu'au clavier : c'est la régie qui donne le top.

| Slide | Partie | Mots pour y arriver |
|---|---|---|
| 0 Titre | 1 Introduction | clavier |
| 1 « De ça… » (jour 1) | 1 | passé, passer |
| 2 « …à ça » (motion design, avec le son, flash) | 1 | **clavier (régie)** |
| 3 L'équipe | 2 Contexte | équipe, présente |
| 4 Le texte source | 2 | conte, Basile, texte |
| 5 Réécriture féministe | 2 | féministe, féminisme |
| 6 Légende vs vérité | 2 | légende, officielle |
| 7 Le lore, avant/après | 2 | version, retravaillé |
| 8 Le tableau de suivi | 3 Travail d'équipe | excel, tableau, coordonné |
| 9 Qui a fait quoi | 3 | rôle, rôles, qui a fait |
| 10 Les outils | 3 | outils, outil |
| 11 Le workflow | 4 Game design et workflow | workflow, étapes, chaîne |
| 12 Étape personnages | 4 | personnages, personnage |
| 13 Étape décors | 4 | décor, décors, tuiles |
| 14 Étape sons | 4 | sons, son, musique |
| 15 Étape intégration | 4 | Godot, intégration, code |
| 16 À vous de jouer (QR) | 4 | jouer, démo |
| 17 Pas encore fini | 4 | terminé, revoir, reste |
| 18 Merci, questions | 4 | merci, questions |

### Changer un mot-clé, un intervenant ou un texte

Tout est en haut de `index.html`, dans le tableau `SLIDES` :

```js
{ type: "legend", motCle: ["légende", "officielle"], ... }   // synonymes
{ type: "film", motCle: null, ... }                          // clavier uniquement
{ partie: "Partie 2 — Contexte", intervenant: "Fitia", ... } // sur la 1re slide d'une partie
```

Pour voir ce que Chrome entend vraiment, appuyer sur `D` (ou ouvrir avec `?test`) et regarder la ligne « entendu ».
Éviter les mots très courants : le deck n'écoute que la slide suivante, mais un mot comme « son » (« son jeu », « son rôle ») peut faire avancer trop tôt.

## Lien itch.io et QR code

Dans `index.html`, tout en haut du script : `const ITCH_URL = "[LIEN ITCH.IO]";`
Remplacer par l'adresse complète, par ex. `"https://monpseudo.itch.io/sun-and-moon"`. Le QR code (slides 16 et 18) est généré automatiquement (bibliothèque qrcode.js chargée depuis internet ; sans internet, l'adresse reste affichée en texte).

## Médias à fournir dans `assets/`

Tant qu'un fichier manque, la slide affiche un cadre avec le nom attendu : rien ne plante.
Les vidéos se lancent toutes seules en boucle et sans son, sauf `motion_demo.mp4` (avec le son, une seule fois).

| Fichier | Slide | Conseil |
|---|---|---|
| `premiere_frame.mp4` (ou `.gif`, ou `.png`) | 1 « De ça… » | la toute première frame du jeu (gazon + Sol). Le deck essaie .mp4, puis .gif, puis .png |
| `motion_demo.mp4` | 2 « …à ça » | le motion design de la démo, 16:9, **avec le son** |
| `equipe_miratia.png`, `equipe_fitia.png`, `equipe_roja.png` | 3 L'équipe | photo ou avatar pixel, carré |
| `livre_basile.png` | 4 Texte source | facultatif : sans lui, une couverture de livre ancien est dessinée |
| `perso_3d.png` | 12 Personnages | le modèle 3D Hero Forge |
| `perso_sprite.png` | 12 Personnages | la sprite sheet obtenue |
| `decors_capture.png` | 13 Décors | une capture de carte du jeu, 16:9 |
| `sons_capture.png` | 14 Sons | capture (bibliothèque Pixabay, dossier de sons…) |
| `godot_capture.mp4` (ou `.png`) | 15 Intégration | Godot + Claude Code en action |

**Logos des outils (slide 10), tous facultatifs** : sans logo, le nom de l'outil est écrit en texte stylisé.
`logo_godot.png`, `logo_claude_code.png`, `logo_hero_forge.png`, `logo_gpt_sol_astra.png`, `logo_itch_io.png`,
`logo_opengameart.png`, `logo_craftpix.png`, `logo_pixellab.png`, `logo_pixabay.png`, `logo_google_drive.png`, `logo_outlook.png`
(PNG à fond transparent, environ 56 px de haut).

Formats acceptés : `.png`, `.jpg`, `.gif`, `.webp` pour les images ; `.mp4`, `.webm` pour les vidéos.
Les images sont affichées sans lissage (pixel art net) : exporter les captures en taille ×2, ×3 ou ×4 exacte.

## À compléter avant la présentation

- Les intervenants de chaque partie (`intervenant: "[À COMPLÉTER]"`).
- Les rôles (slide 3) et les tâches de chacun (slide 9) : la colonne « Responsable » du fichier de suivi est vide.
- Les 4 encadrés « DIFFICULTÉ » (slides 12 à 15), marqués [À VALIDER].
- La liste « Pas encore fini » (slide 17), tirée des tâches non terminées du fichier de suivi.
- `ITCH_URL` (slides 16 et 18).
- Les médias ci-dessus.

## Polices

Cinzel (titres), Press Start 2P et VT323 (labels pixel), chargées depuis Google Fonts. Sans internet, le navigateur prend une police de secours : tout reste lisible.
