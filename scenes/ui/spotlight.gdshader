// Focus du tutoriel : assombrit tout l'écran SAUF un rectangle aux coins arrondis (la zone expliquée).
// Utilisé par le tutoriel du panneau des quêtes (scripts/journal_tutorial.gd).
shader_type canvas_item;

// Taille du nœud (l'écran), et le rectangle laissé éclairé : x, y, largeur, hauteur (mêmes unités).
uniform vec2 area_size = vec2(320.0, 180.0);
uniform vec4 hole = vec4(0.0, 0.0, 0.0, 0.0);
// Arrondi des coins du trou, et force de l'assombrissement (0 = rien, 1 = noir).
uniform float radius = 3.0;
uniform float darkness = 0.72;

void fragment() {
	vec2 p = UV * area_size;
	vec2 center = hole.xy + hole.zw * 0.5;
	// Distance au bord du rectangle arrondi (négative dedans, positive dehors).
	vec2 q = abs(p - center) - hole.zw * 0.5 + radius;
	float distance_out = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radius;
	// Bord légèrement adouci sur un demi-pixel du jeu.
	float shade = clamp(distance_out * 2.0, 0.0, 1.0);
	COLOR = vec4(0.0, 0.0, 0.0, darkness * shade);
}
