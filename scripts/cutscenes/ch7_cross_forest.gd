# Chapitre 7 : la traversée de la grande forêt avec la lanterne Lumen (fin de la démo).
# Quête "ch7_cross_forest" : la forêt est noyée dans une brume épaisse (nœud "Fog" de la carte,
# scripts/forest_fog.gd). Après quelques mots (dialogues/ch7_cross_forest_start.json), le joueur doit allumer
# la lanterne lui-même : ouvrir l'inventaire et faire « Use » sur la lanterne Lumen (une graine Lumen est
# consommée). Tant qu'elle est éteinte, il ne peut pas s'avancer dans la forêt. Allumée : autour des jumeaux,
# on voit mieux la route. Des ours rôdent dans la brume : quand la lumière les atteint, ils s'enfuient. En haut du sentier, les jumeaux sortent de la forêt (ch7_cross_forest_end.json) :
# carton de fin (dialogues/titles.json, "demo_end"), puis retour à la cinématique du début.
extends Node

const GLOW := preload("res://scenes/props/light_glow.tres")

# Le centre de la lumière de la lanterne : à hauteur des mains des jumeaux.
const LIGHT_OFFSET := Vector2(0, -14)
# Les ours qui rôdent dans la brume, à côté du sentier ; ils fuient quand le joueur arrive à cette distance.
const BEAR_SPOTS := [Vector2(196, 560), Vector2(312, 400), Vector2(196, 250), Vector2(300, 120)]
const BEAR_FLEE_DISTANCE := 76.0
const BEAR_FLEE_SPEED := 70.0
# Ligne d'arrivée : le haut du sentier (la route qui quitte Windleaf).
const EXIT_Y := 44.0
const EXIT_WALK_Y := -30.0
# Tant que la lanterne est éteinte, le joueur ne peut pas monter plus haut que cette ligne (pixels).
const DARK_LIMIT_Y := 660.0
const LANTERN := "lumen_lantern"
const SEEDS := "lumen_seeds"

var map: Node2D
var player: Node2D
var companion: Node2D
var light: PointLight2D
var bears: Array[Node2D] = []
# Vrai pendant la traversée (le joueur a la main), et vrai une fois la lanterne allumée.
var crossing := false
var lantern_lit := false


func should_play() -> bool:
	return Progress.get_state("ch7_cross_forest") == Progress.ACTIVE


func play(the_map: Node2D) -> void:
	map = the_map
	player = map.get_node("Player")
	companion = map.get_node("Companion")
	Cutscene.start()

	for spot in BEAR_SPOTS:
		bears.append(Cutscene.spawn_npc(map, "bear", "", spot, "down", 40))

	await Cutscene.wait(0.6)
	await Cutscene.talk("ch7_cross_forest_start")

	# Le joueur reprend la main : à lui d'allumer la lanterne depuis l'inventaire (voir use_item plus bas).
	add_to_group("item_user")
	crossing = true
	Cutscene.finish()
	_remind_lantern()


# Rappelle au joueur comment allumer la lanterne (texte "lantern_hint" de dialogues/items.json).
func _remind_lantern() -> void:
	var text := String(Inventory.ui_texts.get("lantern_hint", ""))
	Progress.notice.emit(text.replace("{key}", Keys.letter("inventory")))


# L'inventaire demande si on peut utiliser un objet ici (groupe "item_user", voir scripts/inventory.gd) :
# la lanterne, tant qu'elle est éteinte, s'il reste une graine Lumen à mettre dedans.
func can_use_item(item_id: String) -> bool:
	return item_id == LANTERN and crossing and not lantern_lit and Inventory.has_item(SEEDS)


# « Use » sur la lanterne : une graine est consommée, la lumière grandit et la brume s'éclaircit
# autour des jumeaux.
func use_item(_item_id: String) -> void:
	lantern_lit = true
	Inventory.remove_item(SEEDS)
	map.get_node("Fog").light_lantern(1.2)
	light = PointLight2D.new()
	light.texture = GLOW
	light.color = Color(1.0, 0.86, 0.55)
	light.energy = 0.0
	light.texture_scale = 2.2
	light.position = LIGHT_OFFSET
	player.add_child(light)
	create_tween().tween_property(light, "energy", 0.6, 1.2)


func _physics_process(delta: float) -> void:
	if not crossing:
		return
	if not lantern_lit:
		# Sans lumière, impossible de s'avancer dans la brume : le joueur est retenu, avec un rappel.
		if player.position.y < DARK_LIMIT_Y:
			player.position.y = DARK_LIMIT_Y
			_remind_lantern()
		return
	_scare_bears(delta)
	if not Cutscene.is_playing and player.position.y <= EXIT_Y:
		crossing = false
		_finish()


# Les ours que la lumière atteint s'enfuient dans la brume, puis disparaissent.
func _scare_bears(delta: float) -> void:
	for bear in bears.duplicate():
		var away: Vector2 = bear.position - player.position
		if not bear.has_meta("fleeing"):
			if away.length() < BEAR_FLEE_DISTANCE:
				bear.set_meta("fleeing", 1.4)
			else:
				bear.face_toward(player.position)
			continue
		var time_left: float = bear.get_meta("fleeing") - delta
		bear.set_meta("fleeing", time_left)
		bear.walk_step(away.normalized() * BEAR_FLEE_SPEED * delta)
		bear.modulate.a = clampf(time_left / 0.6, 0.0, 1.0)
		if time_left <= 0.0:
			bears.erase(bear)
			bear.queue_free()


# En haut du sentier : les jumeaux quittent la forêt, carton de fin, puis retour au début du jeu.
func _finish() -> void:
	Cutscene.start()
	companion.stop_following()
	# La musique de fin (voir scripts/music.gd).
	Music.play("the_end")
	await Cutscene.talk("ch7_cross_forest_end")
	await Cutscene.walk_together([
		[player, [Vector2(player.position.x, EXIT_WALK_Y)]],
		[companion, [Vector2(player.position.x, EXIT_WALK_Y + 20)]],
	])
	# Le carton est noir dès son apparition ; l'écran passe au noir juste avant que le carton ne s'efface.
	_fade_before_card_ends()
	await Cutscene.title_card("demo_end")
	Progress.reset()
	Cutscene.finish()
	get_tree().change_scene_to_file("res://scenes/ui/intro_cinematic.tscn")


func _fade_before_card_ends() -> void:
	await get_tree().create_timer(2.8).timeout
	Game.fade_to(1.0)
