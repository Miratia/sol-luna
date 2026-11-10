# Couronne de Lily, présentée pendant un dialogue (touche C, action "present_crown").
# Posée dans la boîte de dialogue (scenes/ui/dialogue_box.tscn) :
#   - tant que le joueur a la couronne, une petite indication « C › Present the crown » est en bas à droite ;
#   - quand il la présente, la couronne apparaît au-dessus de la boîte et sa perle s'allume selon le champ
#     "crown" de la réplique : "green" (vert : la personne croit ce qu'elle dit), "purple" (violet : elle ment),
#     null (blanc : rien à révéler). Avec un halo, des étincelles et un son.
extends Control

const CROWN_ITEM := "lily_crown"
const FONT_MEDIUM := preload("res://assets/ui/fonts/montserrat/Montserrat-Medium.ttf")
const FONT_SEMIBOLD := preload("res://assets/ui/fonts/montserrat/Montserrat-SemiBold.ttf")
const GOLD := Color(0.97, 0.84, 0.52)
# Couleur de la perle (au-dessus de 1 : la brillance du jeu peut la faire rayonner).
const PEARL_COLORS := {
	"green": Color(0.45, 1.25, 0.55),
	"purple": Color(0.9, 0.45, 1.3),
}
const SOUNDS := {
	"green": preload("res://assets/audio/sfx/crown_true.wav"),
	"purple": preload("res://assets/audio/sfx/crown_lie.wav"),
	"": preload("res://assets/audio/sfx/crown_neutral.wav"),
}
# Temps pendant lequel la couronne reste affichée, en secondes.
const HOLD_SECONDS := 2.4

# Vrai pendant que la couronne est affichée.
var playing: bool = false
# Numéro de l'apparition en cours (une nouvelle apparition annule la précédente).
var run: int = 0

@onready var center: Control = $Center
@onready var crown: TextureRect = $Center/Crown
@onready var pearl: TextureRect = $Center/Crown/Pearl
@onready var halo: TextureRect = $Center/Halo
@onready var sparkles: CPUParticles2D = $Center/Sparkles
@onready var sound: AudioStreamPlayer = $Sound
@onready var hint: HBoxContainer = $Hint


func _ready() -> void:
	center.visible = false
	_build_hint()


func _process(_delta: float) -> void:
	hint.visible = Inventory.has_item(CROWN_ITEM) and not playing


# Le joueur a-t-il la couronne ?
func can_present() -> bool:
	return Inventory.has_item(CROWN_ITEM)


# Présente la couronne : "result" vaut "green", "purple", ou "" (rien à révéler).
func present(result: String) -> void:
	run += 1
	var my_run := run
	playing = true
	center.visible = true
	var color: Color = PEARL_COLORS.get(result, Color.WHITE)

	# La couronne apparaît en montant un peu ; la perle est encore blanche.
	center.modulate.a = 0.0
	crown.position.y = -18.0
	crown.position.x = -31.0
	pearl.modulate = Color.WHITE
	halo.modulate = Color(color, 0.0)
	halo.scale = Vector2(0.3, 0.3)
	var appear := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	appear.tween_property(center, "modulate:a", 1.0, 0.2)
	appear.tween_property(crown, "position:y", -22.0, 0.3)
	await get_tree().create_timer(0.45).timeout
	if my_run != run:
		return

	# La perle s'allume, le halo grandit, les étincelles partent, le son joue.
	sound.stream = SOUNDS.get(result, SOUNDS[""])
	sound.play()
	var strength := 0.85 if result != "" else 0.3
	var glow := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	glow.tween_property(pearl, "modulate", color, 0.35)
	glow.tween_property(halo, "modulate:a", strength, 0.35)
	glow.tween_property(halo, "scale", Vector2.ONE, 0.5)
	if result != "":
		sparkles.color = Color(color, 1.0).clamp()
		sparkles.restart()
	if result == "purple":
		# Le mensonge : la couronne tremble un peu.
		var shake := create_tween()
		for i in 8:
			shake.tween_property(crown, "position:x", -31.0 + (1.0 if i % 2 == 0 else -1.0), 0.05)
		shake.tween_property(crown, "position:x", -31.0, 0.05)
	elif result == "green":
		# La vérité : le halo respire doucement.
		var breathe := create_tween().set_loops(3)
		breathe.tween_property(halo, "scale", Vector2(1.12, 1.12), 0.35).set_delay(0.5)
		breathe.tween_property(halo, "scale", Vector2.ONE, 0.35)

	await get_tree().create_timer(HOLD_SECONDS).timeout
	if my_run != run:
		return
	hide_reveal()


# Range la couronne (en fondu), par exemple quand on passe à la réplique suivante.
func hide_reveal() -> void:
	if not playing:
		return
	run += 1
	playing = false
	var away := create_tween()
	away.tween_property(center, "modulate:a", 0.0, 0.25)
	await away.finished
	if not playing:
		center.visible = false


# « C › Present the crown » : la touche, une flèche dorée, le texte.
func _build_hint() -> void:
	var chip := PanelContainer.new()
	chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var chip_style := StyleBoxFlat.new()
	chip_style.bg_color = Color(0.95, 0.93, 0.88)
	chip_style.set_corner_radius_all(2)
	chip_style.content_margin_left = 2
	chip_style.content_margin_right = 2
	chip.add_theme_stylebox_override("panel", chip_style)
	chip.add_child(_make_label(Keys.letter("present_crown"), FONT_SEMIBOLD, 5, Color(0.15, 0.17, 0.22)))
	hint.add_child(chip)
	hint.add_child(_make_label("›", FONT_SEMIBOLD, 7, GOLD))
	hint.add_child(_make_label(Progress.ui_texts.get("prompt_crown", ""), FONT_MEDIUM, 6, Color(0.85, 0.84, 0.8)))


func _make_label(text: String, font: Font, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return label
