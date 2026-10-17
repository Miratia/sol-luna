# Mini-jeu de tir à l'arc (chapitre 6, le tournoi de Windleaf). Lancé par l'effet de dialogue
# "minigame": "archery" (en parlant au champion), par-dessus le jeu mis en pause.
# Duel au tour par tour : 5 flèches chacun. Le champion tire d'abord, puis le joueur :
#   - le viseur glisse de gauche à droite : touche d'action pour l'arrêter ;
#   - il monte et descend : touche d'action pour tirer.
# Points selon l'anneau touché : 10 (or), 9, 8, 6, 4, 0 hors de la cible. Le viseur accélère un peu
# à chaque flèche. Il faut faire PLUS que le champion pour gagner (égalité = défaite). Échap : abandonner.
# Après la partie : dialogue de défaite (on peut réessayer), ou de victoire puis la doyenne (la quête est terminée).
# Textes : dialogues/archery.json.
extends Control

const DATA_FILE := "res://dialogues/archery.json"
const ARROW_TEXTURE := preload("res://assets/placeholders/arrow_stuck.png")
const ARROWS := 5
# Anneaux de la cible : (limite, en part du rayon, points). Mêmes limites que l'image (make_windleaf_placeholders.py).
const RINGS := [[0.12, 10], [0.28, 9], [0.46, 8], [0.68, 6], [1.0, 4]]
# Le viseur va un peu au-delà de la cible (on peut la manquer).
const SWEEP := 1.15
# Vitesse du viseur (tours par seconde, en radians) : au départ, puis en plus à chaque flèche.
const SPEED := 2.2
const SPEED_STEP := 0.35
# Points du champion, flèche après flèche (environ 40 sur 50 : difficulté moyenne).
const CHAMPION_SHOTS := [8, 8, 9, 8, 6, 9, 8, 10, 6, 8]
const GOLD := Color(0.97, 0.84, 0.52)

signal pressed

var data: Dictionary = {}
var texts: Dictionary = {}
var champion_score: int = 0
var player_score: int = 0
# Le viseur : position sur la cible (en part du rayon, de -1 à 1), et s'il doit être dessiné.
var aim := Vector2.ZERO
var aim_visible: bool = false
var aim_color := GOLD
# Le joueur peut-il appuyer en ce moment ? A-t-il abandonné ?
var waiting_press: bool = false
var forfeited: bool = false
var rng := RandomNumberGenerator.new()

@onready var title_label: Label = $Title
@onready var target: TextureRect = $Target
@onready var turn_label: Label = $Turn
@onready var hint_label: Label = $Hint
@onready var forfeit_label: Label = $Forfeit
@onready var result_label: Label = $Result
@onready var champion_score_label: Label = $ChampionBox/Content/Score
@onready var player_score_label: Label = $PlayerBox/Content/Score
@onready var champion_pips: HBoxContainer = $ChampionBox/Content/Pips
@onready var player_pips: HBoxContainer = $PlayerBox/Content/Pips
@onready var shoot_sound: AudioStreamPlayer = $ShootSound
@onready var hit_sound: AudioStreamPlayer = $HitSound

# Calque où l'on pose les flèches plantées et où l'on dessine le viseur (au-dessus de la cible).
var marks: Control


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	rng.randomize()
	var file := FileAccess.open(DATA_FILE, FileAccess.READ)
	if file != null:
		var parsed = JSON.parse_string(file.get_as_text())
		if parsed is Dictionary:
			data = parsed
	texts = data.get("texts", {})
	title_label.text = texts.get("title", "")
	$ChampionBox/Content/Name.text = texts.get("champion", "")
	$PlayerBox/Content/Name.text = texts.get("you", "")
	forfeit_label.text = texts.get("forfeit", "")
	marks = Control.new()
	marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	marks.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	target.add_child(marks)
	marks.draw.connect(_draw_aim)
	for pips in [champion_pips, player_pips]:
		for i in ARROWS:
			pips.add_child(_make_pip())
	_update_scores()
	get_tree().paused = true
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.2)
	_play()


func _process(_delta: float) -> void:
	marks.queue_redraw()


