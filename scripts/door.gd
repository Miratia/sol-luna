# Porte : une zone invisible qui envoie le joueur vers une autre carte quand il y entre.
# "@tool" fait aussi tourner ce script dans l'éditeur : on voit la vraie taille de la zone.
@tool
extends Area2D

# Carte de destination (un fichier .tscn), choisie dans l'Inspecteur.
@export_file("*.tscn") var target_map: String = ""

# Nom du point d'arrivée dans la carte de destination (un Marker2D dans SpawnPoints, ex. "FromHall").
@export var target_spawn: String = ""

# Taille de la zone en pixels. À chaque changement, on met la forme de collision à jour.
@export var size: Vector2 = Vector2(16, 16):
	set(value):
		size = value
		_update_shape()


func _ready() -> void:
	_update_shape()
	# Dans l'éditeur, on ne fait rien d'autre (pas de changement de carte !).
	if Engine.is_editor_hint():
		return
	# "body_entered" est un signal : Area2D le déclenche quand un corps entre dans la zone.
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	# Seul le joueur (qui fait partie du groupe "player") passe par les portes.
	if body.is_in_group("player"):
		Game.change_map(target_map, target_spawn)


func _update_shape() -> void:
	var collision := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if collision == null:
		return
	# Chaque porte a sa propre forme : sinon, changer la taille d'une porte
	# changerait celle de toutes les autres.
	var rect := RectangleShape2D.new()
	rect.size = size
	collision.shape = rect
