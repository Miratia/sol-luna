# Chapitre 6 : la nuit tombe sur Windleaf.
# Quand les jumeaux ont interrogé tous les villageois sur le cyrthantus (quête "ch6_ask_cyrthantus"), ils
# reviennent au village (quête "ch6_back_to_village") : en y arrivant, carton « Night falls » sur fond noir
# (dialogues/titles.json), puis l'écran s'ouvre sur le village de nuit (drapeau "windleaf_night", voir
# scripts/day_night.gd) : les villageois sont rentrés chez eux, il faut rejoindre le Raid au camp.
# Si le dernier villageois interrogé est déjà dans le village, la scène se joue aussitôt.
extends Node

const QUEST := "ch6_back_to_village"


func _ready() -> void:
	# Cas du dernier villageois interrogé dans le village même : la quête commence pendant qu'on y est.
	Progress.quest_started.connect(_on_quest_started)


func _on_quest_started(quest_id: String) -> void:
	if quest_id == QUEST and should_play():
		play.call_deferred(get_parent().get_parent())


func should_play() -> bool:
	return Progress.get_state(QUEST) == Progress.ACTIVE


func play(_map: Node2D) -> void:
	Cutscene.start()
	# La nuit tombe derrière le carton, qui est noir dès son apparition (call_deferred : à la fin de cette
	# image, une fois le carton posé).
	Progress.set_flag.call_deferred("windleaf_night")
	await Cutscene.title_card("ch6_nightfall")
	Progress.complete_quest(QUEST)
	Cutscene.finish()
