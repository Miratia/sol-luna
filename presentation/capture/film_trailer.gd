# Tournage des plans du motion design de la présentation (slide 2).
# Lance le jeu, met la partie dans l'état d'un point de départ de debug/checkpoints.json (comme le menu F9),
# puis joue un « plan » : attendre, marcher, parler, présenter la couronne… Godot enregistre la vidéo.
#
# Usage (depuis la racine du projet ; voir presentation/capture/filmer.py qui enchaîne tous les plans) :
#   godot --path . --resolution 1920x1080 --fixed-fps 30 --write-movie sortie.avi \
#         --script presentation/capture/film_trailer.gd -- plan=<nom>
#   godot --path . --resolution 1920x1080 --script presentation/capture/film_trailer.gd -- photos=<dossier>
#       (une capture par point de départ, pour choisir les plans)
# Outil de l'équipe pour la présentation : textes en français, rien n'est visible dans le jeu.
extends SceneTree

const CHECKPOINTS := "res://debug/checkpoints.json"

# Chaque plan : le point de départ (début de son nom dans checkpoints.json) et une liste d'étapes.
#   ["attendre", secondes]      ["marcher", "left|right|up|down|up_left…", secondes]
#   ["parler"]                  (touche d'action : avance le dialogue)
#   ["jusqu_a", "texte"]        (avance le dialogue jusqu'à la réplique qui contient ce texte, 40 appuis au plus)
#   ["dialogue", "id"]          (ouvre directement une conversation de dialogues/)
#   ["couronne"]                (touche C : présente la couronne)
#   ["jumeau", "sol"|"luna"]    (avant le départ)
#   ["touche", "action"]        (appuie une fois sur une action, ex. move_right)
# "cinematique": true = la scène d'ouverture du jeu ; "scene": "res://…" = une scène précise
# (à la place d'un point de départ).
var PLANS := {
	"intro": {"cinematique": true, "etapes": [["attendre", 16.0]]},
	"choix": {"scene": "res://scenes/ui/twin_choice.tscn", "etapes": [["attendre", 1.6], ["touche", "move_right"], ["attendre", 1.3], ["touche", "move_left"], ["attendre", 1.3]]},
	"cour": {"depart": "1b.", "etapes": [["attendre", 1.2], ["marcher", "down", 1.4], ["marcher", "right", 1.6], ["attendre", 0.6]]},
	"hall": {"depart": "6.", "etapes": [["attendre", 1.2], ["marcher", "down", 2.0], ["attendre", 0.6]]},
	"archives": {"depart": "2.", "etapes": [["attendre", 1.2], ["marcher", "up", 1.6], ["marcher", "left", 1.2], ["attendre", 0.5]]},
	"couronne_violette": {"depart": "3.", "etapes": [["jusqu_a", "I didn't take anything"], ["attendre", 0.8], ["couronne"], ["attendre", 2.6]]},
	"couronne_verte": {"depart": "10.", "etapes": [["attendre", 1.5], ["dialogue", "ch7_elder"], ["jusqu_a", "brought trouble"], ["attendre", 0.8], ["couronne"], ["attendre", 2.6]]},
	"trone": {"depart": "4.", "etapes": [["attendre", 4.0]]},
	"windleaf": {"depart": "7.", "etapes": [["attendre", 4.5], ["marcher", "right", 2.0], ["marcher", "up", 1.0], ["attendre", 0.5]]},
	"hameau": {"depart": "7b2.", "etapes": [["attendre", 1.2], ["marcher", "left", 2.0], ["attendre", 0.5]]},
	"camp_nuit": {"depart": "7c.", "etapes": [["attendre", 1.2], ["marcher", "left", 2.0], ["attendre", 0.6]]},
	"foret": {"depart": "7f.", "etapes": [["attendre", 1.2], ["marcher", "up", 2.5], ["attendre", 0.6]]},
	"tournoi": {"depart": "8.", "etapes": [["attendre", 1.2], ["marcher", "right", 1.5], ["attendre", 0.6]]},
	"lanterne": {"depart": "11.", "etapes": [["attendre", 1.2], ["marcher", "up", 3.0], ["attendre", 0.6]]},
	"doyenne": {"depart": "10.", "etapes": [["attendre", 1.2], ["marcher", "up", 1.0], ["attendre", 0.6]]},
}

var args := {}


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var kv: PackedStringArray = a.split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else ""
	if args.has("images"):
		DirAccess.make_dir_recursive_absolute(args["images"])
	# Fenêtre de 1600 x 900 : le jeu (320 x 180) agrandi exactement 5 fois ; ×1,2 ensuite = 1920 x 1080, soit ×6.
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(Vector2i(1600, 900))
	_run.call_deferred()


# Avec images=<dossier> : chaque image affichée est enregistrée en PNG (taille de la fenêtre).
# À lancer avec --fixed-fps 30 : le temps du jeu avance d'1/30 s par image, même si l'enregistrement est lent.
var image_index := 0
func _process(_delta: float) -> bool:
	if args.has("images"):
		var img := root.get_texture().get_image()
		img.save_png(args["images"].path_join("%05d.png" % image_index))
		image_index += 1
	return false


