# Cinématique d'ouverture : une suite de "tableaux" décrits dans dialogues/intro.json.
# Chaque tableau :
#   - des calques ("layers") : une image (ou une couleur unie) qui glisse doucement de "from" à "to"
#     pendant le tableau. Les calques lointains bougent peu, les proches bougent plus : c'est la
#     parallaxe, qui donne une impression de profondeur ;
#   - des textes ("captions") affichés l'un après l'autre en bas de l'écran, lettre par lettre ;
#   - une transition d'entrée : "crossfade" (fondu enchaîné) ou "black" (passage par le noir) ;
#   - des particules ("particles") : "petals" (pétales de lys), "embers" (braises),
#     "dust" (poussière dorée), "rain" (pluie). On peut en mettre plusieurs : ["dust", "petals"].
# À la fin : le titre du jeu (carton "game_title" de dialogues/titles.json), puis l'écran de choix.
# Espace / Entrée : afficher tout le texte, puis passer à la suite.  Échap : passer la cinématique.
# Sans appui, la suite arrive toute seule, après un temps qui dépend de la longueur du texte
# ("reading_letters_per_second" et "auto_advance_seconds" dans intro.json).
extends Control

const INTRO_FILE := "res://dialogues/intro.json"
# Scène lancée à la fin de la cinématique.
const NEXT_SCENE := "res://scenes/ui/twin_choice.tscn"
# Vitesse d'écriture des textes, en lettres par seconde.
const LETTERS_PER_SECOND := 30.0
# Durée du fondu enchaîné entre deux tableaux, en secondes.
const CROSSFADE_SECONDS := 1.0
# Durée minimale d'un tableau (pour le glissement des calques), en secondes.
const MIN_TABLEAU_SECONDS := 4.0
# Particules qui brillent : leur couleur dépasse le blanc (valeurs au-dessus de 1),
# donc la brillance du jeu (scenes/glow_environment.tres) les fait rayonner.
const GLOWING_PARTICLES := {
	"embers": Color(2.4, 1.5, 0.9),  # braises : orange vif
	"dust": Color(2.6, 2.2, 1.3),    # poussière dorée
}

var tableaux: Array = []
# Secondes d'attente après un texte complet avant de continuer tout seul (0 = attendre une touche).
var auto_advance_seconds: float = 3.0
# Vitesse de lecture du joueur, en lettres par seconde ("reading_letters_per_second" dans intro.json).
# Un texte complet reste affiché (longueur / vitesse) secondes, et au moins auto_advance_seconds :
# un long texte reste donc plus longtemps qu'un court. 0 = toujours auto_advance_seconds.
var reading_letters_per_second: float = 0.0
# Ouverture : couleur de départ de l'écran (blanc par défaut) et durée du fondu vers le premier tableau.
var opening_color: Color = Color.WHITE
var opening_fade_seconds: float = 2.0
# Musique (réglages "music" dans intro.json) : le lecteur, le fichier, le tableau où elle démarre
# (numéroté à partir de 1, comme les notes du JSON), la durée du fondu d'arrivée et le volume.
var music_player: AudioStreamPlayer = null
var music_file: String = ""
var music_start_tableau: int = 1
var music_fade_in_seconds: float = 2.0
var music_volume_db: float = 0.0
var tableau_index: int = -1
var caption_index: int = 0
var captions: Array = []
# Nombre de lettres affichées (avec une virgule pour avancer en douceur).
var shown_letters: float = 0.0
# Temps passé depuis que le texte en cours est complet.
var hold_time: float = 0.0
# Vrai pendant un passage par le noir : on ignore les touches.
var is_busy: bool = true
# Le tableau affiché (un Control qui contient ses calques).
var current_view: Control = null

@onready var stage: Control = $Stage
@onready var text_box: ColorRect = $TextBox
@onready var text_label: Label = $TextBox/Text
@onready var next_arrow: TextureRect = $TextBox/NextArrow


