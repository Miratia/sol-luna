// Eau : des reflets clairs glissent sur l'eau (fontaine).
// Utilisé par la scène de la fontaine, créée par tools/make_props.py.
// Seuls les pixels bleus (l'eau) sont touchés, la pierre reste intacte. Les reflets
// s'allument par paliers, sans dégradé lisse, pour garder un pixel art net.
shader_type canvas_item;

// Force des reflets : 0.35 = jusqu'à 35 % plus clair.
uniform float strength = 0.35;
// Vitesse des reflets.
uniform float speed = 2.0;

void fragment() {
	// COLOR contient déjà la couleur du pixel de l'image (on ne la relit pas, sinon elle compterait deux fois).
	vec4 c = COLOR;
	// Le pixel est-il de l'eau ? (nettement plus bleu que rouge : 1 = oui, 0 = non)
	float mask = step(c.r + 0.15, c.b);
	// Position du pixel dans l'image, en pixels entiers.
	vec2 pixel = floor(UV / TEXTURE_PIXEL_SIZE);
	// Deux séries de vagues obliques qui se croisent : les reflets apparaissent là où elles se rencontrent.
	float a = sin(TIME * speed + pixel.x * 0.45 - pixel.y * 0.9);
	float b = sin(TIME * speed * 0.7 - pixel.x * 0.3 - pixel.y * 0.6 + 1.7);
	float light = step(0.75, a) * 0.6 + step(0.85, a * b) * 0.4;
	COLOR.rgb *= 1.0 + strength * light * mask;
}
