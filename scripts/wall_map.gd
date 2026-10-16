# Tableau de la carte du royaume, accroché au mur (lettre "m" dans un plan de carte, voir tools/build_map.py).
# Quand le joueur est devant, le tableau s'entoure d'un contour doré ; avec la touche d'action,
# la carte s'ouvre en grand (scenes/ui/kingdom_map_view.tscn).
# Tutoriel : la quête "ch1_kingdom_map" (regarder la carte) se termine la première fois qu'on la regarde,
# et un encadré explique qu'on peut revenir ici pour se repérer.
extends Node2D

# Lieu où se trouve ce tableau : le repère « You are here » y est posé (identifiant dans kingdom_map.json).
@export var here_place: String = "fresco_hall"
# Quête terminée en regardant la carte.
const QUEST_ID := "ch1_kingdom_map"

# Le joueur, quand il est devant le tableau (sinon null).
var player_nearby: Node2D = null

@onready var sprite: Sprite2D = $Frame
@onready var zone: Area2D = $Zone
@onready var view: Control = $Layer/KingdomMapView


func _ready() -> void:
	zone.body_entered.connect(_on_body_entered)
	zone.body_exited.connect(_on_body_exited)
	# Devant le tableau, le mot « › Look » s'affiche à côté (voir scripts/interact_prompt.gd).
	add_to_group("interactable")


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_nearby = body


func _on_body_exited(body: Node2D) -> void:
	if body == player_nearby:
		player_nearby = null


func prompt_kind() -> String:
	return "look" if player_nearby != null and not view.is_open else ""


func prompt_anchor() -> Vector2:
	return global_position + Vector2(16, -24)


func _process(_delta: float) -> void:
	# Contour doré quand on peut regarder la carte.
	var can_look := player_nearby != null and not Dialogue.is_active and not Cutscene.is_playing
	(sprite.material as ShaderMaterial).set_shader_parameter("enabled", can_look)


func _unhandled_input(event: InputEvent) -> void:
	if player_nearby == null or Dialogue.is_active or Cutscene.is_playing or view.is_open:
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		# La première fois : l'encadré d'explication, et la quête du tutoriel est terminée.
		var first_time: bool = not Progress.get_flag("tutorial_kingdom_map")
		Progress.set_flag("tutorial_kingdom_map")
		view.open(here_place, first_time)
		if Progress.get_state(QUEST_ID) == Progress.ACTIVE:
			await view.closed
			Progress.complete_quest(QUEST_ID)
