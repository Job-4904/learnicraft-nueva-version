class_name CodeBlockUI extends Button

var word_data: CodeWordData : set = set_word_data

func _ready() -> void:
	# Ajustes cruciales para que cambie de tamaño según el largo de la palabra
	flat = false
	custom_minimum_size = Vector2(40, 40) # Tamaño mínimo cuadrado
	size_flags_horizontal = SizeFlags.SIZE_SHRINK_BEGIN
	
	# Conexiones para el asistente educativo
	focus_entered.connect(_on_focused)

func set_word_data(value: CodeWordData) -> void:
	word_data = value
	if not is_node_ready():
		await ready
		
	if word_data != null:
		text = word_data.word_text
		# Aquí puedes cambiar el color del botón según el tipo de palabra (ej: if en azul)
	else:
		text = ""

func _on_focused() -> void:
	if word_data != null:
		# Aquí llamas al panel de tu asistente robot para que explique la lógica
		# ej: AsistenteManager.mostrar_definicion(word_data.description)
		pass
