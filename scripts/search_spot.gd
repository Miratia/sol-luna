# Endroit à fouiller (par exemple une étagère des archives) : une petite zone devant l'objet.
# Quand on peut la fouiller, elle scintille ; le joueur s'en approche et appuie sur la touche
# d'action : un dialogue se joue (avec ses effets, par exemple faire avancer une quête).
# Chaque endroit ne se fouille qu'une fois (drapeau "searched_<spot_id>").
# Ces endroits sont créés par tools/build_map.py (ligne ;search= dans un plan de carte).
extends Area2D

# Identifiant unique de l'endroit (sert au drapeau "déjà fouillé").
@export var spot_id: String = ""
# Dialogue joué quand on fouille (dialogues/<id>.json).
@export var dialogue_id: String = ""
# Quête qui doit être en cours pour pouvoir fouiller.
@export var quest_id: String = ""
# Drapeau qui doit être vrai pour pouvoir fouiller (vide = aucun). Ex. : la scène d'arrivée est jouée.
# Plusieurs drapeaux : séparés par "+" (ex. "has_ladder+has_ribbon"), ils doivent tous être vrais.
@export var required_flag: String = ""
# Mot affiché à côté de l'endroit (texte "prompt_<mot>" dans quests.json, partie "ui") :
# "search" (fouiller), "take" (prendre), "place" (poser), "hang" (accrocher)...
@export var prompt: String = "search"
# Taille de la zone (en pixels) où le joueur doit se tenir. (0, 0) = la taille de la scène (une case).
# Plus grande, par exemple autour d'une table : on peut alors y aller par plusieurs côtés.
@export var zone_size := Vector2.ZERO

# Le joueur, quand il est dans la zone (sinon null).
var player_nearby: Node2D = null

@onready var sparkle: CPUParticles2D = $Sparkle


func _ready() -> void:
	if zone_size != Vector2.ZERO:
		var zone := RectangleShape2D.new()
		zone.size = zone_size
		$CollisionShape2D.shape = zone
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	# Quand on peut fouiller, le mot « › Search » s'affiche à côté (voir scripts/interact_prompt.gd).
	add_to_group("interactable")


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_nearby = body


func _on_body_exited(body: Node2D) -> void:
	if body == player_nearby:
		player_nearby = null


# On ne peut fouiller que si la quête est en cours, le drapeau demandé est vrai, et pas encore fouillé.
func can_search() -> bool:
	if Progress.get_flag("searched_" + spot_id):
		return false
	if quest_id != "" and Progress.get_state(quest_id) != Progress.ACTIVE:
		return false
	return Progress.flags_all(required_flag)


func prompt_kind() -> String:
	return prompt if player_nearby != null and can_search() else ""


func prompt_anchor() -> Vector2:
	return global_position + Vector2(11, -12)


func _process(_delta: float) -> void:
	# Le scintillement indique au joueur qu'il y a quelque chose à fouiller ici.
	sparkle.emitting = can_search()
	# Tutoriel : la première fois qu'il est devant un endroit à fouiller, on lui apprend la touche.
	if player_nearby != null and sparkle.emitting:
		Progress.request_hint("search")


func _unhandled_input(event: InputEvent) -> void:
	if player_nearby == null or Dialogue.is_active or Cutscene.is_playing or not can_search():
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		# Le drapeau est mis AVANT le dialogue : on ne peut pas relancer la fouille pendant qu'il se joue.
		Progress.set_flag("searched_" + spot_id)
		Dialogue.start_conversation(dialogue_id)
