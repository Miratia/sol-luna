// Vent : des vagues de lumière passent sur le feuillage (arbres, buissons) ou sur le tissu
// (bannières), comme si le vent les faisait onduler.
// Utilisé par les scènes d'objets créées par tools/make_props.py, et par banner.tscn.
// Les pixels ne bougent pas : seule leur luminosité change, par petits paliers, pour garder
// un pixel art net. Seuls les pixels de la bonne couleur sont touchés (vert pour le feuillage,
// violet ou bleu pour le tissu) : troncs, mâts et traverses restent intacts.
shader_type canvas_item;

// 0 = feuillage (pixels verts), 1 = tissu (pixels violets ou bleus).
uniform int target = 0;
// Force des vagues : 0.1 = jusqu'à 10 % plus clair ou plus sombre.
uniform float strength = 0.1;
// Vitesse des vagues.
uniform float speed = 1.5;
// Écart entre deux vagues : plus le nombre est grand, plus les vagues sont serrées.
uniform float wave_size = 0.3;

// Décalage du rythme, calculé à partir de la position de l'objet sur la carte :
// deux arbres voisins ne bougent pas exactement en même temps.
varying float phase;

void vertex() {
	vec2 world = MODEL_MATRIX[3].xy;
	phase = world.x * 0.05 + world.y * 0.03;
}

void fragment() {
	// COLOR contient déjà la couleur du pixel de l'image (on ne la relit pas, sinon elle compterait deux fois).
	vec4 c = COLOR;
	// Le pixel fait-il partie du feuillage ou du tissu ? (1 = oui, 0 = non)
	float mask;
	if (target == 0) {
		mask = step(c.r + 0.02, c.g) * step(c.b, c.g);
	} else {
		mask = step(c.r + 0.02, c.b);
	}
	// Position du pixel dans l'image, en pixels entiers.
	vec2 pixel = floor(UV / TEXTURE_PIXEL_SIZE);
	float wave;
	if (target == 0) {
		// Feuillage : la vague traverse l'arbre en diagonale, comme une rafale.
		wave = sin(TIME * speed + phase - (pixel.x * 0.6 + pixel.y) * wave_size);
	} else {
		// Tissu : la vague descend depuis la traverse, comme un pli qui ondule.
		wave = sin(TIME * speed + phase - pixel.y * wave_size);
	}
	// Paliers (-1, -0.5, 0, 0.5, 1) : pas de dégradé lisse, on reste en pixel art.
	wave = round(wave * 2.0) / 2.0;
	COLOR.rgb *= 1.0 + strength * wave * mask;
}
