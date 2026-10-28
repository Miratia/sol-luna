# PNJ (personnage non joueur) réutilisable : on le place sur une carte et on règle,
# dans l'Inspecteur, son apparence, sa direction, son dialogue et sa façon de parler.
# Avec un rayon de promenade (wander_radius), il se promène tout seul autour de sa place.
extends StaticBody2D

const SPEECH_BUBBLE_SCENE := preload("res://scenes/ui/speech_bubble.tscn")
# Contour lumineux affiché quand le joueur peut parler au PNJ.
const OUTLINE_SHADER := preload("res://scenes/characters/outline.gdshader")

# Identifiant du personnage dans dialogues/characters.json (ex. "baker") : sert à afficher son nom.
@export var character_id: String = ""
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
# Faux = le PNJ ne réagit pas au joueur (par exemple un PNJ qui traverse une scène scriptée).
@export var interactive: bool = true
# Promenade : rayon en cases autour de sa place de départ (0 = il ne bouge pas tout seul).
# Il fait une pause, regarde parfois autour de lui, puis marche vers un point au hasard dans ce rayon.
@export var wander_radius: int = 0
# Présent seulement si TOUS ces drapeaux sont vrais (séparés par "+", vide = toujours), et absent dès que
# le drapeau hide_if est vrai (ex. les villageois rentrent chez eux la nuit). Comme quest_object.gd.
@export var show_if: String = ""
@export var hide_if: String = ""

# Promenade : vitesse de marche (pixels par seconde) et durée des pauses (secondes, au hasard entre les deux).
const WANDER_SPEED := 22.0
const WANDER_PAUSE_MIN := 1.5
const WANDER_PAUSE_MAX := 4.5

# Le joueur, quand il est assez près pour parler (sinon : null, c'est-à-dire "personne").
var player_nearby: Node2D = null
# La bulle affichée en ce moment (null s'il n'y en a pas).
var bubble: Node2D = null
# Direction regardée au départ : le PNJ y revient à la fin d'un dialogue.
var start_facing: String = "down"
# Promenade : place de départ, point visé, vrai pendant qu'il marche, temps de pause restant,
# et temps passé sans avancer (s'il est coincé, il abandonne ce point).
var home := Vector2.ZERO
var wander_target := Vector2.ZERO
var is_strolling: bool = false
var pause_left: float = 0.0
var stuck_time: float = 0.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var talk_zone: Area2D = $TalkZone
@onready var name_label: Label = $NameLabel


func _ready() -> void:
	if sprite_frames != null:
		sprite.sprite_frames = sprite_frames
	sprite.play("idle_" + facing)
	start_facing = facing
	home = position
	# Chacun commence sa première pause à un moment différent : ils ne partent pas tous ensemble.
	pause_left = randf_range(0.0, WANDER_PAUSE_MAX)
	# Le nom s'affiche juste au-dessus de la tête (les textes viennent de dialogues/characters.json).
	name_label.text = Dialogue.get_character_name(character_id)
	name_label.visible = name_label.text != ""
	name_label.position.y = -(head_height + 11)
	# Chaque PNJ a son propre "matériau" de contour, pour l'allumer sans allumer les autres.
	var outline := ShaderMaterial.new()
	outline.shader = OUTLINE_SHADER
	sprite.material = outline
	sprite.frame_changed.connect(_update_outline_region)
	sprite.animation_changed.connect(_update_outline_region)
	_update_outline_region()
	_set_talk_hint(false)
	# TalkZone est une zone invisible autour du PNJ : on est prévenu quand le joueur y entre ou en sort.
	talk_zone.body_entered.connect(_on_body_entered)
	talk_zone.body_exited.connect(_on_body_exited)
	# Quand on peut lui parler, le mot « › Talk » s'affiche à côté de lui (voir scripts/interact_prompt.gd).
	add_to_group("interactable")
	Progress.flag_changed.connect(_on_flag_changed)
	_update_presence()


func _on_flag_changed(_flag_name: String) -> void:
	_update_presence()


# Montre ou retire le PNJ selon les drapeaux (show_if, hide_if). Retiré, il ne bloque plus le passage
# et on ne peut plus lui parler (PROCESS_MODE_DISABLED le sort aussi du moteur physique).
func _update_presence() -> void:
	var present: bool = Progress.flags_all(show_if) and (hide_if == "" or not Progress.get_flag(hide_if))
	visible = present
	process_mode = Node.PROCESS_MODE_INHERIT if present else Node.PROCESS_MODE_DISABLED
	if not present:
		player_nearby = null


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and interactive:
		player_nearby = body
		if mode == "bubble":
			# Un PNJ "bulle" parle tout seul quand on s'approche.
			show_bubble()
		else:
			_set_talk_hint(true)
			# Tutoriel : la première fois, on apprend au joueur la touche pour parler.
			Progress.request_hint("talk")


func _on_body_exited(body: Node2D) -> void:
	if body == player_nearby:
		player_nearby = null
		_set_talk_hint(false)


