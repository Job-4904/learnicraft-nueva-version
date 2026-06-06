extends HBoxContainer

# Esto creará un apartado en el Inspector para que arrastres tus imágenes
@export var skins: Array[Texture2D]
var current_index: int = 0

# Referencias a los nodos hijos (ASEGÚRATE de que los nombres coincidan con los tuyos)
@onready var skin_display = $TextureRect
@onready var btn_left = $BotonIzquierdo 
@onready var btn_right = $BotonDerecho

func _ready():
	# Conectamos los botones por código para no tener que hacerlo manualmente en la interfaz
	if btn_left and btn_right:
		btn_left.pressed.connect(_on_left_pressed)
		btn_right.pressed.connect(_on_right_pressed)
	
	# Mostrar la primera skin al cargar la escena
	actualizar_skin()

func _on_left_pressed():
	current_index -= 1
	# Si llegamos antes de la primera skin, volvemos a la última (efecto carrusel)
	if current_index < 0:
		current_index = skins.size() - 1 
	actualizar_skin()

func _on_right_pressed():
	current_index += 1
	# Si nos pasamos de la última skin, volvemos a la primera
	if current_index >= skins.size():
		current_index = 0 
	actualizar_skin()
	
func actualizar_skin():
	if skins.size() > 0:
		skin_display.texture = skins[current_index]
		# Guardamos EL NÚMERO (0, 1, 2...) en el GameManager
		GameManager.skin_index = current_index
