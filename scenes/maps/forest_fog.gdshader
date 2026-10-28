// Brume uniforme sur toute une carte (la grande forêt de Windleaf), avec un cercle plus clair autour des
// jumeaux (la lanterne). Voir scripts/forest_fog.gd. Dessinée en gros pixels et par paliers (pixel art).
// "unshaded" : les lumières (lanterne, lampadaires) n'éclaircissent pas la brume elle-même.
shader_type canvas_item;
render_mode unshaded;

uniform vec4 fog_color : source_color = vec4(0.78, 0.82, 0.84, 1.0);
// Opacité de la brume loin des jumeaux, et au centre du cercle clair.
uniform float density = 0.72;
uniform float clear_density = 0.2;
// Centre (en pixels de la carte) et rayon du cercle clair.
uniform vec2 center = vec2(0.0, 0.0);
uniform float radius = 48.0;
// Taille des gros pixels et nombre de paliers entre le centre et le bord.
uniform float pixel_size = 4.0;
uniform float steps = 4.0;

varying vec2 world_position;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec2 p = floor(world_position / pixel_size) * pixel_size + pixel_size * 0.5;
	float d = distance(p, center) / max(radius, 1.0);
	// Clair au centre, la brume revient sur la moitié extérieure du cercle.
	float t = clamp((d - 0.5) / 0.5, 0.0, 1.0);
	t = ceil(t * steps) / steps;
	COLOR = vec4(fog_color.rgb, mix(clear_density, density, t));
}
