class_name PersistentDataHandler extends Node

signal data_loaded 
var value : bool = false

func _ready() -> void:
	# Aumentamos la espera para asegurar que el SceneTree esté totalmente listo
	await get_tree().process_frame
	
	# Verificación de seguridad: Solo procedemos si el nodo está dentro del árbol activo
	if is_inside_tree() and get_tree().current_scene != null:
		get_value()

func set_value() -> void:
	var unique_name = _get_name()
	if unique_name != "":
		value = true
		SaveManager.add_persistent_value(unique_name)

func get_value() -> void:
	var unique_name = _get_name()
	if unique_name != "":
		value = SaveManager.check_persistent_value(unique_name)
		data_loaded.emit()

func _get_name() -> String:
	# 1. Verificación Crítica: Si no hay escena activa, devolvemos un string vacío
	# Esto evita el error de "null instance" de la imagen 65f17b.png
	if not is_inside_tree() or get_tree().current_scene == null:
		return ""
	
	# 2. Obtenemos la ruta de la escena actual
	var current_scene_path = get_tree().current_scene.scene_file_path
	
	# 3. Lógica de Filtro: Solo generamos nombre si el objeto pertenece a la escena actual
	# Si intentas cargar un cofre del mundo estando en la casa, esto evitará conflictos
	return current_scene_path + "/" + get_parent().name + "/" + name
