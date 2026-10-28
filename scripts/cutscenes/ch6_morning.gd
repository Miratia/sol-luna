# Chapitre 6 → 7 : le matin se lève sur Windleaf.
# Après la scène du soldat ivre (quête "ch6_drunk_soldier" terminée, la perle de la couronne était verte) :
# carton « The next morning » sur fond noir (dialogues/titles.json), puis le village de jour (le drapeau
# "windleaf_night" redevient faux, voir scripts/day_night.gd) ; les jumeaux sont au camp, devant le Raid.
# Ensuite : quête "ch7_sober_soldier" (reparler au soldat, dégrisé).
extends Node

const QUEST := "ch6_drunk_soldier"
const DONE_FLAG := "ch7_morning_done"
# Les jumeaux se réveillent sur la route, à hauteur du camp (comme à l'arrivée).
const PLAYER_SPOT := Vector2(384, 444)
const COMPANION_SPOT := Vector2(408, 444)


func _ready() -> void:
	# Cas habituel : la quête se termine pendant qu'on est au camp (fin du dialogue du soldat).
	Progress.quest_completed.connect(_on_quest_completed)


func _on_quest_completed(quest_id: String) -> void:
	if quest_id == QUEST and should_play():
		play.call_deferred(get_parent().get_parent())


func should_play() -> bool:
	return Progress.get_state(QUEST) == Progress.DONE and not Progress.get_flag(DONE_FLAG)


func play(map: Node2D) -> void:
	var player: Node2D = map.get_node("Player")
	var companion: Node2D = map.get_node("Companion")
	Cutscene.start()
	Progress.set_flag(DONE_FLAG)
	# Derrière le carton (noir dès son apparition) : le jour revient et les jumeaux sont au camp.
	Progress.set_flag.call_deferred("windleaf_night", false)
	_place_twins.call_deferred(player, companion)
	await Cutscene.title_card("ch7_morning")
	player.reset_trail(companion.FOLLOW_DISTANCE)
	companion.follow(player)
	Cutscene.finish()
	Progress.start_quest("ch7_sober_soldier")


func _place_twins(player: Node2D, companion: Node2D) -> void:
	companion.stop_following()
	player.position = PLAYER_SPOT
	companion.position = COMPANION_SPOT
	player.face("left")
	companion.face("left")
