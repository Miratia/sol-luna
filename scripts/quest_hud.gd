# En haut à gauche de l'écran, sur les cartes :
#   - un petit bouton (un parchemin) qui ouvre le panneau des quêtes (scenes/ui/quest_journal.tscn),
#     comme la touche Tab ou J (action "toggle_quests") ;
#   - dessous, la boussole du Royal Leap (scenes/ui/royal_leap.tscn), comme la touche M. Elle est là dès le
#     début, mais terne et sans effet tant que le tutoriel du départ ne l'a pas débloquée (drapeau
#     "royal_leap_unlocked") ;
#   - encore dessous, le bouton de l'inventaire (scenes/ui/inventory.tscn), comme la touche I ;
#   - puis le bouton d'aide « ? » (scenes/ui/help_panel.tscn), comme la touche H ;
#   Les 4 boutons font 20 x 20 (assets/ui/buttons/, faits par tools/make_ui_icons.py), contour doré au survol ;
#   - le suivi de quête, façon Genshin Impact : quand une quête commence, avance ou se termine,
#     une bande sombre glisse depuis la gauche avec l'écusson de la quête, son titre en doré et
#     l'objectif en cours, puis repart après quelques secondes. Plusieurs changements à la suite
#     s'affichent l'un après l'autre. Les courts messages (ex. "il faut 15 points de valeur")
#     passent par la même bande.
extends Control

# Temps d'affichage d'un changement de quête, en secondes.
const SHOW_SECONDS := 3.5
const SLIDE_SECONDS := 0.3
# Image de chaque écusson dans quest_shields.png (7 x 9 chacun).
const ICON_INDEX := {"main": 0, "side": 1, "done": 2, "notice": 3}
const ICONS := preload("res://assets/ui/quest_shields.png")
const GOLD := Color(0.97, 0.84, 0.52)
const WHITE := Color(0.96, 0.95, 0.92)

# Changements en attente : {"icon": ..., "title": ..., "text": ..., "highlight": vrai/faux}.
var queue: Array[Dictionary] = []
var showing: bool = false

@onready var button_frame: PanelContainer = $ButtonFrame
@onready var button: TextureButton = $ButtonFrame/Button
@onready var tracker: Control = $Tracker
@onready var icon: TextureRect = $Tracker/Icon
@onready var title_label: Label = $Tracker/Texts/Title
@onready var objective_label: Label = $Tracker/Texts/Objective
@onready var journal: Control = $Journal
@onready var leap_frame: PanelContainer = $LeapFrame
@onready var leap_button: TextureButton = $LeapFrame/LeapButton
@onready var help_frame: PanelContainer = $HelpFrame
@onready var help_button: TextureButton = $HelpFrame/HelpButton
@onready var inventory_frame: PanelContainer = $InventoryFrame
@onready var inventory_button: TextureButton = $InventoryFrame/InventoryButton


func _ready() -> void:
	# On est prévenu quand les quêtes changent (signaux du gestionnaire Progress).
	Progress.quest_started.connect(func(id): _add_quest(id, Progress.get_objective_text(id), false))
	Progress.quest_advanced.connect(func(id): _add_quest(id, Progress.get_objective_text(id), true))
	Progress.quest_completed.connect(func(id): _add_quest(id, Progress.ui_texts.get("quest_complete", ""), true))
	Progress.notice.connect(_on_notice)
	# "pressed" est le signal envoyé par un bouton quand on clique dessus.
	button.pressed.connect(_toggle)
	leap_button.pressed.connect(func(): get_tree().call_group("royal_leap", "request_open"))
	leap_frame.add_to_group("royal_leap_icon")
	help_button.pressed.connect(func(): get_tree().call_group("help_panel", "toggle"))
	inventory_button.pressed.connect(func(): get_tree().call_group("inventory_screen", "toggle"))
	inventory_frame.add_to_group("inventory_icon")
	# Le bouton et la touche doivent marcher même quand le jeu est en pause (panneau ouvert).
	process_mode = Node.PROCESS_MODE_ALWAYS
	tracker.visible = false


# Godot appelle _process() à chaque image : on décide ce qui est visible.
func _process(_delta: float) -> void:
	# Rien n'est affiché hors des cartes (les cartes font partie du groupe "map", voir map.gd).
	var scene := get_tree().current_scene
	var on_map := scene != null and scene.is_in_group("map")
	button_frame.visible = on_map
	leap_frame.visible = on_map
	help_frame.visible = on_map
	inventory_frame.visible = on_map
	# Boussole terne (et sans effet) tant que le Royal Leap n'est pas débloqué.
	var unlocked: bool = Progress.get_flag("royal_leap_unlocked")
	leap_frame.modulate = Color.WHITE if unlocked else Color(0.55, 0.55, 0.58, 0.85)
	leap_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if unlocked else Control.CURSOR_ARROW
	# Le suivi attend son tour : sur une carte, panneau des quêtes fermé, jeu pas en pause.
	if not showing and not queue.is_empty() and on_map and not journal.is_open and not get_tree().paused:
		_show(queue.pop_front())


# _input() reçoit les touches AVANT l'interface de Godot. C'est important pour Tab :
# sinon Godot l'utilise pour passer d'un bouton à l'autre ("focus") et elle ne nous arrive jamais.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_quests") and button_frame.visible and not journal.is_open:
		get_viewport().set_input_as_handled()
		_toggle()


# Ouvre ou ferme le panneau des quêtes.
func _toggle() -> void:
	journal.toggle()


func _add_quest(quest_id: String, text: String, highlight: bool) -> void:
	var definition: Dictionary = Progress.quest_definitions.get(quest_id, {})
	var kind: String = "done" if Progress.get_state(quest_id) == Progress.DONE else definition.get("category", "side")
	queue.append({"icon": kind, "title": definition.get("title", quest_id), "text": text, "highlight": highlight})


# Court message (ex. passage fermé : il faut plus de valeur), s'il n'est pas déjà affiché ou en attente.
func _on_notice(text: String) -> void:
	for waiting in queue:
		if waiting["text"] == text:
			return
	if showing and objective_label.text == text:
		return
	queue.append({"icon": "notice", "title": "", "text": text, "highlight": false})


func _show(change: Dictionary) -> void:
	showing = true
	var atlas := AtlasTexture.new()
	atlas.atlas = ICONS
	atlas.region = Rect2(ICON_INDEX[change["icon"]] * 7, 0, 7, 9)
	icon.texture = atlas
	title_label.text = change["title"]
	title_label.visible = change["title"] != ""
	objective_label.text = change["text"]
	objective_label.add_theme_color_override("font_color", GOLD if change["highlight"] else WHITE)
	tracker.visible = true

	# La bande glisse depuis la gauche en apparaissant.
	tracker.modulate.a = 0.0
	tracker.position.x = -20.0
	var tween := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(tracker, "modulate:a", 1.0, SLIDE_SECONDS)
	tween.tween_property(tracker, "position:x", 28.0, SLIDE_SECONDS)
	# Un objectif qui avance s'allume en doré, puis redevient blanc.
	if change["highlight"]:
		tween.tween_method(func(c): objective_label.add_theme_color_override("font_color", c), GOLD, WHITE, 1.2).set_delay(0.8)

	await get_tree().create_timer(SHOW_SECONDS).timeout
	var away := create_tween().set_parallel(true)
	away.tween_property(tracker, "modulate:a", 0.0, SLIDE_SECONDS)
	away.tween_property(tracker, "position:x", 8.0, SLIDE_SECONDS)
	await away.finished
	tracker.visible = false
	showing = false