func _ready() -> void:
	# Défilement fluide : pendant la cinématique, Godot dessine directement à la taille de l'écran
	# ("canvas_items") au lieu de dessiner en 320 x 180 puis d'agrandir ("viewport").
	# Les pixels des images restent aussi gros et nets, mais les calques peuvent glisser d'un pixel
	# d'ÉCRAN à la fois (6 fois plus fin qu'un pixel du jeu) : plus de petits sauts saccadés.
	get_tree().root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	# On désactive aussi l'arrondi des positions au pixel entier (réglage pixel art du projet) :
	# les calques peuvent se placer ENTRE deux pixels d'écran, le glissement devient continu.
	get_tree().root.snap_2d_transforms_to_pixel = false
	_load()
	if tableaux.is_empty():
		push_warning("Aucun tableau dans " + INTRO_FILE)
		finish()
		return
	# L'écran commence de la couleur d'ouverture (blanc), puis le premier tableau apparaît en fondu.
	Game.fade_rect.color = Color(opening_color, 1.0)
	_build_view(0)
	var opening := create_tween()
	opening.tween_property(Game.fade_rect, "color:a", 0.0, opening_fade_seconds)
	await opening.finished
	# Le rectangle de fondu de Game redevient noir : il sert aussi aux changements de carte.
	Game.fade_rect.color = Color(0, 0, 0, 0)
	is_busy = false


func _load() -> void:
	var file := FileAccess.open(INTRO_FILE, FileAccess.READ)
	if file == null:
		push_error("Impossible d'ouvrir " + INTRO_FILE)
		return
	var data = JSON.parse_string(file.get_as_text())
	if data is Dictionary:
		tableaux = data.get("tableaux", [])
		auto_advance_seconds = float(data.get("auto_advance_seconds", 3.0))
		reading_letters_per_second = float(data.get("reading_letters_per_second", 0.0))
		opening_color = Color(data.get("opening_color", "#ffffff"))
		opening_fade_seconds = float(data.get("opening_fade_seconds", 2.0))
		var music: Dictionary = data.get("music", {})
		music_file = music.get("file", "")
		music_start_tableau = int(music.get("start_tableau", 1))
		music_fade_in_seconds = float(music.get("fade_in_seconds", 2.0))
		music_volume_db = float(music.get("volume_db", 0.0))


# Godot appelle _process() à chaque image ("delta" = temps écoulé depuis la précédente).
func _process(delta: float) -> void:
	if is_busy or tableau_index < 0:
		return
	if not _is_caption_complete():
		shown_letters += LETTERS_PER_SECOND * delta
		text_label.visible_characters = int(shown_letters)
		next_arrow.visible = false
		return
	# Texte complet : la petite flèche clignote ("Espace pour continuer"), visible une demi-seconde sur deux.
	next_arrow.visible = fmod(Time.get_ticks_msec() / 500.0, 2.0) < 1.0
	# On attend un peu, puis on continue tout seul.
	hold_time += delta
	if auto_advance_seconds > 0.0 and hold_time >= _hold_seconds(text_label.text):
		_next()


# Temps d'affichage d'un texte complet avant de passer à la suite (voir reading_letters_per_second).
# Un tableau peut allonger ou raccourcir ce temps avec "hold_adjust_seconds" (ex. -1.0 = une seconde de moins).
func _hold_seconds(text: String) -> float:
	var seconds := auto_advance_seconds
	if reading_letters_per_second > 0.0:
		seconds = max(auto_advance_seconds, text.length() / reading_letters_per_second)
	if tableau_index >= 0:
		seconds += float(tableaux[tableau_index].get("hold_adjust_seconds", 0.0))
	return max(seconds, 1.0)


func _unhandled_input(event: InputEvent) -> void:
	if is_busy:
		return
	if event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		if not _is_caption_complete():
			text_label.visible_characters = -1   # -1 = tout le texte
			shown_letters = text_label.text.length()
		else:
			_next()
	elif event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		finish()


# Passe au texte suivant, ou au tableau suivant, ou termine la cinématique.
func _next() -> void:
	if caption_index + 1 < captions.size():
		_show_caption(caption_index + 1)
	elif tableau_index + 1 < tableaux.size():
		_go_to_tableau(tableau_index + 1)
	else:
		_end_with_title()


