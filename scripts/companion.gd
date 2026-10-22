# Le jumeau compagnon : celui que le joueur n'a pas choisi.
# Il marche sur la trace du joueur (voir player.gd), toujours à la même distance derrière lui.
# Il n'a pas de collision : il ne peut ni bloquer le joueur, ni se coincer dans un mur.
extends Node2D

# Distance entre le joueur et le compagnon, mesurée le long du chemin suivi, en pixels.
const FOLLOW_DISTANCE := 20.0

# Animations de chaque jumeau (les mêmes fichiers que pour le joueur).
@export var sol_frames: SpriteFrames
@export var luna_frames: SpriteFrames

# Le joueur à suivre (donné par la carte, voir map.gd).
var player: Node2D = null
# Direction regardée.
var facing: String = "down"
# Faux pendant une scène scriptée : le compagnon ne suit plus la trace, c'est la scène qui le déplace.
var is_following: bool = true

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	# Le compagnon est l'AUTRE jumeau : Luna si le joueur a choisi Sol, et inversement.
	if Game.chosen_twin == "luna":
		sprite.sprite_frames = sol_frames
	else:
		sprite.sprite_frames = luna_frames


# Appelée par la carte : on commence à suivre ce joueur, en se plaçant tout de suite derrière lui.
func follow(target_player: Node2D) -> void:
	player = target_player
	is_following = true
	facing = player.facing
	position = _point_behind_player()
	sprite.play("idle_" + facing)


func _physics_process(_delta: float) -> void:
	if player == null or not is_following:
		return
	var target := _point_behind_player()
	var motion := target - position
	if motion.length() < 0.01:
		# Le joueur ne bouge pas : le compagnon attend, et se tourne comme lui (les jumeaux tournent
		# ensemble, par exemple vers un PNJ à qui le joueur parle, ou quand le joueur se tourne sur place).
		facing = player.facing
		sprite.play("idle_" + facing)
		return
	position = target
	# On regarde dans la direction du déplacement (horizontal ou vertical, selon le plus grand).
	if abs(motion.x) >= abs(motion.y):
		facing = "left" if motion.x < 0 else "right"
	else:
		facing = "up" if motion.y < 0 else "down"
	sprite.play("walk_" + facing)


# Pendant une scène scriptée : le compagnon arrête de suivre le joueur.
func stop_following() -> void:
	is_following = false


# Marche scriptée (voir cutscene.gd) : un petit pas, avec l'animation de marche.
func walk_step(motion: Vector2) -> void:
	position += motion
	if abs(motion.x) >= abs(motion.y):
		facing = "left" if motion.x < 0 else "right"
	else:
		facing = "up" if motion.y < 0 else "down"
	sprite.play("walk_" + facing)


func stop_walking() -> void:
	sprite.play("idle_" + facing)


# Tourne le compagnon vers une direction (pendant une scène, par exemple).
func face(direction: String) -> void:
	facing = direction
	sprite.play("idle_" + facing)


# Trouve le point de la trace situé à FOLLOW_DISTANCE pixels derrière le joueur.
# On part du joueur et on remonte la trace segment par segment, en additionnant les longueurs.
func _point_behind_player() -> Vector2:
	var trail: Array[Vector2] = player.trail
	if trail.is_empty():
		return player.position
	var remaining := FOLLOW_DISTANCE
	var current: Vector2 = player.position
	for i in range(trail.size() - 1, -1, -1):
		var previous: Vector2 = trail[i]
		var segment := current.distance_to(previous)
		if segment >= remaining:
			# Le bon point est sur ce segment : on s'arrête au bon endroit entre les deux points.
			return current.move_toward(previous, remaining)
		remaining -= segment
		current = previous
	# La trace est trop courte : on reste au point le plus ancien.
	return trail[0]
