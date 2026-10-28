# Chapitre 7 : l'attaque des ours, dans la grande forêt (chemin des bois des ours).
# Les jumeaux suivent le Raid (quête "ch7_follow_raid") : ils le rattrapent dans la brume, les ours sortent
# du côté de la grotte (dialogues/ch7_bears_appear.json) et attaquent le Raid (ch7_bears_raid.json).
# Puis la fuite : le joueur reprend la main et doit redescendre le sentier jusqu'au portail (quête "ch7_escape").
# Les ours suivent exactement le chemin pris par le joueur, un peu moins vite que lui : s'ils le rattrapent,
# l'écran passe au noir et la fuite recommence. Les ours sont des images provisoires
# (tools/make_bear_placeholder.py).
extends Node

# Le sentier serpente, mais une ligne verticale à x = 250 reste dessus du portail jusqu'à la rangée 16.
const PATH_X := 250.0
const PLAYER_STOP := Vector2(PATH_X, 456)
const COMPANION_STOP := Vector2(PATH_X, 478)
# Le Raid, un peu plus haut sur le sentier ; les ours surgissent de la forêt, des deux côtés du sentier et
# d'en haut, et s'arrêtent tout près du Raid, puis l'attaquent.
const RAID_SPOTS := [Vector2(240, 350), Vector2(262, 356), Vector2(248, 374), Vector2(266, 380)]
const BEAR_STARTS := [Vector2(120, 362), Vector2(390, 372), Vector2(252, 250)]
const BEAR_STOPS := [Vector2(206, 362), Vector2(304, 372), Vector2(252, 318)]
const BEAR_ATTACKS := [Vector2(230, 360), Vector2(276, 374), Vector2(252, 342)]
# Vitesses (pixels par seconde). Le joueur court à 80 : les ours vont un peu moins vite.
const BEAR_WALK_SPEED := 70.0
const BEAR_CHASE_SPEED := 70.0
# Distance à laquelle un ours rattrape le joueur, et ligne à passer pour être sauvé (juste avant le portail).
const CATCH_DISTANCE := 16.0
const SAFE_Y := 636.0
# Pendant l'attaque, la caméra monte un peu pour qu'on voie les ours et le Raid au-dessus des jumeaux.
const CAMERA_LOOK_UP := Vector2(0, -50)

var map: Node2D
var player: Node2D
var companion: Node2D
var bears: Array[Node2D] = []
# Vrai pendant la fuite (le joueur a la main).
var chasing := false
# Le chemin suivi par le joueur depuis le début de la fuite : les ours le suivent point par point.
var trail: Array[Vector2] = []
# Pour chaque ours : le prochain point du chemin à atteindre.
var bear_targets: Array[int] = []
# Positions des ours au début de la fuite (pour recommencer s'ils rattrapent le joueur).
var bear_chase_starts: Array[Vector2] = []


func should_play() -> bool:
	return Progress.get_state("ch7_follow_raid") == Progress.ACTIVE \
		or Progress.get_state("ch7_escape") == Progress.ACTIVE


