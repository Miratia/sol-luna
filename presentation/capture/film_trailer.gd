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
#   ["aller_vers", cible]       (marche jusqu'à un PNJ, désigné par son dialogue_id, ou un nœud « SearchSpots/… »)
#   ["lire", n, couronne]       (lit jusqu'à n répliques au rythme de lecture ; couronne = true : présente la
#                                couronne sur chaque réplique verte ou violette ; les [PLACEHOLDER] passent vite)
#   ["tir_arc"]                 (joue le mini-jeu de tir à l'arc : appuie quand le viseur passe au centre)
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

	# ---- Vidéo de gameplay (presentation/capture/monter_gameplay.py) ----
	"gp_intro": {"cinematique": true, "etapes": [["attendre", 30.0]]},
	"gp_choix": {"scene": "res://scenes/ui/twin_choice.tscn", "etapes": [["attendre", 1.4], ["touche", "move_right"], ["attendre", 1.2],
		["touche", "move_left"], ["attendre", 1.0], ["touche", "ui_accept"], ["attendre", 3.0], ["lire", 8, false], ["attendre", 1.5]]},
	"gp_inventaire": {"depart": "1b.", "etapes": [["attendre", 1.5], ["touche", "inventory"], ["attendre", 2.2], ["touche", "interact"],
		["attendre", 4.0], ["touche", "interact"], ["attendre", 1.2]]},
	"gp_hall": {"depart": "1.", "etapes": [["attendre", 2.5], ["marcher", "down", 1.0], ["aller_vers", "SearchSpots/TakeKingdomMap"],
		["touche", "interact"], ["lire", 6, false], ["attendre", 1.0], ["touche", "inventory"], ["attendre", 2.0], ["touche", "interact"],
		["attendre", 1.5], ["touche", "interact"], ["attendre", 1.5], ["touche", "interact"], ["attendre", 3.0], ["touche", "interact"], ["attendre", 1.5]]},
	"gp_journal": {"depart": "2.", "etapes": [["attendre", 1.5], ["touche", "toggle_quests"], ["attendre", 2.0], ["touche", "move_down"],
		["attendre", 1.5], ["touche", "move_down"], ["attendre", 1.5], ["touche", "move_right"], ["attendre", 1.5], ["touche", "move_right"],
		["attendre", 1.5], ["touche", "toggle_quests"], ["attendre", 1.0]]},
	"gp_boulangere": {"depart": "1b.", "etapes": [["attendre", 1.0], ["aller_vers", "ch1_courtyard_baker"], ["touche", "interact"],
		["lire", 8, false], ["attendre", 1.5]]},
	"gp_archives": {"depart": "2.", "etapes": [["attendre", 1.0], ["aller_vers", "SearchSpots/Archives1"], ["touche", "interact"],
		["lire", 5, false], ["attendre", 0.8], ["aller_vers", "SearchSpots/Archives2"], ["touche", "interact"], ["lire", 5, false], ["attendre", 1.0]]},
	"gp_patisserie": {"depart": "3.", "etapes": [["lire", 14, true], ["attendre", 1.5]]},
	"gp_trone": {"depart": "4.", "etapes": [["attendre", 1.0], ["lire", 12, false], ["attendre", 1.5]]},
	"gp_windleaf": {"depart": "7.", "etapes": [["attendre", 4.5], ["lire", 6, false], ["marcher", "right", 2.0], ["marcher", "up", 1.0], ["attendre", 1.0]]},
	"gp_soldat": {"depart": "7c.", "etapes": [["attendre", 1.0], ["aller_vers", "ch6_drunk_soldier"], ["touche", "interact"],
		["lire", 14, true], ["attendre", 1.5]]},
	"gp_foret": {"depart": "7f.", "etapes": [["attendre", 1.0], ["marcher", "up", 4.0], ["lire", 6, false], ["marcher", "up", 2.0], ["attendre", 1.0]]},
	"gp_tournoi": {"depart": "8.", "etapes": [["attendre", 1.0], ["aller_vers", "ch6_champion"], ["touche", "interact"], ["lire", 10, false],
		["tir_arc"], ["lire", 8, false], ["attendre", 1.5]]},
	"gp_leap": {"depart": "9.", "etapes": [["attendre", 1.5], ["touche", "royal_leap"], ["attendre", 2.0], ["touche", "move_left"], ["attendre", 1.3],
		["touche", "move_left"], ["attendre", 1.3], ["touche", "move_right"], ["attendre", 1.3], ["touche", "royal_leap"], ["attendre", 1.0]]},
	"gp_doyenne": {"depart": "10.", "etapes": [["attendre", 1.5], ["dialogue", "ch7_elder"], ["lire", 8, true], ["attendre", 1.5]]},
	"gp_lanterne": {"depart": "11.", "etapes": [["attendre", 1.0], ["lire", 4, false], ["marcher", "up", 5.0], ["attendre", 1.0]]},
}

