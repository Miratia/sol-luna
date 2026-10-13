# Script du joueur.
# Il est attaché au nœud "Player" (un CharacterBody2D, c'est-à-dire un corps
# que l'on déplace soi-même et qui s'arrête contre les obstacles).
extends CharacterBody2D

# Vitesse de marche, en pixels par seconde.
# 80 pixels = 5 tuiles de 16 pixels par seconde.
# "@export" rend la valeur modifiable dans l'Inspecteur de Godot, sans toucher au code.
@export var speed: float = 80.0

# Trace du joueur : ses dernières positions, de la plus ancienne à la plus récente.
# Le jumeau compagnon marche sur cette trace (voir companion.gd).
var trail: Array[Vector2] = []
# Nombre maximum de points gardés dans la trace (assez pour bien plus que 20 pixels).
const TRAIL_MAX_POINTS := 120

# Dernière direction regardée : "left", "right", "up" ou "down".
# On s'en sert pour que le personnage reste tourné du bon côté quand il s'arrête.
var facing: String = "down"

# Raccourci vers le nœud qui affiche l'image animée.
# "@onready" veut dire : aller chercher ce nœud quand la scène est prête.
# "$AnimatedSprite2D" désigne l'enfant de Player qui porte ce nom.
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

# Les animations de chaque jumeau (fichiers .tres dans scenes/characters/),
# choisies dans l'Inspecteur du nœud Player.
@export var sol_frames: SpriteFrames
@export var luna_frames: SpriteFrames


# Godot appelle _ready() quand le joueur est prêt, au chargement de chaque carte.
func _ready() -> void:
	# On "habille" le joueur avec les animations du jumeau choisi au début du jeu
	# (voir twin_choice.gd). Les deux jumeaux ont les mêmes noms d'animations.
	if Game.chosen_twin == "luna":
		sprite.sprite_frames = luna_frames
	else:
		sprite.sprite_frames = sol_frames
	sprite.play("idle_" + facing)


# Godot appelle cette fonction automatiquement 60 fois par seconde.
# C'est ici que l'on gère tout ce qui bouge et qui peut se cogner.
func _physics_process(_delta: float) -> void:
	# Pendant une scène scriptée, c'est la scène qui déplace le joueur (voir cutscene.gd).
	if Cutscene.is_playing:
		return
	# Pendant une conversation, le joueur reste immobile (voir dialogue_manager.gd).
	if Dialogue.is_active:
		velocity = Vector2.ZERO
		update_animation(Vector2.ZERO)
		return

	# 1. Lire le clavier.
	# get_vector() regarde les 4 touches de déplacement (définies dans
	# Projet > Paramètres du projet > Contrôles) et renvoie une direction :
	# par exemple (1, 0) pour la droite, (0, -1) pour le haut, (0, 0) si rien n'est appuyé.
	# En diagonale, la direction est raccourcie pour ne pas aller plus vite.
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")

	# 2. Calculer la vitesse : la direction multipliée par la vitesse de marche.
	# "velocity" est une variable fournie par CharacterBody2D.
	velocity = direction * speed

	# 3. Déplacer le personnage. move_and_slide() utilise "velocity",
	# arrête le joueur contre les obstacles et le fait glisser le long des murs.
	move_and_slide()

	# 4. Ajouter la position à la trace (le compagnon marche dessus).
	record_trail()

	# 5. Choisir l'animation qui correspond au mouvement.
	update_animation(direction)


# Ajoute la position à la trace, si le joueur a bougé d'au moins 1 pixel.
func record_trail() -> void:
	if trail.is_empty() or position.distance_to(trail[-1]) >= 1.0:
		trail.append(position)
		if trail.size() > TRAIL_MAX_POINTS:
			trail.pop_front()


# Marche scriptée (voir cutscene.gd) : un petit pas, avec l'animation et la trace.
func walk_step(motion: Vector2) -> void:
	position += motion
	update_animation(motion)
	record_trail()


func stop_walking() -> void:
	update_animation(Vector2.ZERO)


# Recommence la trace, comme si le joueur venait d'avancer de "length" pixels dans sa direction.
# Utilisé à l'arrivée sur une carte : le compagnon apparaît alors juste derrière lui.
func reset_trail(length: float) -> void:
	var forward: Vector2 = {"left": Vector2.LEFT, "right": Vector2.RIGHT, "up": Vector2.UP, "down": Vector2.DOWN}[facing]
	trail = [position - forward * length, position]


# Tourne le joueur vers une direction ("left", "right", "up" ou "down") sans le déplacer.
# Utilisé par exemple en arrivant sur une nouvelle carte (voir map.gd).
func face(direction_name: String) -> void:
	facing = direction_name
	sprite.play("idle_" + facing)


# Choisit et lance la bonne animation selon la direction du mouvement.
# Les animations s'appellent "walk_" ou "idle_" suivi de la direction,
# par exemple "walk_left" ou "idle_down" (voir le nœud AnimatedSprite2D).
func update_animation(direction: Vector2) -> void:
	if direction == Vector2.ZERO:
		# Aucune touche appuyée : animation d'attente, tournée vers la dernière direction.
		sprite.play("idle_" + facing)
		return

	# Le joueur bouge : on cherche si le mouvement est plutôt horizontal ou vertical.
	# abs() enlève le signe : abs(-1) = 1. En diagonale exacte, l'horizontal gagne.
	if abs(direction.x) >= abs(direction.y):
		# Horizontal : x négatif = gauche, x positif = droite.
		facing = "left" if direction.x < 0 else "right"
	else:
		# Vertical : dans Godot, y négatif = haut, y positif = bas.
		facing = "up" if direction.y < 0 else "down"

	# play() ne redémarre pas l'animation si c'est déjà celle qui tourne,
	# donc on peut l'appeler à chaque image sans problème.
	sprite.play("walk_" + facing)