func play(the_map: Node2D) -> void:
	map = the_map
	player = map.get_node("Player")
	companion = map.get_node("Companion")
	# On revient dans la forêt pendant la fuite (par exemple avec le menu F9) : on est déjà au portail.
	if Progress.get_state("ch7_escape") == Progress.ACTIVE:
		Progress.complete_quest("ch7_escape")
		return
	Cutscene.start()

	# Le Raid est un peu plus haut sur le sentier ; les jumeaux le rattrapent.
	var raid: Array[Node2D] = []
	for spot in RAID_SPOTS:
		raid.append(Cutscene.spawn_npc(map, "soldier", "", spot, "up"))
	companion.stop_following()
	await Cutscene.walk_together([
		[player, [Vector2(PATH_X, player.position.y), PLAYER_STOP]],
		[companion, [Vector2(PATH_X, companion.position.y), COMPANION_STOP]],
	])
	player.face("up")
	companion.face("up")

	# La caméra monte vers le Raid ; les ours sortent de la clairière de la grotte et descendent vers lui.
	var camera: Camera2D = player.get_node("Camera2D")
	camera.create_tween().tween_property(camera, "offset", CAMERA_LOOK_UP, 1.0)
	for i in BEAR_STARTS.size():
		bears.append(Cutscene.spawn_npc(map, "bear", "", BEAR_STARTS[i], "down", 40))
	var walks := []
	for i in bears.size():
		walks.append([bears[i], [BEAR_STOPS[i]]])
	await Cutscene.walk_together(walks, BEAR_WALK_SPEED)
	bears[0].face("right")
	bears[1].face("left")
	for soldier in raid:
		soldier.face("up")
	await Cutscene.talk("ch7_bears_appear")

	# Les ours attaquent le Raid : les soldats disparaissent.
	await Cutscene.wait(1.2)
	for i in bears.size():
		Cutscene.walk(bears[i], [BEAR_ATTACKS[i]], BEAR_WALK_SPEED)
	await Cutscene.wait(0.6)
	for soldier in raid:
		var tween := soldier.create_tween()
		tween.tween_property(soldier, "modulate", Color(1, 0.3, 0.3, 0), 0.7)
		tween.tween_callback(soldier.queue_free)
	await Cutscene.wait(1.0)
	await Cutscene.talk("ch7_bears_raid")
	Progress.complete_quest("ch7_follow_raid")

	# La fuite : la caméra revient sur les jumeaux, le joueur reprend la main.
	await camera.create_tween().tween_property(camera, "offset", Vector2.ZERO, 0.5).finished
	player.face("down")
	player.reset_trail(companion.FOLLOW_DISTANCE)
	companion.follow(player)
	for bear in bears:
		bear.face("down")
		bear_chase_starts.append(bear.position)
	_start_chase()
	Cutscene.finish()


func _start_chase() -> void:
	# Le chemin commence à chaque ours et rejoint le joueur ; ensuite on y ajoute ses pas.
	trail = [player.position]
	bear_targets.clear()
	for bear in bears:
		bear_targets.append(0)
	chasing = true


func _physics_process(delta: float) -> void:
	if not chasing or Cutscene.is_playing:
		return
	# Le joueur est passé le portail : il est sauvé, les ours s'arrêtent.
	if player.position.y >= SAFE_Y:
		chasing = false
		for bear in bears:
			bear.stop_walking()
		Progress.complete_quest("ch7_escape")
		return
	if player.position.distance_to(trail.back()) > 2.0:
		trail.append(player.position)
	for i in bears.size():
		var bear := bears[i]
		var step := BEAR_CHASE_SPEED * delta
		var motion := Vector2.ZERO
		# L'ours avance le long du chemin du joueur, point après point.
		while step > 0.0 and bear_targets[i] < trail.size():
			var target: Vector2 = trail[bear_targets[i]]
			var to_target := target - (bear.position + motion)
			if to_target.length() <= step:
				motion += to_target
				step -= to_target.length()
				bear_targets[i] += 1
			else:
				motion += to_target.normalized() * step
				step = 0.0
		if motion.length() > 0.01:
			bear.walk_step(motion)
		else:
			bear.stop_walking()
		if bear.position.distance_to(player.position) < CATCH_DISTANCE:
			_caught()
			return


# Un ours a rattrapé le joueur : écran noir, puis on recommence la fuite au même endroit.
func _caught() -> void:
	chasing = false
	Cutscene.start()
	Progress.notice.emit(String(Progress.ui_texts.get("bear_caught", "")))
	await Game.fade_to(1.0)
	companion.stop_following()
	player.position = PLAYER_STOP
	companion.position = COMPANION_STOP
	player.face("down")
	player.reset_trail(companion.FOLLOW_DISTANCE)
	companion.follow(player)
	for i in bears.size():
		bears[i].position = bear_chase_starts[i]
		bears[i].face("down")
	await Cutscene.wait(0.5)
	await Game.fade_to(0.0)
	_start_chase()
	Cutscene.finish()
