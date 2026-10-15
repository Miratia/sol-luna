# Tutoriel : de petits messages en bas de l'écran qui apprennent les touches au bon moment
# (se déplacer, ouvrir les objectifs, parler, fouiller, la jauge de valeur).
# Chaque message n'est montré qu'une fois (drapeau "tutorial_<id>" dans Progress).
# Les textes sont dans dialogues/tutorial.json. Les autres scripts demandent un message avec
# Progress.request_hint("<id>") ; s'il y en a déjà un à l'écran, le nouveau attend son tour.
# Les messages se cachent pendant les dialogues et les scènes scriptées.
extends Control

const TUTORIAL_FILE := "res://dialogues/tutorial.json"
# Distance à parcourir (en pixels) pour que le message "se déplacer" disparaisse.
const MOVE_DISTANCE := 32.0

# Messages lus dans tutorial.json : id -> {"text": ..., "until": ... ou "seconds": ...}.
var hints: Dictionary = {}
# Messages en attente, dans l'ordre des demandes.
var queue: Array[String] = []
# Message affiché en ce moment ("" = aucun).
var current: String = ""
# Temps d'affichage du message en cours, et position du joueur quand il est apparu.
var shown_time: float = 0.0
var start_position := Vector2.ZERO

@onready var box: PanelContainer = $Box
@onready var label: Label = $Box/Text


func _ready() -> void:
	var file := FileAccess.open(TUTORIAL_FILE, FileAccess.READ)
	if file != null:
		var data = JSON.parse_string(file.get_as_text())
		if data is Dictionary:
			hints = data.get("hints", {})
	box.visible = false
	Progress.hint_requested.connect(request)


# Ajoute un message à la file (sauf s'il a déjà été montré, ou s'il attend déjà).
func request(hint_id: String) -> void:
	if not hints.has(hint_id) or Progress.get_flag("tutorial_" + hint_id):
		return
	if hint_id == current or queue.has(hint_id):
		return
	queue.append(hint_id)


func _process(delta: float) -> void:
	var scene := get_tree().current_scene
	var on_map := scene != null and scene.is_in_group("map")
	var busy := Dialogue.is_active or Cutscene.is_playing
	if on_map and not busy:
		# Dès que le joueur a la main : apprendre à se déplacer, puis à ouvrir les objectifs.
		request("move")
		if not Progress.get_active_quests().is_empty():
			request("objectives")
	box.visible = on_map and not busy and current != ""
	if not on_map or busy:
		return
	if current == "":
		_show_next()
		return
	shown_time += delta
	var hint: Dictionary = hints[current]
	if hint.has("seconds") and shown_time >= float(hint["seconds"]):
		_dismiss()
	elif hint.get("until", "") == "move":
		var player := get_tree().get_first_node_in_group("player") as Node2D
		if player != null and player.global_position.distance_to(start_position) >= MOVE_DISTANCE:
			_dismiss()


# _input() voit les touches avant les autres scripts : le message disparaît quand le joueur
# appuie sur la touche qu'on lui a apprise (sans empêcher la touche de faire son effet).
func _input(event: InputEvent) -> void:
	if current == "" or not box.visible:
		return
	var until: String = hints[current].get("until", "")
	if until != "" and until != "move" and event.is_action_pressed(until):
		_dismiss()


func _show_next() -> void:
	while not queue.is_empty():
		var hint_id: String = queue.pop_front()
		if Progress.get_flag("tutorial_" + hint_id):
			continue
		current = hint_id
		shown_time = 0.0
		var player := get_tree().get_first_node_in_group("player") as Node2D
		start_position = player.global_position if player != null else Vector2.ZERO
		label.text = _fill_keys(hints[hint_id].get("text", ""))
		return


# Le message a servi : on ne le remontrera plus.
func _dismiss() -> void:
	Progress.set_flag("tutorial_" + current)
	current = ""
	box.visible = false


# Remplace {keys:ACTION} et {letter:ACTION} par les noms des touches.
func _fill_keys(text: String) -> String:
	var result := text
	for action in InputMap.get_actions():
		if result.contains("{keys:%s}" % action):
			result = result.replace("{keys:%s}" % action, " / ".join(_key_names(action, false)))
		if result.contains("{letter:%s}" % action):
			var letters := _key_names(action, true)
			result = result.replace("{letter:%s}" % action, letters[0] if not letters.is_empty() else "?")
	return result


# Noms des touches d'une action, avec les lettres du clavier du joueur.
# Les actions utilisent la POSITION des touches (physical_keycode) : Godot donne la lettre
# qui est à cette position sur le clavier du joueur (ex. W sur QWERTY devient Z sur AZERTY).
func _key_names(action: String, letters_only: bool) -> Array[String]:
	var names: Array[String] = []
	for event in InputMap.action_get_events(action):
		if not event is InputEventKey:
			continue
		var key: Key = event.physical_keycode if event.physical_keycode != KEY_NONE else event.keycode
		var shown_key := DisplayServer.keyboard_get_label_from_physical(key)
		if shown_key == KEY_NONE:
			shown_key = key
		var key_name := OS.get_keycode_string(shown_key)
		if letters_only and key_name.length() != 1:
			continue
		if not names.has(key_name):
			names.append(key_name)
	return names
