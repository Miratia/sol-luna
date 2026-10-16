# Bandeau d'événement, façon Genshin Impact : le jeu se floute, un emblème doré apparaît au centre,
# avec une petite ligne au-dessus (ex. "Main quest"), un grand titre, un trait lumineux qui s'étire
# et une étiquette dorée ("New quest", "Quest complete", "Item found").
# Il apparaît :
#   - au début d'une quête principale ("category": "main" dans quests.json) ;
#   - à la fin d'une quête principale ;
#   - quand on trouve un objet important (dialogues/items.json, effet de dialogue "find_item").
# Plusieurs événements à la suite s'enchaînent. Le jeu est en pause pendant le bandeau, qui se ferme
# tout seul après DISPLAY_SECONDS, ou plus tôt avec la touche d'action.
extends Control

const APPEAR_SECONDS := 0.45
const DISPLAY_SECONDS := 3.0
const DISAPPEAR_SECONDS := 0.4
# On ne peut pas fermer le bandeau avant ce délai (pour ne pas le rater par un appui en trop).
const MIN_SECONDS := 0.7

# Événements en attente : {"caption": ..., "title": ..., "tag": ...}.
var queue: Array[Dictionary] = []
var showing: bool = false
var elapsed: float = 0.0
var skip_requested: bool = false

@onready var backdrop: ColorRect = $Backdrop
@onready var emblem: TextureRect = $Emblem
@onready var caption: Label = $Caption
@onready var title: Label = $Title
@onready var line: ColorRect = $Line
@onready var tag: Control = $Tag
@onready var tag_text: Label = $Tag/Pill/Text


func _ready() -> void:
	# Le bandeau marche pendant la pause (c'est lui qui la met).
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	Progress.quest_started.connect(_on_quest_started)
	Progress.quest_completed.connect(_on_quest_completed)
	Progress.item_found.connect(_on_item_found)


func _on_quest_started(quest_id: String) -> void:
	if _is_main(quest_id):
		_add(_text("event_main_quest"), _quest_title(quest_id), _text("event_new_quest"))


func _on_quest_completed(quest_id: String) -> void:
	if _is_main(quest_id):
		_add(_text("event_main_quest"), _quest_title(quest_id), _text("event_quest_complete"))


func _on_item_found(item_id: String) -> void:
	var item: Dictionary = Progress.item_definitions.get(item_id, {})
	_add(_text("event_item"), item.get("name", item_id), _text("event_item_found"))


func _is_main(quest_id: String) -> bool:
	return Progress.quest_definitions.get(quest_id, {}).get("category", "") == "main"


func _quest_title(quest_id: String) -> String:
	return Progress.quest_definitions.get(quest_id, {}).get("title", quest_id)


func _text(key: String) -> String:
	return Progress.ui_texts.get(key, "")


func _add(caption_text: String, title_text: String, tag_text_value: String) -> void:
	queue.append({"caption": caption_text, "title": title_text, "tag": tag_text_value})


# On attend un bon moment pour montrer le bandeau : sur une carte, pas pendant un changement
# de carte, et pas quand le panneau des quêtes est ouvert (le jeu est alors déjà en pause).
func _process(delta: float) -> void:
	if showing:
		elapsed += delta
		return
	if queue.is_empty() or get_tree().paused or Game.is_changing_map:
		return
	var scene := get_tree().current_scene
	if scene != null and scene.is_in_group("map"):
		_show(queue.pop_front())


func _input(event: InputEvent) -> void:
	if not showing:
		return
	# Pendant le bandeau, les touches ne vont pas au jeu (pas de dialogue lancé par erreur).
	if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		if elapsed >= MIN_SECONDS:
			skip_requested = true
	if event is InputEventKey:
		get_viewport().set_input_as_handled()


func _show(event: Dictionary) -> void:
	showing = true
	elapsed = 0.0
	skip_requested = false
	get_tree().paused = true
	caption.text = event["caption"]
	title.text = event["title"]
	tag_text.text = event["tag"]
	visible = true

	# Apparition : fondu du fond, l'emblème grossit puis se pose, les textes montent un peu,
	# le trait s'étire depuis le centre, l'étiquette arrive en dernier.
	modulate.a = 1.0
	backdrop.modulate.a = 0.0
	emblem.modulate.a = 0.0
	emblem.scale = Vector2(1.8, 1.8)
	for label in [caption, title]:
		label.modulate.a = 0.0
	caption.position.y = 74.0
	title.position.y = 83.0
	line.scale.x = 0.0
	tag.modulate.a = 0.0
	var tween := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(backdrop, "modulate:a", 1.0, APPEAR_SECONDS)
	tween.tween_property(emblem, "modulate:a", 1.0, APPEAR_SECONDS)
	tween.tween_property(emblem, "scale", Vector2.ONE, APPEAR_SECONDS).set_trans(Tween.TRANS_BACK)
	tween.tween_property(caption, "modulate:a", 1.0, APPEAR_SECONDS).set_delay(0.15)
	tween.tween_property(caption, "position:y", 70.0, APPEAR_SECONDS).set_delay(0.15)
	tween.tween_property(title, "modulate:a", 1.0, APPEAR_SECONDS).set_delay(0.25)
	tween.tween_property(title, "position:y", 79.0, APPEAR_SECONDS).set_delay(0.25)
	tween.tween_property(line, "scale:x", 1.0, APPEAR_SECONDS * 1.5).set_delay(0.3)
	tween.tween_property(tag, "modulate:a", 1.0, APPEAR_SECONDS).set_delay(0.5)

	# On attend la fin du temps d'affichage, ou un appui sur la touche d'action.
	while elapsed < DISPLAY_SECONDS and not skip_requested:
		await get_tree().process_frame

	var fade := create_tween()
	fade.tween_property(self, "modulate:a", 0.0, DISAPPEAR_SECONDS)
	await fade.finished
	visible = false
	showing = false
	get_tree().paused = false
