extends PointLight2D
# Fait vaciller doucement une lumière, comme une flamme.
# À mettre sur un nœud PointLight2D (lampadaire, torche...).

@export var amount := 0.06  # variation maximale de l'intensité (energy)
@export var speed := 5.0    # vitesse du vacillement

var base_energy := 1.0
var time := 0.0


func _ready() -> void:
	base_energy = energy
	# Chaque flamme part d'un moment différent, pour qu'elles ne vacillent pas toutes ensemble.
	time = randf() * 100.0


func _process(delta: float) -> void:
	time += delta * speed
	# Deux ondes de vitesses différentes : le mouvement paraît moins régulier.
	energy = base_energy + (sin(time) * 0.6 + sin(time * 2.3) * 0.4) * amount