# Fin normale : fondu au noir, titre du jeu, puis l'écran de choix.
func _end_with_title() -> void:
	is_busy = true
	await Game.fade_to(1.0)
	text_box.visible = false
	if current_view != null:
		current_view.queue_free()
	# Le fond de la cinématique est noir lui aussi : on peut enlever le noir du fondu sans que ça se voie,
	# puis afficher le carton de titre.
	Game.fade_rect.color.a = 0.0
	await Cutscene.title_card("game_title")
	finish()


func _go_to_tableau(index: int) -> void:
	var transition: String = tableaux[index].get("transition", "crossfade")
	if transition == "black":
		is_busy = true
		await Game.fade_to(1.0)
		_build_view(index)
		await Game.fade_to(0.0)
		is_busy = false
	else:
		_build_view(index, true)


# Construit le tableau numéro "index" : ses calques (qui commencent à glisser) et son premier texte.
func _build_view(index: int, crossfade: bool = false) -> void:
	tableau_index = index
	var tableau: Dictionary = tableaux[index]
	if index + 1 >= music_start_tableau:
		_start_music()
	captions = tableau.get("captions", [])
	if captions.is_empty():
		captions = [""]   # tableau sans texte : un "texte vide" qui dure le temps d'attente

	var view := Control.new()
	view.set_anchors_preset(Control.PRESET_FULL_RECT)
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(view)

	# Un tween fait glisser tous les calques en même temps, pendant toute la durée du tableau.
	var seconds := _estimate_seconds(captions)
	var tween: Tween = null   # créé seulement si au moins un calque bouge
	for layer in tableau.get("layers", []):
		var node := _make_layer(layer)
		view.add_child(node)
		if layer.has("from"):
			node.position = _to_vector(layer["from"])
			if tween == null:
				# TRANS_SINE + EASE_IN_OUT : le calque démarre doucement, prend sa vitesse, puis ralentit
				# avant de s'arrêter (au lieu de démarrer et de s'arrêter d'un coup).
				tween = view.create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			tween.tween_property(node, "position", _to_vector(layer.get("to", layer["from"])), seconds)

	# Particules, par-dessus les calques (elles apparaissent et disparaissent avec le tableau).
	var particles = tableau.get("particles", [])
	if particles is String:
		particles = [particles]
	for preset in particles:
		view.add_child(_make_particles(preset))

	# Fondu enchaîné : le nouveau tableau apparaît par-dessus l'ancien, puis l'ancien disparaît.
	var old_view := current_view
	current_view = view
	if old_view != null:
		if crossfade:
			view.modulate.a = 0.0
			var fade := view.create_tween()
			fade.tween_property(view, "modulate:a", 1.0, CROSSFADE_SECONDS)
			fade.tween_callback(old_view.queue_free)
		else:
			old_view.queue_free()
	_show_caption(0)


# Un calque : une image (TextureRect à sa taille réelle) ou une couleur qui remplit l'écran.
func _make_layer(layer: Dictionary) -> Control:
	if layer.has("image") and layer["image"] != "":
		var picture := TextureRect.new()
		picture.texture = load(layer["image"])
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return picture
	var fill := ColorRect.new()
	fill.color = Color(layer.get("color", "#000000"))
	fill.set_anchors_preset(Control.PRESET_FULL_RECT)
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return fill


