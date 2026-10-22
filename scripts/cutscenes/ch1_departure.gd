# Chapitre 5, scène 3 : le départ (dans le hall de la fresque).
# Après la cuisinière (quête "ch1_departure"), quand les jumeaux entrent dans le hall : le roi Auberon,
# le chef du Raid et trois soldats les attendent devant la fresque. Les jumeaux s'avancent, le dialogue se
# joue (dialogues/ch1_departure.json), le tutoriel du Royal Leap s'affiche, puis le Raid les guide vers la
# sortie : deux hommes devant, deux derrière, les jumeaux au milieu ; ils descendent le tapis ensemble
# et l'écran passe au noir.
# Puis le voyage vers Windleaf (scenes/maps/windleaf_village.tscn).
# Jouée une seule fois.
extends Node

# Drapeau levé à la fin : la scène ne se rejoue plus.
const DONE_FLAG := "ch1_departure_scene_done"
const QUEST_ID := "ch1_departure"

# Positions dans le hall (en pixels). Le tapis central est entre x = 288 et x = 352 (milieu : 320).
const KING_POSITION := Vector2(320, 246)        # devant la fresque, au bout du tapis
const CAPTAIN_POSITION := Vector2(360, 252)     # à droite du roi
const SOLDIER_1_POSITION := Vector2(276, 268)   # de part et d'autre du tapis
const SOLDIER_2_POSITION := Vector2(364, 276)
const SOLDIER_3_POSITION := Vector2(272, 246)
const PLAYER_SPOT := Vector2(308, 310)          # les jumeaux, face au roi
const COMPANION_SPOT := Vector2(332, 310)
# Formation du départ : deux hommes devant les jumeaux, deux derrière (sur le tapis).
const FRONT_LEFT := Vector2(308, 340)
const FRONT_RIGHT := Vector2(332, 340)
const BACK_LEFT := Vector2(308, 284)
const BACK_RIGHT := Vector2(332, 284)
# Distance parcourue ensemble vers la porte du bas (on s'arrête avant : elle changerait de carte).
const MARCH := Vector2(0, 118)
# Carte où l'on arrive après le départ.
const WINDLEAF := "res://scenes/maps/windleaf_village.tscn"


# La carte demande si la scène doit être jouée (voir map.gd).
func should_play() -> bool:
	return Progress.get_state(QUEST_ID) == Progress.ACTIVE and not Progress.get_flag(DONE_FLAG)


func play(map: Node2D) -> void:
	var player: Node2D = map.get_node("Player")
	var companion: Node2D = map.get_node("Companion")
	Cutscene.start()
	Progress.set_flag(DONE_FLAG)

	# Le roi et le Raid attendent devant la fresque.
	var king := Cutscene.spawn_npc(map, "auberon", "auberon", KING_POSITION, "down")
	var captain := Cutscene.spawn_npc(map, "soldier", "raid_captain", CAPTAIN_POSITION, "down")
	var soldier_1 := Cutscene.spawn_npc(map, "soldier", "", SOLDIER_1_POSITION, "right")
	var soldier_2 := Cutscene.spawn_npc(map, "soldier", "", SOLDIER_2_POSITION, "left")
	var soldier_3 := Cutscene.spawn_npc(map, "soldier", "", SOLDIER_3_POSITION, "right")

	# Les jumeaux s'avancent jusqu'à eux.
	companion.stop_following()
	await Cutscene.walk_together([[player, [PLAYER_SPOT]], [companion, [COMPANION_SPOT]]])
	player.face("up")
	companion.face("up")
	await Cutscene.wait(0.3)

	await Cutscene.talk("ch1_departure")

	# Tutoriel du Royal Leap (le voyage rapide) : il le débloque (voir scripts/royal_leap.gd).
	var royal_leap := get_tree().get_first_node_in_group("royal_leap")
	if royal_leap != null:
		await royal_leap.run_tutorial()

	# Le Raid se met en formation : le chef et un soldat passent devant les jumeaux (par les côtés du
	# tapis), les deux autres soldats se placent derrière eux.
	await Cutscene.wait(0.3)
	await Cutscene.walk_together([
		[captain, [Vector2(356, 324), FRONT_RIGHT]],
		[soldier_1, [Vector2(284, 324), FRONT_LEFT]],
		[soldier_2, [BACK_RIGHT]],
		[soldier_3, [BACK_LEFT]],
	])
	for npc in [captain, soldier_1, soldier_2, soldier_3]:
		npc.face("down")
	player.face("down")
	companion.face("down")
	await Cutscene.wait(0.4)

	# Tous descendent le tapis ensemble, les jumeaux au milieu ; l'écran passe au noir.
	# (Le nom du chef, au-dessus de sa tête, passerait sur les jumeaux : on le cache pendant la marche.)
	captain.name_label.visible = false
	await Cutscene.walk_together([
		[captain, [FRONT_RIGHT + MARCH]],
		[soldier_1, [FRONT_LEFT + MARCH]],
		[player, [PLAYER_SPOT + MARCH]],
		[companion, [COMPANION_SPOT + MARCH]],
		[soldier_2, [BACK_RIGHT + MARCH]],
		[soldier_3, [BACK_LEFT + MARCH]],
	])
	await Game.fade_to(1.0)

	# Le voyage : la quête est terminée et l'on arrive au portail de Windleaf (l'arrivée s'y joue,
	# voir scripts/cutscenes/ch6_arrival.gd). L'écran est déjà noir.
	Progress.complete_quest(QUEST_ID)
	Cutscene.finish()
	Game.change_map(WINDLEAF, "FromDeervalor")
