# Prompts pour les images de la cinématique d'ouverture

Ce guide sert à générer les 15 images du storyboard avec une IA d'images.
Les prompts sont en anglais, car les IA comprennent mieux l'anglais. Les explications sont en français.
Les scènes reprennent le storyboard de l'équipe. Les apparences reprennent nos planches de personnages (`assets/characters/sources/`).

## 1. Comment s'en servir

1. **Un prompt = trois morceaux collés bout à bout** : le **bloc de style** (section 2), puis le **prompt du tableau** (section 4), puis la **fiche des personnages** présents (section 3).
2. **Format** : chaque tableau indique un format (16:9, 21:9 ou 4:3). Choisissez-le dans les réglages de l'IA. Un format large sert aux tableaux où l'image glisse de gauche à droite.
3. **Le bas de l'image sera caché** : la boîte de texte couvre le quart du bas. Il ne faut rien d'important en bas (pas de visage, pas de détail clé). Le bloc de style le demande déjà à l'IA.
4. **Image de référence** : si l'outil accepte une image de référence (« reference image », « image prompt »), donnez-lui la planche du personnage (par exemple `sources/auberon/auberon_idle.png`). Les visages et les costumes resteront plus proches de ceux du jeu.
5. **Générez plusieurs versions** de chaque tableau et gardez la meilleure. Gardez aussi le même « seed » (numéro de tirage) si l'outil le permet : les images se ressembleront davantage d'un tableau à l'autre.
6. **Taille** : générez l'image en grand, comme l'IA la donne. On la réduira ensuite à la taille du jeu (320 pixels de large) avec un programme de conversion, sans lissage. Ne la réduisez pas vous-mêmes.
7. **Rangement** : enregistrez les images dans `assets/cinematic/sources/` avec le numéro du tableau, par exemple `01_kingdom.png`, `02_royal_couple.png`.
8. **À éviter** : si l'outil a une case « negative prompt » (ce qu'on ne veut pas), collez-y le bloc de la section 5.

## 2. Bloc de style (à mettre au début de chaque prompt)

```
16-bit pixel art illustration, SNES-era JRPG cutscene style, crisp pixels, limited color palette, no anti-aliasing, no blur, storybook fairy tale atmosphere, soft painterly lighting made of pixels, medieval fantasy kingdom. Keep the bottom quarter of the image simple and empty of important details (floor, ground, shadow). No text, no letters, no logo, no watermark.
```

## 3. Fiches des personnages (à ajouter quand ils sont dans l'image)

**Roi Auberon**
```
King Auberon: adult man, short brown hair and full brown beard, blue eyes, silver crown with a red jewel, red and gold royal tunic, dark grey fur-trimmed cloak with small golden cross patterns, dark grey gauntlets, red boots.
```

**Reine Lily**
```
Queen Lily: young woman, short wavy bright blue hair with a small green leaf-shaped ornament, blue eyes, red dress with a blue and light-blue draped overskirt, dark sleeves with blue cuffs, golden trim.
```

**Les jumeaux bébés** (tableaux 6, 7, 8)
```
Twin newborn babies with a little golden hair, wrapped in pale cloth.
```

**Les jumeaux enfants, 3 ou 4 ans** (tableaux 9, 11, 12, 15)
```
Twin small children about 3 or 4 years old with golden blond hair: a boy with short tousled hair in a red tunic, and a girl with long wavy hair in a red and gold dress.
```
Entre les tableaux 8 et 9, il se passe 3 ou 4 ans : les jumeaux sont trouvés bébés, la guerre a lieu quand ils ont 3 ou 4 ans (voir `docs/PLAN.md`).

**L'emblème du royaume** : `a golden stag emblem on red banners`.

## 4. Les 15 tableaux

### Acte I

