# Noms des touches d'une action, pour les afficher au joueur (tutoriel, panneau des quêtes...).
# Les actions utilisent la POSITION des touches (physical_keycode) : Godot donne la lettre qui
# est à cette position sur le clavier du joueur (ex. W sur QWERTY devient Z sur AZERTY).
# Utilisation : Keys.names("interact") -> ["Space", "Enter", "E"] ; Keys.names("move_up", true) -> ["Z"]
class_name Keys


static func names(action: String, letters_only: bool = false) -> Array[String]:
	var result: Array[String] = []
	for event in InputMap.action_get_events(action):
		if not event is InputEventKey:
			continue
		var key: Key = event.physical_keycode if event.physical_keycode != KEY_NONE else event.keycode
		var shown_key := DisplayServer.keyboard_get_label_from_physical(key)
		if shown_key == KEY_NONE:
			shown_key = key
		var key_name := OS.get_keycode_string(shown_key)
		if letters_only and key_name.length() != 1:
			continue
		if not result.has(key_name):
			result.append(key_name)
	return result


# Première touche-lettre d'une action (ex. "Z" pour move_up sur AZERTY), ou sa première touche.
static func letter(action: String) -> String:
	var letters := names(action, true)
	if not letters.is_empty():
		return letters[0]
	var all := names(action)
	return all[0] if not all.is_empty() else "?"