func _node(nom: String) -> Node:
	return root.get_node_or_null(nom)


func _checkpoints() -> Dictionary:
	var f := FileAccess.open(CHECKPOINTS, FileAccess.READ)
	return JSON.parse_string(f.get_as_text())


func _trouver(data: Dictionary, debut: String) -> Dictionary:
	for c in data.get("checkpoints", []):
		if String(c.get("name", "")).begins_with(debut):
			return c
	push_error("Point de départ introuvable : " + debut)
	return {}


# Même logique que _go() de scripts/debug_menu.gd.
func _appliquer(data: Dictionary, checkpoint: Dictionary) -> void:
	var progress := _node("Progress")
	progress.reset()
	for quest_id in checkpoint.get("done", []):
		progress.quest_states[quest_id] = progress.DONE
		progress.quest_counts[quest_id] = progress.get_goal(quest_id)
	for quest_id in checkpoint.get("active", []):
		progress.quest_states[quest_id] = progress.ACTIVE
		progress.quest_counts[quest_id] = 0
	var counts: Dictionary = checkpoint.get("counts", {})
	for quest_id in counts:
		progress.quest_counts[quest_id] = int(counts[quest_id])
	var flags: Array = checkpoint.get("flags", []).duplicate()
	if checkpoint.get("skip_tutorials", true):
		flags.append_array(data.get("common", {}).get("flags", []))
	for flag_name in flags:
		progress.set_flag(flag_name)
	for item_id in checkpoint.get("items", []):
		_node("Inventory").add_item(item_id, int(checkpoint.get("item_counts", {}).get(item_id, 1)), false)
	for map_name in checkpoint.get("visited", []):
		progress.visit_map(map_name)
	progress.valor = int(checkpoint.get("valor", 0))
	progress.quests_changed.emit()
	progress.valor_changed.emit(0)
	_node("Game").change_map("res://scenes/maps/%s.tscn" % checkpoint.get("map", ""), checkpoint.get("spawn", ""))


func _attendre(secondes: float) -> void:
	await create_timer(secondes).timeout


func _touche(action: String) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = true
	Input.parse_input_event(ev)
	await process_frame
	var up := InputEventAction.new()
	up.action = action
	up.pressed = false
	Input.parse_input_event(up)
	await process_frame


func _marcher(direction: String, secondes: float) -> void:
	var actions := []
	for d in direction.split("_"):
		actions.append("move_" + d)
	for a in actions:
		Input.action_press(a)
	await _attendre(secondes)
	for a in actions:
		Input.action_release(a)


# Texte de la réplique affichée dans la boîte de dialogue ("" s'il n'y en a pas).
func _replique() -> String:
	for n in root.find_children("*", "", true, false):
		var s: Script = n.get_script()
		if s != null and s.resource_path.ends_with("dialogue_box.gd") and n.is_visible_in_tree():
			return String(n.text_label.text)
	return ""


func _jusqu_a(texte: String) -> void:
	# Attendre l'ouverture du dialogue (scène jouée en arrivant), puis avancer réplique par réplique.
	for i in 120:
		if _replique() != "":
			break
		await _attendre(0.1)
	for i in 40:
		if texte in _replique():
			await _attendre(0.9)           # laisser le texte s'écrire
			return
		await _touche("interact")          # finit la réplique en cours…
		await _attendre(0.15)
		if texte in _replique():
			continue
		await _touche("interact")          # …puis passe à la suivante
		await _attendre(0.35)
	push_error("Réplique introuvable : " + texte)


func _run() -> void:
	await process_frame
	if args.has("photos"):
		await _photos(args["photos"])
		quit()
		return
	var nom: String = args.get("plan", "")
	if not PLANS.has(nom):
		push_error("Plan inconnu : %s (plans : %s)" % [nom, ", ".join(PLANS.keys())])
		quit(1)
		return
	var plan: Dictionary = PLANS[nom]
	if plan.get("cinematique", false):
		change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	elif plan.has("scene"):
		change_scene_to_file(plan["scene"])
	else:
		var data := _checkpoints()
		_appliquer(data, _trouver(data, plan["depart"]))
	for e in plan["etapes"]:
		match e[0]:
			"attendre": await _attendre(e[1])
			"marcher": await _marcher(e[1], e[2])
			"parler": await _touche("interact")
			"touche": await _touche(e[1])
			"jusqu_a": await _jusqu_a(e[1])
			"dialogue": _node("Dialogue").start_conversation(e[1])
			"couronne": await _touche("present_crown")
			"jumeau": _node("Game").chosen_twin = e[1]
	quit()


func _photos(dossier: String) -> void:
	DirAccess.make_dir_recursive_absolute(dossier)
	var data := _checkpoints()
	var i := 0
	for c in data.get("checkpoints", []):
		_appliquer(data, c)
		await _attendre(2.5)
		var img := root.get_texture().get_image()
		img.save_png(dossier.path_join("point_%02d.png" % i))
		print("photo ", i, " : ", c.get("name"))
		i += 1
