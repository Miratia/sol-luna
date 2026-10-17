# Flèches de guidage, en style moderne : elles montrent au joueur où aller pour une quête en cours
# qui a un champ "guide" dans quests.json ({"map": ..., "target": ..., "height": ...}).
#   - Cible visible à l'écran : une flèche dorée flotte au-dessus d'elle en rebondissant doucement.
#   - Cible hors de l'écran : la flèche se colle au bord de l'écran et pointe dans sa direction.
#   - Cible sur une autre carte : la flèche montre la porte qui mène directement à cette carte (s'il y en a une).
# Les flèches se cachent pendant les dialogues, les scènes scriptées et quand le jeu est en pause
# (panneau des quêtes, carte ouverte...). Ce nœud est ajouté au-dessus du jeu par progress.gd.
extends Control

const GOLD := Color(1.0, 0.85, 0.45)
const GOLD_DARK := Color(0.55, 0.36, 0.1)
# Distance minimale entre la flèche et le bord de l'écran (plus grande en haut, à cause du suivi
# de quête et de la jauge de valeur), et hauteur du rebond (en pixels du jeu).
const EDGE_MARGIN := 12.0
const TOP_MARGIN := 28.0
const BOUNCE := 2.5
# Taille de la flèche : demi-largeur, et longueur de la pointe.
const HALF_WIDTH := 5.5
const LENGTH := 7.5

# Ce qu'il faut dessiner à cette image : rien, ou une flèche (position et direction de la pointe).
var showing: bool = false
var arrow_position := Vector2.ZERO
var arrow_direction := Vector2.DOWN
# Vrai quand la flèche est au bord de l'écran (cible hors de l'écran).
var on_edge: bool = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(_delta: float) -> void:
	var target := _find_target()
	showing = target != null
	if showing:
		_place_arrow(target)
	queue_redraw()


# La cible de la première quête en cours qui a un guide : sur la carte actuelle, le nœud visé ;
# sur une carte voisine, la porte qui y mène (sinon null).
func _find_target() -> Node2D:
	if Dialogue.is_active or Cutscene.is_playing or get_tree().paused:
		return null
	var scene := get_tree().current_scene
	if scene == null or not scene.is_in_group("map"):
		return null
	var map_name := scene.scene_file_path.get_file().get_basename()
	for quest_id in Progress.get_active_quests():
		var guide: Dictionary = Progress.quest_definitions[quest_id].get("guide", {})
		if guide.get("map", "") == map_name:
			var target := scene.get_node_or_null(String(guide.get("target", ""))) as Node2D
			if target != null:
				target.set_meta("guide_height", float(guide.get("height", 0)))
				return target
		elif guide.has("map"):
			var door := _door_to(scene, String(guide["map"]))
			if door != null:
				door.set_meta("guide_height", 0.0)
				return door
	return null


# La porte de la carte "scene" qui mène à la carte "map_name" (rangées dans le nœud Doors), sinon null.
func _door_to(scene: Node, map_name: String) -> Node2D:
	var doors := scene.get_node_or_null("Doors")
	if doors == null:
		return null
	for door in doors.get_children():
		if String(door.get("target_map")).get_file().get_basename() == map_name:
			return door
	return null


func _place_arrow(target: Node2D) -> void:
	# Position de la cible sur l'écran (la caméra est prise en compte), un peu au-dessus d'elle.
	var point := target.get_global_transform_with_canvas().origin - Vector2(0, target.get_meta("guide_height", 0.0))
	var screen := Rect2(Vector2(EDGE_MARGIN, TOP_MARGIN), size - Vector2(EDGE_MARGIN * 2.0, TOP_MARGIN + EDGE_MARGIN))
	var bounce := sin(Time.get_ticks_msec() / 180.0) * BOUNCE
	if screen.has_point(point):
		# Cible visible : la flèche pointe vers le bas, juste au-dessus d'elle.
		on_edge = false
		arrow_direction = Vector2.DOWN
		arrow_position = point + Vector2(0, -LENGTH + bounce)
	else:
		# Cible hors de l'écran : la flèche est au bord, sur la ligne entre le centre de l'écran et la cible.
		on_edge = true
		var center := screen.get_center()
		arrow_direction = (point - center).normalized()
		var scale_x := INF if arrow_direction.x == 0.0 else (screen.size.x / 2.0) / absf(arrow_direction.x)
		var scale_y := INF if arrow_direction.y == 0.0 else (screen.size.y / 2.0) / absf(arrow_direction.y)
		arrow_position = center + arrow_direction * (minf(scale_x, scale_y) + bounce)


func _draw() -> void:
	if not showing:
		return
	var tip := arrow_position + arrow_direction * LENGTH * 0.5
	var side := Vector2(-arrow_direction.y, arrow_direction.x) * HALF_WIDTH
	var back := arrow_position - arrow_direction * LENGTH * 0.5
	# Flèche en chevron (un "V" plein), avec un contour foncé pour se voir sur tous les décors.
	var notch := back + arrow_direction * LENGTH * 0.45
	var shape := PackedVector2Array([tip, back + side, notch, back - side])
	var pulse := 0.8 + 0.2 * sin(Time.get_ticks_msec() / 250.0)
	var outline := shape.duplicate()
	outline.append(tip)
	draw_colored_polygon(shape, Color(GOLD, pulse))
	draw_polyline(outline, Color(GOLD_DARK, pulse), 0.6, true)
	# Au bord de l'écran : un petit point lumineux derrière la flèche, pour attirer l'œil.
	if on_edge:
		draw_circle(back - arrow_direction * 3.0, 1.4, Color(GOLD, 0.5 * pulse), true, -1.0, true)
