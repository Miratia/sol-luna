# Objectifs en haut à gauche de l'écran : un petit bouton (un parchemin) toujours visible
# sur les cartes, et un cadre avec les quêtes en cours qu'on ouvre ou ferme :
#   - en cliquant sur le bouton,
#   - avec la touche Tab ou J (action "toggle_quests"),
#   - automatiquement, quelques secondes, quand une quête change.
extends Control

# Durée du message "quête terminée", en secondes.
const COMPLETE_MESSAGE_SECONDS := 2.0
# Durée d'ouverture automatique du cadre quand une quête change, en secondes.
const AUTO_OPEN_SECONDS := 4.0

# Vrai quand le joueur a ouvert le cadre lui-même (il reste ouvert jusqu'à ce qu'il le ferme).
var opened_by_player: bool = false
# Temps restant d'ouverture automatique (0 = pas d'ouverture automatique en cours).
var auto_open_time: float = 0.0
# Vrai pendant l'affichage du message "quête terminée".
var showing_message: bool = false

@onready var button_frame: PanelContainer = $ButtonFrame
@onready var button: TextureButton = $ButtonFrame/Button
@onready var panel: PanelContainer = $Panel
@onready var text_label: Label = $Panel/Text


func _ready() -> void:
	# On est prévenu quand les quêtes changent (signaux du gestionnaire Progress).
	Progress.quests_changed.connect(_on_quests_changed)
	Progress.quest_completed.connect(_on_quest_completed)
	Progress.notice.connect(_on_notice)
	# Quand la valeur change, la mention "(15 Valor needed)" peut disparaître : on réécrit la liste.
	Progress.valor_changed.connect(func(_amount): _refresh())
	# "pressed" est le signal envoyé par un bouton quand on clique dessus.
	button.pressed.connect(_toggle)
	_refresh()


# Godot appelle _process() à chaque image : on décide ce qui est visible.
func _process(delta: float) -> void:
	auto_open_time = max(0.0, auto_open_time - delta)
	# Rien n'est affiché hors des cartes (les cartes font partie du groupe "map", voir map.gd).
	var scene := get_tree().current_scene
	var on_map := scene != null and scene.is_in_group("map")
	button_frame.visible = on_map
	var is_open := opened_by_player or auto_open_time > 0.0 or showing_message
	panel.visible = on_map and is_open


# _input() reçoit les touches AVANT l'interface de Godot. C'est important pour Tab :
# sinon Godot l'utilise pour passer d'un bouton à l'autre ("focus") et elle ne nous arrive jamais.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_quests") and button_frame.visible:
		get_viewport().set_input_as_handled()
		_toggle()


# Ouvre ou ferme le cadre des objectifs.
func _toggle() -> void:
	var is_open := opened_by_player or auto_open_time > 0.0
	opened_by_player = not is_open
	auto_open_time = 0.0


# Réécrit la liste des objectifs en cours (un par ligne).
func _refresh() -> void:
	if showing_message:
		return
	var lines: Array[String] = []
	for quest_id in Progress.get_active_quests():
		lines.append("- " + Progress.get_objective_text(quest_id))
	if lines.is_empty():
		# Aucune quête en cours : on le dit, pour que le cadre ne soit jamais vide.
		lines.append(Progress.ui_texts.get("no_quest", ""))
	text_label.text = "\n".join(lines)


func _on_quests_changed() -> void:
	_refresh()
	# Le cadre s'ouvre tout seul quelques secondes, pour que le joueur voie le changement.
	auto_open_time = AUTO_OPEN_SECONDS


# Une quête est terminée : message pendant quelques secondes, puis l'objectif suivant.
func _on_quest_completed(_quest_id: String) -> void:
	await _show_message(Progress.ui_texts.get("quest_complete", ""))
	auto_open_time = AUTO_OPEN_SECONDS


# Court message envoyé par Progress (ex. passage fermé : il faut plus de valeur).
func _on_notice(text: String) -> void:
	if not showing_message:
		await _show_message(text)


# Affiche un message dans le cadre pendant quelques secondes, puis remet les objectifs.
func _show_message(text: String) -> void:
	showing_message = true
	text_label.text = text
	await get_tree().create_timer(COMPLETE_MESSAGE_SECONDS).timeout
	showing_message = false
	_refresh()
