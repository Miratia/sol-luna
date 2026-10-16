// Fond flouté et assombri, derrière les panneaux (panneau des quêtes, bandeaux d'événement).
// Le shader lit l'image déjà dessinée à l'écran (le jeu), la floute et la teinte en bleu nuit.
shader_type canvas_item;

// L'image de l'écran, avec des versions de plus en plus floues ("mipmaps").
uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;
// Force du flou (0 = net ; chaque +1 divise la netteté par deux).
uniform float blur = 3.0;
// Couleur de la teinte, et sa force (alpha : 0 = aucune teinte, 1 = couleur pleine).
uniform vec4 tint : source_color = vec4(0.06, 0.08, 0.14, 0.6);

void fragment() {
	vec3 picture = textureLod(screen_texture, SCREEN_UV, blur).rgb;
	// COLOR.a vient du nœud : il sert au fondu d'apparition du panneau.
	COLOR = vec4(mix(picture, tint.rgb, tint.a), COLOR.a);
}