func _input(event: InputEvent) -> void:
	# Partie finie (le mini-jeu est caché pendant les dialogues qui suivent) : les touches vont au jeu.
	if not visible:
		return
	if event.is_action_pressed("ui_cancel") and not forfeited:
		forfeited = true
		pressed.emit()
	elif waiting_press and (event.is_action_pressed("interact") or event.is_action_pressed("ui_accept")):
		waiting_press = false
		pressed.emit()
	# Aucune touche ne passe au jeu derrière.
	if event is InputEventKey or event is InputEventAction:
		get_viewport().set_input_as_handled()


# ---------- La partie ----------

func _play() -> void:
	await get_tree().create_timer(0.4).timeout
	for i in ARROWS:
		if forfeited:
			break
		await _champion_shot(i)
		if forfeited:
			break
		await _player_shot(i)
	var won := not forfeited and player_score > champion_score
	aim_visible = false
	hint_label.text = ""
	turn_label.text = ""
	result_label.text = texts.get("win" if won else "lose", "")
	result_label.visible = true
	result_label.scale = Vector2(0.6, 0.6)
	result_label.pivot_offset = result_label.size / 2.0
	create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(result_label, "scale", Vector2.ONE, 0.35)
	await get_tree().create_timer(1.6).timeout
	await _close()
	if won:
		await _after_win()
	else:
		await Dialogue.start_conversation(data.get("lose_dialogue", ""))
	queue_free()


func _champion_shot(index: int) -> void:
	turn_label.text = texts.get("champion_turn", "")
	hint_label.text = ""
	aim_color = Color(0.85, 0.85, 0.9)
	# Le champion vise un point de l'anneau qui donne ses points, à un angle au hasard.
	var points: int = CHAMPION_SHOTS[(index + rng.randi_range(0, 4)) % CHAMPION_SHOTS.size()]
	var goal := _point_for(points)
	aim = Vector2(rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0))
	aim_visible = true
	var move := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	move.tween_property(self, "aim", goal + Vector2(0.2, -0.15), 0.6)
	move.tween_property(self, "aim", goal, 0.35)
	await move.finished
	await get_tree().create_timer(0.25).timeout
	champion_score += await _shoot(goal, champion_pips, index, Color(0.8, 0.82, 0.9))
	_update_scores()


func _player_shot(index: int) -> void:
	turn_label.text = texts.get("your_turn", "")
	aim_color = GOLD
	aim_visible = true
	var speed := SPEED + SPEED_STEP * index
	# 1. De gauche à droite.
	hint_label.text = _with_keys(texts.get("stop_left_right", ""))
	var phase := rng.randf_range(0.0, TAU)
	aim = Vector2(sin(phase) * SWEEP, 0.0)
	waiting_press = true
	while waiting_press and not forfeited:
		phase += speed * get_process_delta_time()
		aim.x = sin(phase) * SWEEP
		await get_tree().process_frame
	if forfeited:
		return
	# 2. De haut en bas.
	hint_label.text = _with_keys(texts.get("stop_up_down", ""))
	phase = rng.randf_range(0.0, TAU)
	waiting_press = true
	while waiting_press and not forfeited:
		phase += speed * 1.1 * get_process_delta_time()
		aim.y = sin(phase) * SWEEP
		await get_tree().process_frame
	if forfeited:
		return
	hint_label.text = ""
	player_score += await _shoot(aim, player_pips, index, GOLD)
	_update_scores()