var args := {}


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var kv: PackedStringArray = a.split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else ""
	if args.has("images"):
		DirAccess.make_dir_recursive_absolute(args["images"])
		meta = FileAccess.open(args["images"].path_join("meta.tsv"), FileAccess.WRITE)
	# Fenêtre de 1600 x 900 : le jeu (320 x 180) agrandi exactement 5 fois ; ×1,2 ensuite = 1920 x 1080, soit ×6.
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(Vector2i(1600, 900))
	_run.call_deferred()


# Avec images=<dossier> : chaque image affichée est enregistrée en PNG (taille de la fenêtre).
# À lancer avec --fixed-fps 30 : le temps du jeu avance d'1/30 s par image, même si l'enregistrement est lent.
# Avec jpg : images JPEG (bien plus légères pour les longs plans). meta.tsv note, pour chaque image, la réplique
# affichée : le montage retire les images où l'on voit un texte [PLACEHOLDER].
var image_index := 0
var meta: FileAccess = null
func _process(_delta: float) -> bool:
	if args.has("images"):
		var img := root.get_texture().get_image()
		if args.has("jpg"):
			img.save_jpg(args["images"].path_join("%05d.jpg" % image_index), 0.92)
		else:
			img.save_png(args["images"].path_join("%05d.png" % image_index))
		_sans_placeholder_tir_arc()
		if meta:
			meta.store_line("%d\t%s" % [image_index, _replique_visible().replace("\t", " ").replace("\n", " ")])
		image_index += 1
	return false


# Mini-jeu de tir à l'arc : ses étiquettes n'ont pas encore leur texte définitif (« [PLACEHOLDER] … ») ;
# pour la vidéo seulement, on retire la mention à l'écran (les fichiers du jeu ne changent pas).
var _tir_arc_noeud: Node = null
func _sans_placeholder_tir_arc() -> void:
	if _tir_arc_noeud == null or not is_instance_valid(_tir_arc_noeud):
		if image_index % 10 != 0:
			return
		_tir_arc_noeud = null
		for n in root.find_children("*", "", true, false):
			var s: Script = n.get_script()
			if s != null and s.resource_path.ends_with("archery_game.gd"):
				_tir_arc_noeud = n
		if _tir_arc_noeud == null:
			return
	for l in _tir_arc_noeud.find_children("*", "Label", true, false):
		if "[PLACEHOLDER]" in l.text:
			l.text = l.text.replace("[PLACEHOLDER] ", "").replace("[PLACEHOLDER]", "")


# Boîte de dialogue (gardée en mémoire, recherchée de temps en temps) et texte réellement affiché.
var _boite_memo: Node = null
var _boite_age := 0
func _boite() -> Node:
	_boite_age += 1
	if (_boite_memo == null or not is_instance_valid(_boite_memo)) and _boite_age % 10 == 0:
		for n in root.find_children("*", "", true, false):
			var s: Script = n.get_script()
			if s != null and s.resource_path.ends_with("dialogue_box.gd"):
				_boite_memo = n
				break
	return _boite_memo if _boite_memo != null and is_instance_valid(_boite_memo) else null


func _replique_visible() -> String:
	var b := _boite()
	if b == null or not b.is_visible_in_tree():
		return ""
	return String(b.text_label.text)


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
			"aller_vers": await _aller_vers(e[1])
			"lire": await _lire(int(e[1]), bool(e[2]))
			"tir_arc": await _tir_arc()
	if meta:
		meta.close()
	quit()


func _scene_nodes(script_suffix: String) -> Array:
	var out := []
	if current_scene == null:
		return out
	for n in current_scene.find_children("*", "", true, false):
		var s: Script = n.get_script()
		if s != null and s.resource_path.ends_with(script_suffix):
			out.append(n)
	return out


