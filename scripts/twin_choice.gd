# Écran de choix du jumeau jouable (Sol ou Luna), après la cinématique d'ouverture.
# L'écran est coupé en deux : à gauche le côté de Sol (lever de soleil), à droite celui de Luna (nuit étoilée).
# Le jumeau sélectionné est mis en avant : plus grand, il flotte doucement sur un halo de lumière, avec des
# particules (braises dorées pour Sol, étoiles pour Luna) ; l'autre côté s'assombrit.
# Les textes (question, aide, noms) sont lus dans dialogues/twin_choice.json.
#   ← / → (ou Q / D) : changer de jumeau      Espace / Entrée : confirmer
extends Control

const TEXTS_FILE := "res://dialogues/twin_choice.json"
# Scène lancée après le choix.
const NEXT_SCENE := "res://scenes/maps/fresco_hall.tscn"

# Les deux jumeaux, dans l'ordre de l'écran (gauche puis droite).
# Chaque identifiant correspond à un nœud enfant (Sol, Luna) et à une entrée du JSON.
const TWIN_IDS := ["sol", "luna"]

# Teinte du côté non sélectionné (assombri, un peu bleuté).
const DIMMED := Color(0.4, 0.4, 0.5)
# Couleur du nom de chaque jumeau quand il est sélectionné : doré pour Sol, argenté pour Luna.
const NAME_COLORS := [Color(1, 0.88, 0.5), Color(0.82, 0.88, 1)]
# Taille du jumeau : sélectionné, ou non.
const SELECTED_SCALE := 2.0
const UNSELECTED_SCALE := 1.7
# Durée des changements (agrandissement, éclairage), en secondes.
const SWITCH_SECONDS := 0.25
# Le jumeau sélectionné flotte : hauteur (en pixels) et vitesse du mouvement.
const BOB_HEIGHT := 2.0
const BOB_SPEED := 2.5
# Particules qui brillent (couleur au-dessus du blanc : la brillance du jeu les fait rayonner).
const EMBER_COLOR := Color(2.4, 1.5, 0.8)
const STAR_COLOR := Color(1.6, 1.8, 2.4)

# Numéro du jumeau sélectionné dans TWIN_IDS (0 = Sol, à gauche).
var selected: int = 0
# Vrai une fois le choix confirmé : on ignore alors les touches.
var is_done: bool = false
# Temps écoulé (pour le flottement et la pulsation du halo).
var time: float = 0.0
# Particules de chaque côté : celles du jumeau (seulement quand il est choisi) et celles du décor (toujours).
var twin_particles: Array = []

# Raccourcis vers les nœuds de la scène.
@onready var question_label: Label = $Question
@onready var hint_label: Label = $Hint
@onready var flash: ColorRect = $Flash
@onready var sides: Array = [$Sol, $Luna]


func _ready() -> void:
	load_texts()
	# Décor : poussière dorée qui flotte côté Sol, étoiles qui scintillent côté Luna.
	sides[0].add_child(_make_particles("dust", Vector2(80, 90), Vector2(78, 88)))
	sides[1].add_child(_make_particles("stars", Vector2(240, 70), Vector2(78, 68)))
	# Particules du jumeau : braises qui montent autour de Sol, étoiles autour de Luna.
	twin_particles = [_make_particles("embers", Vector2(80, 120), Vector2(22, 8)),
		_make_particles("twin_stars", Vector2(240, 100), Vector2(26, 30))]
	for i in sides.size():
		sides[i].add_child(twin_particles[i])
	update_selection(false)


func _process(delta: float) -> void:
	time += delta
	for i in sides.size():
		var twin: AnimatedSprite2D = sides[i].get_node("Twin")
		var halo: Sprite2D = sides[i].get_node("Halo")
		if i == selected:
			# Flottement doux (arrondi au pixel près, pour rester net) et halo qui pulse.
			twin.position.y = 132.0 - round((sin(time * BOB_SPEED) + 1.0) * 0.5 * BOB_HEIGHT)
			halo.self_modulate.a = 0.75 + 0.25 * sin(time * BOB_SPEED * 2.0)
		else:
			twin.position.y = 132.0


func _unhandled_input(event: InputEvent) -> void:
	if is_done:
		return
	# "ui_left" / "ui_right" : flèches. "move_left" / "move_right" : nos actions (Q / D aussi).
	if (event.is_action_pressed("ui_left") or event.is_action_pressed("move_left")) and selected != 0:
		selected = 0
		update_selection(true)
	elif (event.is_action_pressed("ui_right") or event.is_action_pressed("move_right")) and selected != 1:
		selected = 1
		update_selection(true)
	elif event.is_action_pressed("ui_accept"):
		confirm()


