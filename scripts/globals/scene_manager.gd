extends CanvasLayer

@onready var animation: AnimationPlayer = $CanvasLayer/TransitionAnimation

var player: CharacterBody2D 
var last_scene_name: String = ""
var is_transitioning: bool = false

@warning_ignore("unused_parameter")
func change_scene(from, to_scene_path: String, spawn_point_tag: String = ""):
	# 1. VALIDACIÓN DE TIPO Y CAPTURA DE ESCENA
	# Si 'from' llega como String (desde el SaveManager), usamos la escena actual del árbol.
	var actual_node = from
	if from is String:
		actual_node = get_tree().current_scene
	
	# 2. CAPTURA CRÍTICA DEL JUGADOR
	# Intentamos obtener la referencia del jugador para que persista entre escenas.
	if actual_node and actual_node.has_method("get") and actual_node.get("player"):
		self.player = actual_node.player
	elif actual_node:
		# CORRECCIÓN: Uso de get_node_or_null para evitar errores de sintaxis
		self.player = actual_node.get_node_or_null("Player")
	
	# Si el jugador no aparece en la escena, lo buscamos en el Singleton global
	if self.player == null:
		self.player = PlayerManager.player

	if self.player:
		# SEPARACIÓN: Lo extraemos del árbol para que no se elimine al cambiar la escena
		if self.player.get_parent():
			self.player.get_parent().remove_child(self.player)

	# 3. TRANSICIÓN VISUAL
	animation.play("transition_out")
	await animation.animation_finished
	
	# Guardamos el nombre de la escena previa para lógica de spawn si es necesario
	if actual_node:
		last_scene_name = actual_node.name.to_lower()
	
	# 4. CAMBIO DE ESCENA
	get_tree().call_deferred("change_scene_to_file", to_scene_path)
	
	# Esperamos un frame para que la nueva escena se monte y podamos reinyectar al jugador
	await get_tree().process_frame
	
	animation.play("transition_in")
	
	await animation.animation_finished
	
	# PARCHE DE SEGURIDAD: Esperamos el tiempo que definiste para reactivar teclas
	await get_tree().create_timer(1.5).timeout
	
	is_transitioning = false # Aquí es donde el jugador recupera el control