**01 - Le royaume** (format 4:3 : l'image descend du ciel vers le royaume)
```
High aerial view of the kingdom of Deervalor seen from above the clouds: a white castle with tall towers in the center, a village with red roofs around it, green hills, a river, mountains in the distance, soft clouds in the upper part of the image, warm morning light.
```

**02 - Le couple royal** (16:9)
```
King Auberon and Queen Lily standing side by side on the royal balcony of the castle, looking proudly over their kingdom, red banners with a golden stag emblem hanging from the balcony, bright blue sky, peaceful sunny day.
```
+ fiches Auberon et Lily.

**03 - Le chagrin secret** (16:9)
```
A dim royal bedroom at dusk, Queen Lily seated near a large canopy bed with her eyes lowered, sad; King Auberon standing behind her with his hand on her shoulder, his face in shadow. Cold blue and violet tones, a single candle.
```
+ fiches Auberon et Lily.

**04 - L'espoir des héritiers** (16:9)
```
Close view of a tall cathedral stained-glass window showing a white lily flower, golden sunlight streaming through it, light rays and floating dust in a quiet palace chapel.
```

### Acte II

**05 - Le château oublié** (format 21:9 : l'image glisse vers la droite)
```
Wide landscape: King Auberon, small in the scene, walking alone toward an isolated old castle hidden in a misty forest; on the far side, mountains and war-ravaged lands with burnt trees and broken walls. Grey-green fog, mysterious dreamlike light.
```
+ fiche Auberon.

**06 - Les enfants de la providence** (16:9)
```
Inside an old stone castle room, two newborn twins lying in a wooden cradle, bathed in a miraculous soft golden light falling from above; an old woman watching over them from the side. Quiet, sacred atmosphere.
```
+ fiche des jumeaux bébés.

**07 - Le retour au palais** (16:9)
```
King Auberon entering the grand hall of his palace carrying two babies wrapped in pale cloth in his arms; courtiers in colorful clothes bowing on both sides; red banners with a golden stag emblem, warm golden light.
```
+ fiches Auberon et jumeaux bébés.

**08 - Une mère retrouvée** (16:9)
```
Queen Lily holding two babies tenderly in her arms, tears of joy in her eyes, warm light on her; King Auberon standing behind her in darker light. Royal chamber, soft pink and gold tones.
```
+ fiches Lily, Auberon et jumeaux bébés.

### Acte III

**09 - Le calme avant la guerre** (16:9)
```
Queen Lily and her two young children on the royal balcony on a calm golden afternoon, looking at the horizon; far away on the horizon, a thin dark line of shadow. Peaceful but slightly ominous.
```
+ fiches Lily et jumeaux enfants.

**10 - L'armée ennemie** (format 21:9 : l'image glisse vers la droite)
```
A large enemy army with dark banners gathered at the gates of the castle, flaming arrows flying through a red evening sky, smoke rising, defenders on the ramparts. Dramatic war scene, red and black tones.
```

**11 - La fuite** (16:9)
```
Inside the castle during the attack: Queen Lily pulling her two young children by the hand into a corridor toward a door; in the background, King Auberon leaving through another door with his sword. Orange firelight through the windows.
```
+ fiches Lily, Auberon et jumeaux enfants.

**12 - Le sacrifice du Lys** (16:9)
```
Queen Lily shielding her two young children with her body, arrows striking her back, the children escaping through a door behind her. Dark red tones, embers in the air. Dramatic but not gory, no blood, storybook style.
```
+ fiches Lily et jumeaux enfants.

**13 - La victoire du roi** (format 21:9 : l'image glisse vers la gauche)
```
King Auberon leading his soldiers in a charge, the enemy army retreating into the smoke, the red banner with the golden stag emblem raised high on the ramparts, heroic sunset light.
```
+ fiche Auberon.

### Acte IV

**14 - Le deuil royal** (16:9)
```
King Auberon kneeling beside Queen Lily lying still on a white bier covered with lilies, his face partly in shadow, a single tear on his cheek. Grey-blue light, rain on the windows, quiet mourning.
```
+ fiches Auberon et Lily.

**15 - La fresque de la légende** (16:9)
```
A huge idealized painted fresco on a castle wall, in the style of a medieval mural made of pixels: King Auberon in heroic pose, Queen Lily radiant and haloed with light, and their two young children at their sides, under a golden stag emblem and white lilies. Rich gold, red and blue colors.
```
+ fiches Auberon, Lily et jumeaux enfants.

## 5. Negative prompt (si l'outil a cette case)

```
text, letters, words, signature, watermark, logo, blurry, smooth gradients, photorealistic, 3D render, anti-aliasing, extra fingers, deformed faces, blood, gore
```

## 6. Après la génération

Quand les images sont prêtes, prévenez Claude : un petit programme les réduira à la bonne taille (320 x 180 pour le 16:9, 420 x 180 pour le 21:9, 320 x 240 pour le 4:3), sans lissage. Ensuite, elles remplaceront les couleurs provisoires dans `dialogues/intro.json`.
