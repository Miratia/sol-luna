# Le jour et la nuit d'une carte (ex. le village de Windleaf, chapitre 6).
# Attaché au nœud "Ambient" (CanvasModulate) par tools/build_map.py (ligne ;night= d'un plan de carte).
# Quand le drapeau "night_flag" est vrai, toute la carte prend la couleur "night_color" : plus elle est
# sombre, plus les lumières (lampadaires, feu de camp) ressortent. Sinon, on garde la couleur de jour.
# Le changement est immédiat : la scène qui fait tomber la nuit le cache derrière un écran noir
# (voir scripts/cutscenes/ch6_nightfall.gd).
extends CanvasModulate

@export var night_flag: String = ""
@export var night_color := Color(0.235, 0.275, 0.44)

# Couleur de jour : celle de la carte (ligne ;ambient=).
var day_color := Color.WHITE


func _ready() -> void:
	day_color = color
	_update()
	Progress.flag_changed.connect(_on_flag_changed)


func _on_flag_changed(flag_name: String) -> void:
	if flag_name == night_flag:
		_update()


func _update() -> void:
	color = night_color if Progress.get_flag(night_flag) else day_color