# Crée un effet de particules. CPUParticles2D est un nœud de Godot qui fait apparaître, bouger
# et disparaître des dizaines de petites images. Chaque effet a ses réglages :
#   amount = nombre de particules à l'écran, lifetime = durée de vie d'une particule (secondes),
#   emission_rect = rectangle où elles naissent, direction / spread = direction de départ et
#   dispersion (degrés), initial_velocity = vitesse de départ, gravity = force qui les attire.
func _make_particles(preset: String) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	# Elles naissent avec un fondu et disparaissent avec un fondu (opacité de 0 à 1, puis 1 à 0).
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.15, 0.85, 1.0])
	fade.colors = PackedColorArray([Color(1, 1, 1, 0), Color.WHITE, Color.WHITE, Color(1, 1, 1, 0)])
	p.color_ramp = fade
	match preset:
		"petals":   # pétales de lys qui tombent en tournoyant, poussés par le vent
			p.texture = load("res://assets/ui/particles/petal.png")
			p.amount = 24
			p.lifetime = 9.0
			p.position = Vector2(160, -10)
			p.emission_rect_extents = Vector2(220, 4)
			p.direction = Vector2(1, 0.6)
			p.spread = 25.0
			p.initial_velocity_min = 8.0
			p.initial_velocity_max = 18.0
			p.gravity = Vector2(3, 9)
			p.angle_min = 0.0
			p.angle_max = 360.0
			p.angular_velocity_min = -90.0
			p.angular_velocity_max = 90.0
		"embers":   # braises qui montent du bas de l'écran
			p.texture = load("res://assets/ui/particles/ember.png")
			p.amount = 30
			p.lifetime = 4.0
			p.position = Vector2(160, 190)
			p.emission_rect_extents = Vector2(180, 4)
			p.direction = Vector2(0, -1)
			p.spread = 15.0
			p.initial_velocity_min = 15.0
			p.initial_velocity_max = 32.0
			p.gravity = Vector2(0, -6)
		"dust":     # poussière dorée qui flotte lentement partout
			p.texture = load("res://assets/ui/particles/dust.png")
			p.amount = 30
			p.lifetime = 6.0
			p.position = Vector2(160, 90)
			p.emission_rect_extents = Vector2(170, 95)
			p.direction = Vector2(1, 0)
			p.spread = 180.0
			p.initial_velocity_min = 2.0
			p.initial_velocity_max = 6.0
			p.gravity = Vector2.ZERO
		"rain":     # pluie un peu penchée
			p.texture = load("res://assets/ui/particles/rain.png")
			p.amount = 80
			p.lifetime = 1.2
			p.position = Vector2(190, -10)
			p.emission_rect_extents = Vector2(220, 4)
			p.direction = Vector2(-0.3, 1)
			p.spread = 2.0
			p.initial_velocity_min = 180.0
			p.initial_velocity_max = 220.0
			p.gravity = Vector2.ZERO
			p.particle_flag_align_y = true   # les gouttes s'alignent sur leur direction
		_:
			push_warning("Particules inconnues : " + preset)
	if GLOWING_PARTICLES.has(preset):
		p.modulate = GLOWING_PARTICLES[preset]
	# "preprocess" : l'effet est déjà lancé quand le tableau apparaît (l'écran n'est pas vide au début).
	p.preprocess = p.lifetime
	return p


func _show_caption(index: int) -> void:
	next_arrow.visible = false
	caption_index = index
	text_label.text = captions[index]
	text_box.visible = captions[index] != ""
	shown_letters = 0.0
	text_label.visible_characters = 0
	hold_time = 0.0


# Durée estimée d'un tableau : le temps d'écrire et de lire chaque texte.
func _estimate_seconds(texts: Array) -> float:
	var total := 0.0
	for text in texts:
		total += String(text).length() / LETTERS_PER_SECOND + max(_hold_seconds(String(text)), 1.5)
	return max(total, MIN_TABLEAU_SECONDS)


func _is_caption_complete() -> bool:
	return text_label.visible_characters == -1 or text_label.visible_characters >= text_label.text.length()


func _to_vector(values: Array) -> Vector2:
	return Vector2(values[0], values[1])


# Fin de la cinématique : on passe à l'écran de choix (avec le fondu du gestionnaire Game).
func finish() -> void:
	is_busy = true
	# La musique s'éteint en fondu pendant que l'écran passe au noir (sinon elle serait coupée net).
	if music_player != null:
		var fade := create_tween()
		fade.tween_property(music_player, "volume_db", -60.0, Game.FADE_DURATION)
	Game.change_map(NEXT_SCENE, "")


# Lance la musique en fondu (une seule fois, au tableau prévu dans intro.json).
func _start_music() -> void:
	if music_player != null or music_file == "":
		return
	music_player = AudioStreamPlayer.new()
	music_player.stream = load(music_file)
	# Le fondu d'arrivée part d'un volume presque nul (-60 dB) jusqu'au volume choisi.
	music_player.volume_db = -60.0
	add_child(music_player)
	music_player.play()
	var fade := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	fade.tween_property(music_player, "volume_db", music_volume_db, music_fade_in_seconds)


# Quand la cinématique disparaît (changement de scène), on remet le réglage habituel du jeu.
func _exit_tree() -> void:
	get_tree().root.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
	get_tree().root.snap_2d_transforms_to_pixel = true
