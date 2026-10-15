// Contour lumineux d'un pixel autour d'un personnage (utilisé par scripts/npc.gd).
// Un "shader" dit à la carte graphique comment dessiner chaque pixel d'une image.
// Ici : un pixel transparent qui touche le personnage (à gauche, à droite, en haut
// ou en bas) prend la couleur du contour. Les images des personnages ne changent pas.
shader_type canvas_item;

// Couleur du contour (doré par défaut).
uniform vec4 outline_color : source_color = vec4(1.0, 0.85, 0.4, 1.0);
// Plus de 1 : la couleur dépasse le blanc et la brillance du jeu la fait rayonner.
uniform float glow = 1.6;
// Vitesse de la pulsation (le contour devient un peu plus clair puis plus transparent).
uniform float pulse_speed = 3.0;
// Allumé ou éteint (npc.gd change cette valeur).
uniform bool enabled = false;
// Zone de l'image en cours dans la planche de sprites (x, y, largeur, hauteur, de 0 à 1).
// npc.gd la met à jour à chaque image de l'animation : sans elle, le contour
// "verrait" les pixels de l'image voisine dans la planche.
uniform vec4 frame_region = vec4(0.0, 0.0, 1.0, 1.0);

// 1 si le point "uv" est dans l'image en cours, 0 sinon.
// (On ne passe pas l'image à cette fonction : Godot n'aime pas qu'on donne TEXTURE à une fonction.)
float inside_frame(vec2 uv) {
	vec2 local = (uv - frame_region.xy) / frame_region.zw;
	if (local.x < 0.0 || local.y < 0.0 || local.x >= 1.0 || local.y >= 1.0) {
		return 0.0;
	}
	return 1.0;
}

void fragment() {
	// COLOR contient déjà la couleur du pixel de l'image.
	if (enabled && COLOR.a < 0.1) {
		// Taille d'un pixel de l'image, pour lire les pixels voisins.
		vec2 px = TEXTURE_PIXEL_SIZE;
		// Opacité des 4 pixels voisins (seulement ceux qui sont dans l'image en cours).
		float neighbors = texture(TEXTURE, UV + vec2(px.x, 0.0)).a * inside_frame(UV + vec2(px.x, 0.0))
			+ texture(TEXTURE, UV - vec2(px.x, 0.0)).a * inside_frame(UV - vec2(px.x, 0.0))
			+ texture(TEXTURE, UV + vec2(0.0, px.y)).a * inside_frame(UV + vec2(0.0, px.y))
			+ texture(TEXTURE, UV - vec2(0.0, px.y)).a * inside_frame(UV - vec2(0.0, px.y));
		if (neighbors > 0.0) {
			float pulse = 0.7 + 0.3 * sin(TIME * pulse_speed);
			COLOR = vec4(outline_color.rgb * glow, pulse);
		}
	}
}
