extends HBoxContainer

# MODIFICADO: Ahora maneja tus nuevos recursos modulares en lugar de solo texturas sueltas
@export var skins: Array[SkinResource]
var current_index: int = 0

# Referencias a los nodos hijos
@onready var sprite_2d: Sprite2D = $SkinPreview/Sprite2D
@onready var anim_player: AnimationPlayer = $SkinPreview/AnimationPlayer
@onready var btn_left = $BotonIzquierdo 
@onready var btn_right = $BotonDerecho

func _ready():
	if btn_left and btn_right:
		if not btn_left.pressed.is_connected(_on_left_pressed):
			btn_left.pressed.connect(_on_left_pressed)
		if not btn_right.pressed.is_connected(_on_right_pressed):
			btn_right.pressed.connect(_on_right_pressed)
	
	actualizar_skin()

func _on_left_pressed():
	if skins.size() == 0: return
	current_index -= 1
	if current_index < 0:
		current_index = skins.size() - 1 
	actualizar_skin()

func _on_right_pressed():
	if skins.size() == 0: return
	current_index += 1
	if current_index >= skins.size():
		current_index = 0 
	actualizar_skin()
	
func actualizar_skin():
	var skin_actual: SkinResource = skins[current_index]
	
	if skin_actual and skin_actual.sprite_sheet:
		sprite_2d.texture = skin_actual.sprite_sheet
		if anim_player.has_animation("player/idle_south"):
			anim_player.play("player/idle_south")
			
	# === CRUCIAL: AGREGA ESTA LÍNEA AQUÍ ===
	# Guarda la skin actual en el GameManager global para que todo el proyecto sepa cuál elegiste
	GameManager.skin_index = current_index
