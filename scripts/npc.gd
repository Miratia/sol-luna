# PNJ (personnage non joueur) réutilisable : on le place sur une carte et on règle,
# dans l'Inspecteur, son apparence, sa direction, son dialogue et sa façon de parler.
extends StaticBody2D

# Animations du personnage (un fichier SpriteFrames de scenes/characters/, ex. auberon_frames.tres).
@export var sprite_frames: SpriteFrames
# Direction regardée au départ.
@export_enum("down", "up", "left", "right") var facing: String = "down"
# Identifiant du dialogue : nom du fichier JSON dans dialogues/, sans ".json".
@export var dialogue_id: String = ""
# Façon de parler : "conversation" (boîte en bas de l'écran, le joueur fait avancer le texte)
# ou "bubble" (bulle au-dessus du PNJ, quand le héros n'a pas besoin de répondre).
@export_enum("conversation", "bubble") var mode: String = "conversation"
# Hauteur du personnage en pixels (36 pour un enfant, 42 pour un adulte) :
# sert à placer les bulles juste au-dessus de sa tête.
@export var head_height: int = 36

# Le joueur, quand il est assez près pour parler (sinon : null, c'est-à-dire "personne").
var player_nearby: Node2D = null

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var talk_indicator: AnimatedSprite2D = $TalkIndicator
@onready var talk_zone: Area2D = $TalkZone


func _ready() -> void:
	if sprite_frames != null:
		sprite.sprite_frames = sprite_frames
	sprite.play("idle_" + facing)
	# Les bulles "..." flottent au-dessus de la tête, et restent cachées tant que le joueur est loin.
	talk_indicator.position.y = -(head_height + 10)
	talk_indicator.visible = false
	# TalkZone est une zone invisible autour du PNJ : on est prévenu quand le joueur y entre ou en sort.
	talk_zone.body_entered.connect(_on_body_entered)
	talk_zone.body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_nearby = body
		talk_indicator.visible = true
		talk_indicator.play("default")


func _on_body_exited(body: Node2D) -> void:
	if body == player_nearby:
		player_nearby = null
		talk_indicator.visible = false


# Quand le joueur est tout près et appuie sur la touche d'action, on lui parle.
func _unhandled_input(event: InputEvent) -> void:
	if player_nearby != null and not Dialogue.is_active and event.is_action_pressed("interact"):
		# On "consomme" la touche : un autre PNJ proche ne réagira pas au même appui.
		get_viewport().set_input_as_handled()
		interact()


func interact() -> void:
	# Le PNJ et le joueur se tournent l'un vers l'autre.
	face_toward(player_nearby.global_position)
	player_nearby.face(_opposite(facing))
	if mode == "conversation":
		# Les "..." disparaissent pendant la conversation, puis reviennent si le joueur est encore là.
		talk_indicator.visible = false
		await Dialogue.start_conversation(dialogue_id)
		talk_indicator.visible = player_nearby != null
	else:
		# Étape suivante (7c) : afficher la bulle au-dessus du PNJ.
		print("Bulle demandée : ", dialogue_id)


# Tourne le PNJ vers un point (par exemple la position du joueur).
func face_toward(target: Vector2) -> void:
	var offset := target - global_position
	if abs(offset.x) >= abs(offset.y):
		facing = "left" if offset.x < 0 else "right"
	else:
		facing = "up" if offset.y < 0 else "down"
	sprite.play("idle_" + facing)


func _opposite(direction: String) -> String:
	return {"left": "right", "right": "left", "up": "down", "down": "up"}[direction]
