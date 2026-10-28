extends CPUParticles2D
# Particules d'ambiance sur les cartes : étincelles, gouttelettes, feuilles, poussière, scintillement, brume.
# Le réglage "preset" choisit l'effet.
# Pour un effet sur toute une carte (feuilles, poussière), "area_size" donne la taille
# de la zone couverte, en pixels (le nœud est placé au centre de la zone).
# Ces nœuds sont créés par tools/make_props.py (fontaine, fourneau)
# et par tools/build_map.py (ligne ;particles= dans un plan).

@export_enum("sparks", "splash", "leaves", "motes", "sparkle", "mist") var preset: String = "sparks"
@export var area_size := Vector2.ZERO


func _ready() -> void:
	# Chaque particule apparaît et disparaît en fondu (opacité 0 -> 1 -> 0).
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.15, 0.8, 1.0])
	fade.colors = PackedColorArray([Color(1, 1, 1, 0), Color.WHITE, Color.WHITE, Color(1, 1, 1, 0)])
	color_ramp = fade
	emission_shape = EMISSION_SHAPE_RECTANGLE
	# Surface de la zone, pour adapter le nombre de particules à la taille de la carte.
	var area := area_size.x * area_size.y
	match preset:
		"sparks":   # étincelles de la forge : jaillissent, montent puis retombent
			texture = load("res://assets/ui/particles/ember.png")
			amount = 8
			lifetime = 1.2
			emission_rect_extents = Vector2(3, 1)
			direction = Vector2(0, -1)
			spread = 30.0
			initial_velocity_min = 20.0
			initial_velocity_max = 35.0
			gravity = Vector2(0, 25)
			scale_amount_min = 0.5
			scale_amount_max = 1.0
			# Couleur "plus blanche que blanc" : les étincelles brillent (voir glow_environment.tres).
			modulate = Color(2.4, 1.5, 0.9)
		"splash":   # gouttelettes de la fontaine : sautent et retombent dans le bassin
			texture = load("res://assets/ui/particles/droplet.png")
			amount = 14
			lifetime = 0.7
			emission_rect_extents = Vector2(2, 1)
			direction = Vector2(0, -1)
			spread = 70.0
			initial_velocity_min = 18.0
			initial_velocity_max = 30.0
			gravity = Vector2(0, 90)
		"leaves":   # feuilles qui tombent doucement en tournoyant, poussées par le vent
			texture = load("res://assets/ui/particles/leaf.png")
			amount = maxi(4, int(area / 12000.0))
			lifetime = 8.0
			direction = Vector2(1, 0.5)
			spread = 20.0
			initial_velocity_min = 4.0
			initial_velocity_max = 10.0
			gravity = Vector2(2, 6)
			angle_min = 0.0
			angle_max = 360.0
			angular_velocity_min = -60.0
			angular_velocity_max = 60.0
		"motes":    # poussière qui flotte lentement dans l'air (intérieurs)
			texture = load("res://assets/ui/particles/dust.png")
			amount = maxi(4, int(area / 6000.0))
			lifetime = 7.0
			direction = Vector2(1, 0)
			spread = 180.0
			initial_velocity_min = 1.0
			initial_velocity_max = 4.0
			gravity = Vector2.ZERO
			modulate = Color(1.6, 1.4, 1.0)  # légère brillance
		"sparkle":  # scintillement doré : "il y a quelque chose ici" (endroits à fouiller)
			texture = load("res://assets/ui/particles/dust.png")
			amount = 5
			lifetime = 1.2
			emission_rect_extents = Vector2(7, 5)
			direction = Vector2(0, -1)
			spread = 30.0
			initial_velocity_min = 3.0
			initial_velocity_max = 8.0
			gravity = Vector2.ZERO
			z_index = 5
			modulate = Color(2.6, 2.2, 1.3)  # brille (comme la poussière dorée de la cinématique)
		"mist":     # brume : de grandes nappes pâles qui dérivent lentement (forêt sombre)
			texture = load("res://assets/placeholders/mist.png")
			amount = maxi(6, int(area / 9000.0))
			lifetime = 16.0
			direction = Vector2(1, 0.1)
			spread = 15.0
			initial_velocity_min = 2.0
			initial_velocity_max = 5.0
			gravity = Vector2.ZERO
			scale_amount_min = 1.0
			scale_amount_max = 2.8
			modulate = Color(1.0, 1.05, 1.1, 0.95)
		_:
			push_warning("Particules d'ambiance inconnues : " + preset)
	if area_size != Vector2.ZERO:
		emission_rect_extents = area_size / 2.0
		# Effet de carte : dessiné au-dessus des objets (arbres, maisons...).
		z_index = 10
	# L'effet est déjà en route quand la carte apparaît.
	preprocess = lifetime
	emitting = true
