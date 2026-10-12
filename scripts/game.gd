# Gestionnaire de cartes.
# Ce script est un "autoload" : Godot le charge au lancement du jeu et il reste actif
# tout le temps, même quand on change de carte. Partout dans le code, on l'appelle "Game"
# (voir Projet > Paramètres du projet > Globals > Autoload).
extends Node

# Nom du point d'arrivée (un Marker2D dans SpawnPoints) où placer le joueur
# dans la prochaine carte. Vide = utiliser la position de départ de la carte.
var next_spawn: String = ""


# Change de carte. Exemple : Game.change_map("res://scenes/maps/courtyard.tscn", "FromHall")
func change_map(map_path: String, spawn_name: String) -> void:
	# On retient le point d'arrivée : la nouvelle carte viendra le lire (voir map.gd).
	next_spawn = spawn_name
	# "call_deferred" attend la fin de l'image en cours avant de changer de scène.
	# Godot n'aime pas qu'on supprime une carte pendant qu'il calcule ses collisions.
	get_tree().change_scene_to_file.call_deferred(map_path)
