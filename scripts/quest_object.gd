# Objet de décor qui apparaît ou disparaît selon les drapeaux de la partie : par exemple le panier de pain
# sur la table de la cuisine (caché une fois qu'on l'a pris), les guirlandes sur l'arche de la fête
# (visibles une fois accrochées), l'échelle de la réserve...
# Posé par tools/build_map.py (ligne ;object= d'un plan de carte). L'image : assets/placeholders/<nom>.png.
extends StaticBody2D

# Image de l'objet (posée sur l'origine, centrée).
@export var texture: Texture2D
# Hauteur (en pixels) au-dessus du sol : ex. 10 pour un objet posé sur une table.
@export var lift: int = 0
# Taille de la collision à la base (0 x 0 = on passe à travers).
@export var solid := Vector2.ZERO
# Visible seulement si TOUS ces drapeaux sont vrais (séparés par "+", vide = toujours).
@export var show_if: String = ""
# Caché dès que ce drapeau est vrai (vide = jamais).
@export var hide_if: String = ""

@onready var sprite: Sprite2D = $Sprite2D
var shape: CollisionShape2D = null


func _ready() -> void:
	if texture != null:
		sprite.texture = texture
		sprite.offset = Vector2(-texture.get_width() / 2, -texture.get_height() - lift)
	if solid != Vector2.ZERO:
		shape = CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = solid
		shape.shape = rect
		shape.position = Vector2(0, -solid.y / 2.0)
		add_child(shape)
	Progress.flag_changed.connect(func(_name): _update())
	_update()


func _update() -> void:
	var shown: bool = Progress.flags_all(show_if) and (hide_if == "" or not Progress.get_flag(hide_if))
	visible = shown
	# Un objet caché ne bloque plus le passage.
	if shape != null:
		shape.set_deferred("disabled", not shown)