# Tire une flèche au point "where" (en part du rayon) : son, flèche plantée, points qui s'affichent.
# Renvoie les points marqués.
func _shoot(where: Vector2, pips: HBoxContainer, index: int, color: Color) -> int:
	shoot_sound.play()
	await get_tree().create_timer(0.18).timeout
	var points := _points_at(where)
	var spot := _to_pixels(where)
	if points > 0:
		hit_sound.play()
		var arrow := TextureRect.new()
		arrow.texture = ARROW_TEXTURE
		arrow.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		arrow.position = (spot - ARROW_TEXTURE.get_size() / 2.0).round()
		arrow.modulate = color.lightened(0.3) if color != GOLD else Color.WHITE
		marks.add_child(arrow)
	# Les points s'envolent au-dessus de la flèche.
	var popup := Label.new()
	popup.text = "+%d" % points if points > 0 else texts.get("miss", "")
	popup.add_theme_font_size_override("font_size", 7)
	popup.add_theme_color_override("font_color", color)
	popup.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.08))
	popup.add_theme_constant_override("outline_size", 3)
	marks.add_child(popup)
	popup.reset_size()
	popup.position = spot - Vector2(popup.size.x / 2.0, 14)
	var rise := create_tween().set_parallel(true)
	rise.tween_property(popup, "position:y", popup.position.y - 10, 0.8)
	rise.tween_property(popup, "modulate:a", 0.0, 0.8).set_delay(0.3)
	rise.chain().tween_callback(popup.queue_free)
	(pips.get_child(index) as Label).text = str(points)
	await get_tree().create_timer(0.6).timeout
	return points


func _update_scores() -> void:
	champion_score_label.text = str(champion_score)
	player_score_label.text = str(player_score)


func _close() -> void:
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.25)
	await tween.finished
	visible = false
	get_tree().paused = false


# Après une victoire : le champion, puis la foule réagit et la doyenne sort de la foule.
func _after_win() -> void:
	await Dialogue.start_conversation(data.get("win_dialogue", ""))
	var map := get_tree().current_scene
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if map == null or player == null:
		return
	Cutscene.start()
	# La foule réagit : les spectateurs sautillent.
	for npc in map.get_children():
		if npc.name.begins_with("Spectator") or npc.name == "Windleaf_villager":
			var hop := create_tween().set_loops(2)
			hop.tween_property(npc, "position:y", npc.position.y - 4, 0.15)
			hop.tween_property(npc, "position:y", npc.position.y, 0.15)
	await Cutscene.wait(0.8)
	# La doyenne s'avance vers les jumeaux.
	var start := player.position + Vector2(110, 40)
	var elder := Cutscene.spawn_npc(map, "elder", "elder", start, "left")
	await Cutscene.walk(elder, [player.position + Vector2(34, 6)], 40.0)
	elder.face("left")
	player.face("right")
	await Cutscene.talk(data.get("elder_dialogue", ""))
	# Elle retourne dans la foule.
	await Cutscene.walk(elder, [start], 40.0)
	elder.queue_free()
	Cutscene.finish()


# ---------- Petits calculs ----------

func _points_at(where: Vector2) -> int:
	var distance := where.length()
	for ring in RINGS:
		if distance <= ring[0]:
			return ring[1]
	return 0


# Un point au hasard dans l'anneau qui donne "points".
func _point_for(points: int) -> Vector2:
	var inner := 0.0
	for ring in RINGS:
		if ring[1] == points:
			var radius := rng.randf_range(inner + 0.02, ring[0] - 0.02)
			return Vector2.from_angle(rng.randf_range(0.0, TAU)) * radius
		inner = ring[0]
	return Vector2(1.3, 0.0)


# Part du rayon -> pixels sur la cible.
func _to_pixels(where: Vector2) -> Vector2:
	var radius := target.size.x / 2.0 - 1.0
	return target.size / 2.0 + where * radius


func _draw_aim() -> void:
	if not aim_visible:
		return
	var center := _to_pixels(aim)
	var color := Color(aim_color, 0.95)
	marks.draw_arc(center, 5.0, 0.0, TAU, 24, color, 1.0, true)
	for direction in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		marks.draw_line(center + direction * 3.0, center + direction * 8.0, color, 1.0, true)


func _make_pip() -> Label:
	var pip := Label.new()
	pip.text = "-"
	pip.custom_minimum_size = Vector2(8, 0)
	pip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pip.add_theme_font_size_override("font_size", 5)
	pip.add_theme_color_override("font_color", Color(0.85, 0.84, 0.8))
	return pip


func _with_keys(text: String) -> String:
	var regex := RegEx.create_from_string("\\{letter:(\\w+)\\}")
	for found in regex.search_all(text):
		text = text.replace(found.get_string(), Keys.letter(found.get_string(1)))
	return text