# Promenade, à chaque image du moteur physique (pour buter contre les obstacles).
func _physics_process(delta: float) -> void:
	if wander_radius <= 0:
		return
	# Il s'arrête pendant un dialogue, une scène scriptée, une bulle, ou quand le joueur vient lui parler.
	if Dialogue.is_active or Cutscene.is_playing or bubble != null or (interactive and player_nearby != null):
		if is_strolling:
			_end_stroll()
		return
	if not is_strolling:
		pause_left -= delta
		if pause_left > 0.0:
			return
		if randf() < 0.3:
			# Une fois sur trois environ, il regarde simplement ailleurs.
			face(["down", "up", "left", "right"][randi() % 4])
			pause_left = randf_range(WANDER_PAUSE_MIN, WANDER_PAUSE_MAX)
			return
		# Un point au hasard dans le rayon, autour de sa place de départ.
		var angle := randf() * TAU
		var distance := randf_range(0.3, 1.0) * wander_radius * 16.0
		wander_target = home + Vector2(cos(angle), sin(angle)) * distance
		is_strolling = true
		stuck_time = 0.0
		return
	var to_target := wander_target - position
	if to_target.length() < 2.0:
		_end_stroll()
		return
	var motion := to_target.normalized() * WANDER_SPEED * delta
	_play_walk(motion)
	var before := position
	# move_and_collide avance jusqu'au premier obstacle (maison, haie, joueur...).
	if move_and_collide(motion) != null or position.distance_to(before) < motion.length() * 0.3:
		stuck_time += delta
		if stuck_time > 0.4:
			_end_stroll()
	else:
		stuck_time = 0.0


# Fin d'une marche : il s'arrête et fait une pause.
func _end_stroll() -> void:
	is_strolling = false
	stop_walking()
	pause_left = randf_range(WANDER_PAUSE_MIN, WANDER_PAUSE_MAX)


# Quand le joueur est tout près et appuie sur la touche d'action, on lui parle.
func _unhandled_input(event: InputEvent) -> void:
	if player_nearby != null and not Dialogue.is_active and not Cutscene.is_playing and event.is_action_pressed("interact"):
		# On "consomme" la touche : un autre PNJ proche ne réagira pas au même appui.
		get_viewport().set_input_as_handled()
		interact()


func interact() -> void:
	# Le PNJ et le joueur se tournent l'un vers l'autre.
	face_toward(player_nearby.global_position)
	player_nearby.face(_opposite(facing))
	if mode == "conversation":
		# Le contour disparaît pendant la conversation, puis revient si le joueur est encore là.
		_set_talk_hint(false)
		await Dialogue.start_conversation(dialogue_id)
		_set_talk_hint(player_nearby != null)
		face(start_facing)
	else:
		show_bubble()


# Montre (ou cache) le contour lumineux qui indique qu'on peut parler au PNJ.
func _set_talk_hint(on: bool) -> void:
	(sprite.material as ShaderMaterial).set_shader_parameter("enabled", on)


# Pour le mot affiché à côté du PNJ (scripts/interact_prompt.gd) : "talk" quand on peut lui parler,
# "" sinon (joueur loin, ou bulle déjà en train de s'afficher).
func prompt_kind() -> String:
	if player_nearby == null or not interactive or bubble != null:
		return ""
	return "talk"


# Point à côté duquel le mot s'affiche : à droite du personnage, à mi-hauteur.
func prompt_anchor() -> Vector2:
	return global_position + Vector2(9, -head_height * 0.55)


# Donne au contour la zone de l'image en cours dans la planche de sprites (voir outline.gdshader).
func _update_outline_region() -> void:
	var texture := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	if texture is AtlasTexture:
		var sheet_size := Vector2(texture.atlas.get_size())
		var region: Rect2 = texture.region
		(sprite.material as ShaderMaterial).set_shader_parameter("frame_region",
			Vector4(region.position.x / sheet_size.x, region.position.y / sheet_size.y,
				region.size.x / sheet_size.x, region.size.y / sheet_size.y))


# Affiche les répliques du PNJ dans une bulle au-dessus de sa tête (si aucune bulle n'est déjà là).
func show_bubble() -> void:
	if bubble != null:
		return
	var variant := Dialogue.pick_variant(Dialogue.load_dialogue(dialogue_id))
	if variant.get("lines", []).is_empty():
		return
	bubble = SPEECH_BUBBLE_SCENE.instantiate()
	# Le bout de la pointe se place juste au-dessus de la tête ; le nom est caché pendant ce temps.
	bubble.position = Vector2(0, -(head_height + 2))
	add_child(bubble)
	name_label.visible = false
	# La bulle disparaît toute seule après la dernière réplique.
	await bubble.say(variant["lines"])
	bubble = null
	Dialogue.apply_effects(variant.get("on_end", {}))
	name_label.visible = name_label.text != ""
	face(start_facing)


# Tourne le PNJ vers un point (par exemple la position du joueur).
func face_toward(target: Vector2) -> void:
	var offset := target - global_position
	if abs(offset.x) >= abs(offset.y):
		facing = "left" if offset.x < 0 else "right"
	else:
		facing = "up" if offset.y < 0 else "down"
	sprite.play("idle_" + facing)


# Marche scriptée (voir cutscene.gd) : un petit pas, avec l'animation de marche.
func walk_step(motion: Vector2) -> void:
	position += motion
	_play_walk(motion)


# Tourne le PNJ dans le sens de la marche et joue l'animation de marche.
func _play_walk(motion: Vector2) -> void:
	if abs(motion.x) >= abs(motion.y):
		facing = "left" if motion.x < 0 else "right"
	else:
		facing = "up" if motion.y < 0 else "down"
	sprite.play("walk_" + facing)


func stop_walking() -> void:
	sprite.play("idle_" + facing)


# Tourne le PNJ vers une direction ("left", "right", "up" ou "down").
func face(direction: String) -> void:
	facing = direction
	sprite.play("idle_" + facing)


func _opposite(direction: String) -> String:
	return {"left": "right", "right": "left", "up": "down", "down": "up"}[direction]
