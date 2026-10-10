# Script du joueur.
# Il est attaché au nœud "Player" (un CharacterBody2D, c'est-à-dire un corps
# que l'on déplace soi-même et qui s'arrête contre les obstacles).
extends CharacterBody2D

# Vitesse de marche, en pixels par seconde.
# 80 pixels = 5 tuiles de 16 pixels par seconde.
# "@export" rend la valeur modifiable dans l'Inspecteur de Godot, sans toucher au code.
@export var speed: float = 80.0


# Godot appelle cette fonction automatiquement 60 fois par seconde.
# C'est ici que l'on gère tout ce qui bouge et qui peut se cogner.
func _physics_process(_delta: float) -> void:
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
