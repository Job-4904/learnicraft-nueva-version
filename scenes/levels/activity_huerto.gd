extends Node2D
class_name ActivityHuerto

@export_category("Configuración")
@export var id_grupo_actividad: String = "actividad_01"
@export var entrance_name: String = "HuertoActivity"

@export_category("Interacción del NPC")
@export var boton_interaccion: Button

var jugador_target_marker: Marker2D = null
var npc_target_marker: Marker2D = null
var camera_limit_zone: ReferenceRect = null
var jugador_exit_marker: Marker2D = null
var jugador_actual: Node2D = null 
var npc_padre: CharacterBody2D = null

func _ready() -> void:
	npc_padre = get_parent() as CharacterBody2D
	
	# Este se adueña de "actividad_01" asegurando que la UI y el DialogSystem lo encuentren a él
	Engine.set_meta(id_grupo_actividad, self)
	
	# Conexión directa del botón de la UI
	if boton_interaccion:
		boton_interaccion.pressed.connect(_on_boton_interaccion_pressed)
		
	call_deferred("_buscar_referencias_en_mundo")

func _buscar_referencias_en_mundo() -> void:
	var nodos_zona = get_tree().get_nodes_in_group(id_grupo_actividad)
	if nodos_zona.size() > 0:
		var contenedor_zona = nodos_zona[0] as Node2D
		if contenedor_zona:
			jugador_target_marker = contenedor_zona.get_node_or_null("MarkerJugador") as Marker2D
			npc_target_marker = contenedor_zona.get_node_or_null("MarkerNpc") as Marker2D
			camera_limit_zone = contenedor_zona.get_node_or_null("CamLimits") as ReferenceRect
			jugador_exit_marker = contenedor_zona.get_node_or_null("MarkerSalidaHuerto") as Marker2D

func _on_boton_interaccion_pressed() -> void:
	_procesar_inicio_interaccion()

func _procesar_inicio_interaccion() -> void:
	var jugadores = get_tree().get_nodes_in_group("player")
	if jugadores.size() > 0:
		var player = jugadores[0] as Node2D
		ejecutar_transicion_actividad(player)

## TRANSICIÓN DE ENTRADA
func ejecutar_transicion_actividad(player: Node2D) -> void:
	if SceneManager.is_transitioning: return
	
	jugador_actual = player
	SceneManager.last_scene_name = entrance_name
	
	if npc_padre and npc_padre.has_method("congelar_npc_mirando_hacia"):
		npc_padre.congelar_npc_mirando_hacia("")
	
	SceneManager.play_fade_out()
	await SceneManager.transition_finished
	
	var game_screen_ref = get_tree().current_scene.get_node_or_null("GameScreen")
	if game_screen_ref and "visible" in game_screen_ref:
		game_screen_ref.visible = false

	if jugador_target_marker:
		player.global_position = jugador_target_marker.global_position
	if "movimiento_bloqueado" in player:
		player.movimiento_bloqueado = true
	if player.has_method("forzar_direccion_mirada"):
		player.forzar_direccion_mirada("north")
	
	if npc_padre and npc_target_marker:
		npc_padre.global_position = npc_target_marker.global_position
		if npc_padre.has_method("congelar_npc_mirando_hacia"):
			npc_padre.congelar_npc_mirando_hacia("up")
	
	if player.has_node("FollowCam") and camera_limit_zone:
		var cam = player.get_node("FollowCam")
		if "custom_limit_zone" in cam:
			cam.custom_limit_zone = camera_limit_zone 
			await get_tree().process_frame
			cam.actualizar_limites()
	
	SceneManager.play_fade_in()
	_comenzar_tutorial_guiado()

func _comenzar_tutorial_guiado() -> void:
	iniciar_mision_huerto_npc()

## TRANSICIÓN DE SALIDA
func finalizar_actividad_y_salir() -> void:
	if SceneManager.is_transitioning or not jugador_actual: return
	if not jugador_exit_marker: return
		
	SceneManager.play_fade_out()
	await SceneManager.transition_finished
	
	var game_screen_ref = get_tree().current_scene.get_node_or_null("GameScreen")
	if game_screen_ref and "visible" in game_screen_ref:
		game_screen_ref.visible = true

	if "movimiento_bloqueado" in jugador_actual:
		jugador_actual.movimiento_bloqueado = false
	jugador_actual.global_position = jugador_exit_marker.global_position
	
	if jugador_actual.has_node("FollowCam"):
		var cam = jugador_actual.get_node("FollowCam")
		if "custom_limit_zone" in cam:
			cam.custom_limit_zone = null 
			await get_tree().process_frame
			cam.actualizar_limites()
			
	if npc_padre:
		if npc_padre.has_method("restaurar_npc_a_posicion_inicial"):
			npc_padre.restaurar_npc_a_posicion_inicial()
		
	if Engine.has_meta("componente_logica_huerto"):
		Engine.get_meta("componente_logica_huerto").ocultar_interfaz_huerto()
		
	SceneManager.play_fade_in()

func iniciar_mision_huerto_npc() -> void:
	if Engine.has_meta("componente_logica_huerto"):
		Engine.get_meta("componente_logica_huerto").iniciar_mision_huerto_npc()

func procesar_lote_de_instrucciones(cola: Array[Dictionary]) -> void:
	if Engine.has_meta("componente_logica_huerto"):
		Engine.get_meta("componente_logica_huerto").procesar_lote_de_instrucciones(cola)
	
	# 📍 SOLUCIÓN AL BUG DE LA LISTA: Vaciamos por completo el Array de la cola tras ejecutar las acciones
	cola.clear()
