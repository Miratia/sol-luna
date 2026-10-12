# Script commun à toutes les cartes (attaché au nœud racine de chaque carte).
# À l'arrivée sur la carte, il place le joueur sur le bon point d'arrivée.
extends Node2D


# Godot appelle _ready() quand la carte et tous ses enfants sont prêts.
func _ready() -> void:
	# Pas de point d'arrivée demandé (par exemple au lancement du jeu) :
	# le joueur reste à la position prévue dans la carte.
	if Game.next_spawn == "":
		return

	# On cherche le repère qui porte ce nom dans le dossier SpawnPoints de la carte.
	var spawn := get_node_or_null("SpawnPoints/" + Game.next_spawn) as Marker2D
	if spawn == null:
		push_warning("Point d'arrivée introuvable : " + Game.next_spawn)
		return

	# On déplace le joueur sur le repère et on le tourne dans la bonne direction.
	# La direction est rangée dans les métadonnées du repère ("facing").
	var player := $Player
	player.position = spawn.position
	player.face(spawn.get_meta("facing", "down"))

	# Le point d'arrivée a servi : on l'efface.
	Game.next_spawn = ""