func _joueur() -> Node2D:
	var l := _scene_nodes("player.gd")
	return l[0] if l.size() > 0 else null


func _cible(spec: String) -> Node2D:
	if "/" in spec:
		return current_scene.get_node_or_null(spec)
	for n in _scene_nodes("npc.gd"):
		if String(n.get("dialogue_id")) == spec:
			return n
	return null


# Marche jusqu'à la cible : appuie sur les directions vers elle, contourne un obstacle en cas de blocage.
func _aller_vers(spec: String) -> void:
	for i in 60:                                  # la carte peut être en train de se charger
		if _joueur() != null and _cible(spec) != null and not _node("Game").is_changing_map:
			break
		await _attendre(0.1)
	var j := _joueur()
	var c := _cible(spec)
	if j == null or c == null:
		push_error("aller_vers : introuvable " + spec)
		return
	var dernier := j.global_position
	var bloque := 0.0
	var t := 0.0
	var actions := ["move_left", "move_right", "move_up", "move_down"]
	while t < 10.0:
		var d: Vector2 = c.global_position + Vector2(0, 10) - j.global_position
		if d.length() < 14.0:
			break
		for a in actions:
			Input.action_release(a)
		if bloque > 0.4:                           # bloqué : un pas de côté
			var cote := "move_left" if abs(d.y) > abs(d.x) else "move_up"
			Input.action_press(cote)
			await _attendre(0.35)
			Input.action_release(cote)
			bloque = 0.0
			continue
		if d.x > 3: Input.action_press("move_right")
		elif d.x < -3: Input.action_press("move_left")
		if d.y > 3: Input.action_press("move_down")
		elif d.y < -3: Input.action_press("move_up")
		await _attendre(0.1)
		t += 0.1
		bloque = bloque + 0.1 if j.global_position.distance_to(dernier) < 0.5 else 0.0
		dernier = j.global_position
	for a in actions:
		Input.action_release(a)
	await _attendre(0.3)


# Lit les répliques au rythme d'un lecteur ; présente la couronne sur les répliques qui la font réagir.
func _lire(maximum: int, couronne: bool) -> void:
	for i in 80:
		var b0 := _boite()
		if b0 != null and b0.is_visible_in_tree():
			break
		await _attendre(0.1)
	var lues := 0
	while lues < maximum:
		var b := _boite()
		if b == null or not b.is_visible_in_tree():
			break
		for k in 120:                              # attendre que la réplique soit écrite
			if b.call("_is_line_complete"):
				break
			await _attendre(0.05)
		var texte := String(b.text_label.text)
		if "[PLACEHOLDER]" in texte:
			await _attendre(0.1)                   # retirée au montage : on passe vite
		else:
			await _attendre(clampf(texte.length() / 22.0, 1.3, 3.2))
			var ligne: Dictionary = b.lines[b.current] if b.current < b.lines.size() else {}
			if couronne and ligne.get("crown") in ["green", "purple"]:
				await _touche("present_crown")
				await _attendre(2.8)
		await _touche("interact")
		await _attendre(0.25)
		lues += 1


# Mini-jeu de tir à l'arc : appuie quand le viseur passe près du centre (d'abord à l'horizontale, puis à la verticale).
func _tir_arc() -> void:
	var jeu: Node = null
	for i in 200:
		for n in root.find_children("*", "", true, false):
			var s: Script = n.get_script()
			if s != null and s.resource_path.ends_with("archery_game.gd"):
				jeu = n
		if jeu != null:
			break
		var b := _boite()
		if b != null and b.is_visible_in_tree():
			await _lire(1, false)
		await _attendre(0.1)
	if jeu == null:
		push_error("tir_arc : le mini-jeu n'a pas démarré")
		return
	var images := 0
	while is_instance_valid(jeu) and jeu.is_inside_tree() and jeu.visible and images < 30 * 150:
		if jeu.get("waiting_press"):
			var aim: Vector2 = jeu.get("aim")
			var phase_x: bool = aim.y == 0.0
			if (phase_x and abs(aim.x) < 0.05) or (not phase_x and abs(aim.y) < 0.05):
				await _touche("interact")
				await _attendre(0.2)
		await process_frame
		images += 1
	await _attendre(0.5)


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
