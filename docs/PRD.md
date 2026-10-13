# PRD : démo de The Sun and The Moon's Quest

Version 1. Document vivant : à mettre à jour quand une décision change.

## 1. Vision
Un RPG 2D en pixel art où le joueur reconstitue la vérité derrière une légende officielle. Sans combat : exploration, dialogues, petites quêtes pour gagner la confiance des personnages, et mini-jeux.

## 2. Public et message
- Public : joueurs d'aventures narratives et de RPG 2D classiques.
- Message : celui qui raconte l'histoire décide qui y existe. Le jeu fait prendre conscience de l'injustice faite aux personnages féminins : à chaque étape, des femmes que le récit officiel a oubliées guident les jumeaux.

## 3. Périmètre de la démo
Chapitres 1 à 7 :
- **Acte I, Deervalor** : 1 La fresque, 2 La forge, 3 Les archives, 4 Le présage, 5 L'appel du roi.
- **Acte II, Windlead** : 6 Le tournoi, 7 Les ours.

La démo se termine quand les jumeaux quittent Windlead guidés par la doyenne.

## 4. Contexte narratif (pour l'agent, à ne pas révéler dans le jeu)
- Un mois avant la fête de la Victoire du Lys, les sages annoncent au roi Auberon une catastrophe. Il l'attribue à une vieille femme qui l'avait menacé et envoie le Raid pour la tuer. Sol et Luna les accompagnent, car une figure royale est nécessaire pour franchir les royaumes.
- **Twist** : la sorcière, Agatha, est en réalité la cuisinière du château.
- La **couronne de Lily** (trouvée aux archives) a une perle verte quand la personne qui la touche dit ce qu'elle croit vrai, violette quand elle ment.
- Le **Raid** est composé des hommes qui ont jadis enlevé les jumeaux à leur mère Aurora. Ils sont tués par des ours à Windlead.
- Les jumeaux portent sur le bras un H, le signe des Highcrest, à l'encre de cidre, qui cache la marque Lockwood. L'encre fond au feu.

## 5. Fonctionnalités
| ID | Fonction | Critère de réussite |
|---|---|---|
| F1 | Déplacement du joueur dans 4 directions, collisions, caméra qui suit | Le joueur marche sur une carte sans traverser les murs, avec l'animation de marche correcte |
| F2 | Interaction et dialogues : touche d'action, boîte de texte, nom du personnage, portrait | Parler à un PNJ affiche ses lignes dans l'ordre, la touche fait avancer le texte |
| F3 | Quêtes : objectif courant affiché, états (non commencée, en cours, terminée) | Terminer une quête met à jour l'objectif suivant |
| F4 | Couronne de Lily : après l'avoir récupérée, le joueur peut la « présenter » à un PNJ | La perle devient verte ou violette selon la donnée du dialogue, avec un effet visuel et un son |
| F5 | Transitions entre cartes (portes, sorties) | On passe d'une carte à l'autre et on retrouve la bonne position |
| F6 | Mini-jeu de tir à l'arc (Windlead) | Le joueur peut gagner ou perdre contre le champion ; la victoire débloque la doyenne |
| F7 | Séquences scriptées : le présage, la soirée du soldat ivre, l'attaque des ours | Chaque séquence se déclenche une fois, au bon moment |
| F8 | État de partie : drapeaux d'avancement (quêtes, dialogues, couronne) | Les choix de progression persistent pendant la session |
| F9 | Choix du jumeau jouable (Sol ou Luna), l'autre accompagne | Après la cinématique, le joueur choisit Sol ou Luna ; le jumeau choisi est celui qu'il dirige sur toutes les cartes. L'autre jumeau le suit partout (il marche sur ses traces) |
| F10 | Cinématique d'ouverture : diapositives (image fixe, texte facultatif) avant le choix du jumeau | Elle se lance à chaque nouvelle partie, Espace/Entrée avance, Échap la passe ; le contenu vient de `dialogues/intro.json` |

