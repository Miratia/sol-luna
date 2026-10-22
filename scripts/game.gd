# Gestionnaire de cartes.
# Ce script est un "autoload" : Godot le charge au lancement du jeu et il reste actif
# tout le temps, même quand on change de carte. Partout dans le code, on l'appelle "Game"
# (voir Projet > Paramètres du projet > Globals > Autoload).
extends Node

# Durée du fondu au noir, en secondes (dans chaque sens).
const FADE_DURATION := 0.5

# Nom du point d'arrivée (un Marker2D dans SpawnPoints) où placer le joueur
# dans la prochaine carte. Vide = utiliser la position de départ de la carte.
var next_spawn: String = ""

# Jumeau choisi par le joueur après la cinématique : "sol" ou "luna" (voir twin_choice.gd).
var chosen_twin: String = "sol"

# Vrai pendant un changement de carte : on ignore alors les autres demandes
# (par exemple si le joueur touche encore la porte pendant le fondu).
var is_changing_map: bool = false

# Rectangle noir qui couvre tout l'écran pendant le fondu.
var fade_rect: ColorRect

# Vignette : bords de l'écran légèrement assombris, seulement sur les cartes.
var vignette: TextureRect


# Godot appelle _ready() une seule fois, au lancement du jeu.
func _ready() -> void:
	# Un CanvasLayer est un "calque" dessiné par-dessus le jeu, qui ne bouge pas avec la caméra.
	# layer = 100 : il passe au-dessus de tout le reste.
	var layer := CanvasLayer.new()
	layer.layer = 100
	add_child(layer)

	# Le rectangle noir, transparent au départ (alpha = 0).
	fade_rect = ColorRect.new()
	fade_rect.color = Color(0, 0, 0, 0)
	# Il couvre tout l'écran, quelle que soit la taille de la fenêtre.
	fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	# Il ne doit pas bloquer les clics de souris.
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(fade_rect)

	# Brillance (glow) : les pixels "plus blancs que blanc" débordent en halo lumineux.
	# La recette (seuil, intensité, taille du halo) est dans scenes/glow_environment.tres.
	# Le WorldEnvironment reste ici, dans Game, donc il s'applique à toutes les cartes.
	var world_environment := WorldEnvironment.new()
	world_environment.environment = preload("res://scenes/glow_environment.tres")
	add_child(world_environment)

	# Vignette : un dégradé circulaire, transparent au centre et sombre sur les bords.
	# Son calque (10) passe au-dessus de la carte, mais sous les objectifs (40) et les dialogues (50).
	var vignette_layer := CanvasLayer.new()
	vignette_layer.layer = 10
	add_child(vignette_layer)
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	gradient.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0), Color(0, 0, 0, 0.6)])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)  # centre de l'écran
	texture.fill_to = Vector2(1.0, 0.5)    # bord droit : le dégradé est fini là
	vignette = TextureRect.new()
	vignette.texture = texture
	vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vignette_layer.add_child(vignette)
	# À chaque changement de scène, on montre la vignette sur les cartes seulement
	# (pas sur la cinématique ni sur le choix du jumeau).
	get_tree().scene_changed.connect(_update_vignette)
	_update_vignette.call_deferred()


# Une carte se reconnaît à son nœud SpawnPoints (voir tools/build_map.py).
func _update_vignette() -> void:
	var scene := get_tree().current_scene
	vignette.visible = scene != null and scene.has_node("SpawnPoints")


# Change de carte avec un fondu au noir.
# Exemple : Game.change_map("res://scenes/maps/courtyard.tscn", "FromHall")
func change_map(map_path: String, spawn_name: String) -> void:
	if is_changing_map:
		return
	is_changing_map = true

	# On retient le point d'arrivée : la nouvelle carte viendra le lire (voir map.gd).
	next_spawn = spawn_name

	# 1. L'écran devient noir. Un "tween" fait varier une valeur petit à petit :
	#    ici, l'opacité (alpha) du rectangle passe de 0 à 1 en FADE_DURATION secondes.
	#    "await" attend que ce soit fini avant de passer à la suite.
	await fade_to(1.0)

	# 2. On change de carte pendant que l'écran est noir, puis on attend
	#    que la nouvelle carte soit en place (signal "scene_changed").
	get_tree().change_scene_to_file(map_path)
	await get_tree().scene_changed

	# 3. L'écran redevient visible.
	await fade_to(0.0)
	is_changing_map = false


# Fait passer l'opacité du rectangle noir à la valeur demandée (0 = transparent, 1 = noir).
# Utilisable ailleurs, par exemple dans la cinématique : await Game.fade_to(1.0)
func fade_to(alpha: float) -> void:
	# Toujours en noir : la cinématique commence par un fondu blanc, et si on la passe (Échap)
	# avant la fin de ce fondu, le rectangle serait resté blanc pour tous les changements de carte.
	fade_rect.color = Color(0, 0, 0, fade_rect.color.a)
	var tween := create_tween()
	tween.tween_property(fade_rect, "color:a", alpha, FADE_DURATION)
	await tween.finished
