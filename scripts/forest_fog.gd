# Brume épaisse et uniforme sur toute une carte (la grande forêt de Windleaf), posée par tools/build_map.py
# (ligne ;fog= d'un plan de carte). Autour des jumeaux, un cercle où l'on voit mieux (pas parfaitement net).
# Quand la lanterne Lumen est allumée (scripts/cutscenes/ch7_cross_forest.gd), le cercle s'agrandit et
# s'éclaircit : light_lantern().
extends ColorRect

const FOG_SHADER := preload("res://scenes/maps/forest_fog.gdshader")

@export var fog_color := Color(0.78, 0.82, 0.84)
# Opacité de la brume (0 = aucune, 1 = on ne voit plus rien).
@export var density := 0.72

# Le cercle clair : sans lanterne (on devine juste les jumeaux), puis avec la lanterne.
const BARE_RADIUS := 44.0
const BARE_CLEAR := 0.42
const LANTERN_RADIUS := 84.0
const LANTERN_CLEAR := 0.12
# Le centre du cercle : un peu au-dessus des pieds des jumeaux.
const CENTER_OFFSET := Vector2(0, -16)

var radius := BARE_RADIUS
var clear_density := BARE_CLEAR
var player: Node2D


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Au-dessus des arbres et des personnages (l'interface est sur un autre calque).
	z_index = 50
	var fog_material := ShaderMaterial.new()
	fog_material.shader = FOG_SHADER
	fog_material.set_shader_parameter("fog_color", fog_color)
	fog_material.set_shader_parameter("density", density)
	material = fog_material
	player = get_parent().get_node_or_null("Player")


func _process(_delta: float) -> void:
	if player == null:
		return
	var fog_material := material as ShaderMaterial
	fog_material.set_shader_parameter("center", player.position + CENTER_OFFSET)
	fog_material.set_shader_parameter("radius", radius)
	fog_material.set_shader_parameter("clear_density", clear_density)


# La lanterne s'allume : le cercle clair grandit et s'éclaircit en douceur.
func light_lantern(seconds: float = 1.2) -> void:
	var tween := create_tween().set_parallel(true)
	tween.tween_property(self, "radius", LANTERN_RADIUS, seconds)
	tween.tween_property(self, "clear_density", LANTERN_CLEAR, seconds)
