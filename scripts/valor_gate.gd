# Passage fermé par la jauge de valeur : un mur invisible qui bloque le joueur tant qu'il n'a pas
# assez de points pour accéder à une quête ("required_valor" de la quête dans quests.json).
# Quand le joueur s'en approche trop tôt, un message lui dit combien de points il lui faut.
# Dès qu'il a assez de points, le mur disparaît.
# Ces passages sont créés par tools/build_map.py (ligne ;valor_gate= dans un plan de carte).
# "@tool" fait aussi tourner ce script dans l'éditeur : on voit la vraie taille du mur.
@tool
extends StaticBody2D

# Quête à laquelle ce passage mène (son "required_valor" donne le nombre de points nécessaires).
@export var quest_id: String = ""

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
	Progress.valor_changed.connect(func(_amount): _check_open())
	_check_open()


# Assez de valeur : le passage s'ouvre (le mur est retiré de la carte).
func _check_open() -> void:
	if Progress.can_access(quest_id):
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var text: String = Progress.ui_texts.get("valor_gate", "")
		Progress.notice.emit(text.format([Progress.get_required_valor(quest_id)]))
		Progress.request_hint("valor")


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