# Lit le JSON et écrit la question, l'aide et les noms dans les Labels.
func load_texts() -> void:
	var file := FileAccess.open(TEXTS_FILE, FileAccess.READ)
	if file == null:
		push_error("Impossible d'ouvrir " + TEXTS_FILE)
		return
	var data = JSON.parse_string(file.get_as_text())
	if data == null:
		push_error("Fichier JSON invalide : " + TEXTS_FILE)
		return
	question_label.text = data.get("question", "")
	hint_label.text = data.get("hint", "")
	for i in TWIN_IDS.size():
		var twin_data: Dictionary = data["twins"].get(TWIN_IDS[i], {})
		sides[i].get_node("Name").text = twin_data.get("name", "").to_upper()


# Met en avant le jumeau sélectionné et assombrit l'autre côté.
# animate = true : changement en douceur, avec un petit « pop » du jumeau choisi.
func update_selection(animate: bool) -> void:
	for i in sides.size():
		var is_selected: bool = i == selected
		var side: Node2D = sides[i]
		var twin: AnimatedSprite2D = side.get_node("Twin")
		var name_label: Label = side.get_node("Name")
		var halo: Sprite2D = side.get_node("Halo")
		var tint := Color.WHITE if is_selected else DIMMED
		# Le côté non sélectionné est déjà assombri en entier : le nom y garde une couleur claire.
		var name_color: Color = NAME_COLORS[i] if is_selected else Color(0.85, 0.85, 0.9)
		var size := Vector2.ONE * (SELECTED_SCALE if is_selected else UNSELECTED_SCALE)
		twin_particles[i].emitting = is_selected
		halo.visible = is_selected
		if not animate:
			side.modulate = tint
			name_label.modulate = name_color
			twin.scale = size
			continue
		var tween := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE)
		tween.tween_property(side, "modulate", tint, SWITCH_SECONDS)
		tween.tween_property(name_label, "modulate", name_color, SWITCH_SECONDS)
		if is_selected:
			# Petit « pop » : un peu plus grand, puis la bonne taille.
			var pop := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			pop.tween_property(twin, "scale", size * 1.12, SWITCH_SECONDS * 0.6)
			pop.tween_property(twin, "scale", size, SWITCH_SECONDS * 0.6)
		else:
			tween.tween_property(twin, "scale", size, SWITCH_SECONDS)


# Confirme le choix : éclair de lumière, petit saut du jumeau, puis on lance le jeu.
func confirm() -> void:
	is_done = true
	Game.chosen_twin = TWIN_IDS[selected]
	var twin: AnimatedSprite2D = sides[selected].get_node("Twin")
	var hop := create_tween().set_trans(Tween.TRANS_QUAD)
	hop.tween_property(twin, "offset:y", -28.0, 0.12).set_ease(Tween.EASE_OUT)
	hop.tween_property(twin, "offset:y", -22.0, 0.12).set_ease(Tween.EASE_IN)
	var light := create_tween()
	light.tween_property(flash, "color:a", 0.7, 0.15)
	light.tween_property(flash, "color:a", 0.0, 0.35)
	await light.finished
	Game.change_map(NEXT_SCENE, "")


# Crée un effet de particules : "dust" (poussière dorée), "stars" (étoiles du ciel),
# "embers" (braises autour de Sol), "twin_stars" (étoiles autour de Luna).
# center : centre de la zone où elles naissent ; extents : demi-largeur et demi-hauteur de cette zone.
func _make_particles(preset: String, center: Vector2, extents: Vector2) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.position = center
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = extents
	# Elles apparaissent et disparaissent en fondu.
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.2, 0.8, 1.0])
	fade.colors = PackedColorArray([Color(1, 1, 1, 0), Color.WHITE, Color.WHITE, Color(1, 1, 1, 0)])
	p.color_ramp = fade
	p.gravity = Vector2.ZERO
	match preset:
		"dust":
			p.texture = load("res://assets/ui/particles/dust.png")
			p.amount = 30
			p.lifetime = 5.0
			p.direction = Vector2(0.3, -1)
			p.spread = 40.0
			p.initial_velocity_min = 2.0
			p.initial_velocity_max = 6.0
			p.color = Color(1.6, 1.3, 0.8)
		"stars":
			p.texture = load("res://assets/ui/particles/sparkle.png")
			p.amount = 14
			p.lifetime = 3.0
			p.initial_velocity_min = 0.0
			p.initial_velocity_max = 0.0
			p.scale_amount_min = 0.4
			p.scale_amount_max = 0.8
			p.color = Color(1.0, 1.0, 1.3)
		"embers":
			p.texture = load("res://assets/ui/particles/ember.png")
			p.amount = 14
			p.lifetime = 2.2
			p.direction = Vector2(0, -1)
			p.spread = 20.0
			p.initial_velocity_min = 10.0
			p.initial_velocity_max = 22.0
			p.color = EMBER_COLOR
		"twin_stars":
			p.texture = load("res://assets/ui/particles/sparkle.png")
			p.amount = 10
			p.lifetime = 1.6
			p.direction = Vector2(0, -1)
			p.spread = 180.0
			p.initial_velocity_min = 2.0
			p.initial_velocity_max = 6.0
			p.scale_amount_min = 0.6
			p.scale_amount_max = 1.0
			p.color = STAR_COLOR
	p.preprocess = p.lifetime
	return p
