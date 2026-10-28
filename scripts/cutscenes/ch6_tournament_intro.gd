# Chapitre 6, scène 1 : le tournoi de tir à l'arc (sur le terrain d'archerie de Windleaf).
# La première fois que les jumeaux arrivent sur le terrain : ils s'avancent jusqu'au villageois, qui leur
# explique le tournoi (dialogues/ch6_tournament_intro.json) ; à la fin, la quête du tournoi commence.
# Jouée une seule fois.
extends Node

# Drapeau levé au début : la scène ne se relance pas si on quitte la carte pendant qu'elle se joue.
const DONE_FLAG := "ch6_tournament_intro_done"

# Positions (en pixels) : on arrive du village par la droite ; le villageois est sur la case (33, 15),
# juste après l'entrée. Les jumeaux avancent à l'horizontale (pas de diagonale : la caméra tremblerait).
const PLAYER_PATH := [Vector2(656, 284), Vector2(536, 284)]
const COMPANION_PATH := [Vector2(680, 284), Vector2(560, 284)]


# Le tournoi ne commence que quand le forgeron de Windleaf a lancé le défi (drapeau "ch6_blacksmith_challenge").
func should_play() -> bool:
	return Progress.get_flag("ch6_blacksmith_challenge") and not Progress.get_flag(DONE_FLAG) \
		and Progress.get_state("ch6_tournament") == Progress.NOT_STARTED


func play(map: Node2D) -> void:
	var player: Node2D = map.get_node("Player")
	var companion: Node2D = map.get_node("Companion")
	var villager: Node2D = map.get_node("Windleaf_villager")
	Cutscene.start()
	Progress.set_flag(DONE_FLAG)

	companion.stop_following()
	await Cutscene.walk_together([[player, PLAYER_PATH], [companion, COMPANION_PATH]])
	player.face("up")
	companion.face("up")
	villager.face("down")
	await Cutscene.wait(0.3)

	await Cutscene.talk("ch6_tournament_intro")

	await Cutscene.walk(companion, [player.position + Vector2(20, 0)])
	player.reset_trail(companion.FOLLOW_DISTANCE)
	companion.follow(player)
	Cutscene.finish()