## 6. Contenu
**Cartes** : hall de la fresque, cour du château, forge, archives, salle du conseil, salle du trône, cuisines, village de Windlead, place du tournoi, forêt aux ours.

**Personnages** : Sol, Luna, archiviste, forgeron, cuisinière, boulangère, fleuriste, petit garçon, villageois voleur de pâtisserie, roi Auberon, sages du conseil, soldats du Raid (dont le soldat ivre), doyenne, champion d'archerie.

**Quêtes** :
1. Aider quelques villageois (tutoriel).
2. Récupérer les épées chez le forgeron (l'encre du bras se brouille près de la forge).
3. Rapporter les livres à l'archiviste, trouver la couronne.
4. Rapporter un cyrthantus à la cuisinière (objectif de long terme, non terminé dans la démo).
5. Battre le champion de Windlead au tir à l'arc.

**Réactions de la couronne dans la démo** : villageois voleur (violet), soldat ivre (vert), soldat dégrisé (violet), doyenne (vert).

## 7. Spécifications techniques
- Godot 4.7, GDScript, `TileMapLayer`.
- Résolution de référence 320 x 180, échelle entière, filtre Nearest.
- Tuiles : 16 x 16 px. Personnages : cases 40 x 48 px, planche de 4 directions (lignes : gauche, droite, haut, bas) x 4 images de marche.
- Assets en PNG avec fond transparent, rangés dans `assets/` selon `CLAUDE.md`.
- Décor : pack *The Fan-tasy Tileset* (version gratuite), usage non commercial uniquement, redistribution interdite. Il ne doit jamais être publié dans un dépôt public.
- Personnages : planches d'origine générées par IA (fond magenta) dans `assets/characters/sources/`, converties par `tools/convert_sheet.py` en cases de 40 x 48 (`assets/characters/`). Jumeaux : 36 px de haut ; adultes (ex. Auberon) : 42 px. Attente : une image fixe par direction ; marche : 4 images.
- Personnages disponibles : Sol, Luna (avec et sans couronne), Auberon, la reine Lily, l'archiviste (une femme), le forgeron, un villageois.
- Langue du jeu : anglais (décision de l'équipe du 13 octobre 2026).
- Entrées : clavier (flèches ou ZQSD/WASD, touche d'action, touche de menu). Manette optionnelle.

## 8. Données
Les dialogues sont des fichiers JSON dans `dialogues/`, écrits par l'équipe. Format proposé (à valider avec elle) :

```json
{
  "id": "ch3_villageois_patisserie",
  "speaker": "villageois",
  "lines": [
    { "text": "[PLACEHOLDER] Non, ce n'est pas moi !", "crown": "purple" },
    { "text": "[PLACEHOLDER] ...", "crown": null }
  ]
}
```

- `crown` vaut `green`, `purple` ou `null`. Il indique ce que montre la perle quand le joueur présente la couronne pendant cette ligne.
- Le jeu lit les fichiers au chargement, ne les contient pas dans le code.

## 9. Critères de réussite de la démo
1. Le joueur peut traverser tout Deervalor, parler à chaque PNJ et finir les quêtes des chapitres 1 à 5.
2. Il récupère la couronne et déclenche au moins une réaction verte et une violette.
3. Il peut gagner le tournoi à Windlead, assister à la scène du soldat ivre et à l'attaque des ours, puis sortir du village avec la doyenne.
4. Aucune erreur au chargement ; 60 images par seconde sur un ordinateur ordinaire.

## 10. Hors périmètre
Combats, niveaux et statistiques, régions après Windlead (Sunfall, Whispering Forest, FlouderLand, Abyss, Ashenfall), fins multiples, sauvegarde sur disque, version mobile.

## 11. Questions ouvertes
- Format final des dialogues, à valider avec les personnes qui les écrivent.
- Cause exacte de l'attaque des ours à Windlead.
