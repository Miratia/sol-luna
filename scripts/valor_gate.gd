# Passage fermé : un mur invisible qui bloque le joueur
#   - tant qu'il n'a pas payé le prix du passage ("gate_costs" dans dialogues/economy.json) : quand il
#     s'y présente avec assez de Valor, elle est dépensée et le passage s'ouvre pour de bon (Progress.open_gate) ;
#     sinon un message lui dit combien il lui en faut ;
#   - ou tant qu'une quête du tutoriel est en cours ("finish_first", ex. regarder la carte du royaume) :
#     le message est le "gate_notice" de cette quête.
# Dès que le passage est permis, le mur disparaît.
# Ces passages sont créés par tools/build_map.py (lignes ;valor_gate= et ;quest_gate= d'un plan de carte).
# "@tool" fait aussi tourner ce script dans l'éditeur : on voit la vraie taille du mur.
@tool
extends StaticBody2D

# Quête à laquelle ce passage mène (son prix : "gate_costs" dans economy.json).
@export var quest_id: String = ""
# Quête à terminer avant de pouvoir passer (vide = aucune) : le passage reste fermé tant qu'elle est en cours.
@export var finish_first: String = ""

# Taille du passage en pixels. À chaque changement, on met les formes de collision à jour.
@export var size: Vector2 = Vector2(16, 16):
	set(value):
		size = value
		_update_shapes()

@onready var notice_zone: Area2D = $NoticeZone


func _ready() -> void:
	_update_shapes()
	if Engine.is_editor_hint():
		return
	notice_zone.body_entered.connect(_on_body_entered)
	Progress.quests_changed.connect(_check_open)
	_check_open()


func _waiting_for_quest() -> bool:
	return finish_first != "" and Progress.get_state(finish_first) == Progress.ACTIVE


# Passage payé (ou gratuit), et pas de quête à finir d'abord : le mur est retiré de la carte.
func _check_open() -> void:
	if Progress.is_gate_open(quest_id) and not _waiting_for_quest():
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	if _waiting_for_quest():
		Progress.notice.emit(Progress.quest_definitions.get(finish_first, {}).get("gate_notice", ""))
		return
	var cost := Progress.get_gate_cost(quest_id)
	if Progress.open_gate(quest_id):
		# Le joueur avait de quoi payer : la Valor est dépensée, le passage s'ouvre.
		Progress.notice.emit(String(Progress.ui_texts.get("valor_gate_paid", "")).format([cost]))
		queue_free()
	else:
		Progress.notice.emit(String(Progress.ui_texts.get("valor_gate", "")).format([cost]))
		# La première fois : le tutoriel de la Valor (ce qu'elle est, où la voir, la gagner, la dépenser).
		get_tree().call_group("valor_bar", "run_tutorial")


func _update_shapes() -> void:
	var wall := get_node_or_null("CollisionShape2D") as CollisionShape2D
	var zone := get_node_or_null("NoticeZone/CollisionShape2D") as CollisionShape2D
	if wall == null or zone == null:
		return
	var wall_rect := RectangleShape2D.new()
	wall_rect.size = size
	wall.shape = wall_rect
	# La zone du message dépasse un peu du mur : le joueur la touche avant d'être bloqué.
	var zone_rect := RectangleShape2D.new()
	zone_rect.size = size + Vector2(8, 8)
	zone.shape = zone_rect
