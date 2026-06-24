@tool
class_name ProgrammableDevice extends Node2D

const CODE_PANEL_SCENE = preload("res://GUI/code_panel/code_panel.tscn")

@export_category("Configuración Base")
@export var device_name: String = ""
@export var texture: Texture2D : set = _set_texture

@export_category("Referencias de Interfaz y Botones")
@export var boton_interaccion: Button

@export_category("Referencias de Diálogo")
@export var dialogo_interaccion: DialogGuideInteraction
@export var nodo_texto_guia: DialogGuideText
@export var nodo_texto_error: DialogGuideText

@onready var interactable_component: InteractableComponent = $InteractableComponent
@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = get_node_or_null("AnimationPlayer")

var in_range: bool = false
var is_panel_open: bool = false
var is_resolved: bool = false 

var active_panel: Node = null
var game_screen_ref: Node = null
var jugador_ref: Node2D = null 

var expected_code_solution: String = ""
var codigo_guardado: String = ""

# 🌟 UBICACIÓN GLOBAL CORRECTA PARA EVITAR ERRORES DE PARSEO
var lineas_bloques_guardadas: Array = [] 

# 🛡️ FLAG DE CONTROL: Evita que el tutorial explicativo se repita en bucle si reabren el panel
var tutorial_visto: bool = false

func _ready() -> void:
	if Engine.is_editor_hint(): return
	
	if interactable_component:
		interactable_component.interactable_activated.connect(_on_interactable_activated)
		interactable_component.interactable_deactivated.connect(_on_interactable_deactivated)
	
	if boton_interaccion:
		if boton_interaccion.pressed.is_connected(_on_boton_interaccion_pressed):
			boton_interaccion.pressed.disconnect(_on_boton_interaccion_pressed)
		boton_interaccion.pressed.connect(_on_boton_interaccion_pressed)
		boton_interaccion.disabled = false
		
	_inicializar_dispositivo()
	
	if is_resolved and animation_player:
		animation_player.play("activado")

func _inicializar_dispositivo() -> void:
	pass

func evaluar_codigo_en_tiempo_real(_codigo_pantalla: String) -> void:
	pass

func _on_interactable_activated() -> void:
	in_range = true

func _on_interactable_deactivated() -> void:
	in_range = false
	if is_panel_open:
		close_device_interface()

func _on_boton_interaccion_pressed() -> void:
	if in_range and not is_panel_open:
		open_device_interface()

func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint(): return
	if in_range:
		if event.is_action_pressed("show_dialogue"): 
			if not is_panel_open:
				open_device_interface()

func open_device_interface() -> void:
	is_panel_open = true
	
	var jugadores = get_tree().get_nodes_in_group("player")
	if jugadores.size() > 0:
		jugador_ref = jugadores[0] as Node2D
		if jugador_ref and "movimiento_bloqueado" in jugador_ref:
			jugador_ref.movimiento_bloqueado = true
	
	game_screen_ref = get_tree().current_scene.get_node_or_null("GameScreen")
	if game_screen_ref and "visible" in game_screen_ref:
		game_screen_ref.visible = false
	
	active_panel = CODE_PANEL_SCENE.instantiate()
	get_tree().current_scene.add_child(active_panel)
	
	var editor_ui = active_panel.get_node_or_null("CodeEditorUI")
	if editor_ui:
		editor_ui.dispositivo_activo_ref = self
		editor_ui.solicitud_cierre.connect(close_device_interface)
		editor_ui.codigo_enviado.connect(_on_codigo_recibido_para_validar)
		
		if "boton_salida" in editor_ui and is_instance_valid(editor_ui.boton_salida):
			var acceso_directo = Shortcut.new()
			var evento_accion = InputEventAction.new()
			evento_accion.action = "show_dialogue"
			acceso_directo.events.append(evento_accion)
			editor_ui.boton_salida.shortcut = acceso_directo
			editor_ui.boton_salida.shortcut_in_tooltip = false
			
		if lineas_bloques_guardadas.size() > 0:
			editor_ui.cargar_codigo_desde_memoria(lineas_bloques_guardadas)
	
	# 🛠️ MODIFICACIÓN DINÁMICA DE MARGENES DEL DIÁLOGO (Ajuste a 0)
	if is_inside_tree() and get_tree().root.has_node("DialogGuideSystem"):
		var system = get_tree().root.get_node("DialogGuideSystem")
		var margin_container = system.get_node_or_null("DialogUI/MarginContainer")
		if margin_container and margin_container is MarginContainer:
			margin_container.add_theme_constant_override("margin_right", 0)
	
	# 🌟 MODIFICACIÓN DE SEGURIDAD Y CONTROL SÍNCRONO DEL DIÁLOGO
	var tutorial_iniciado: bool = false
	if not is_resolved and not tutorial_visto:
		tutorial_visto = true
		tutorial_iniciado = true
		var nombre_dispositivo_legible = device_name if device_name != "" else "Dispositivo"
		DeviceTutorialManager.iniciar_tutorial_dispositivo(get_tree(), nombre_dispositivo_legible, self)
		
		# Conectamos de forma segura al cierre del diálogo usando señales del Autoload
		if is_inside_tree() and get_tree().root.has_node("DialogGuideSystem"):
			var system = get_tree().root.get_node("DialogGuideSystem")
			if system.has_signal("dialog_finished"):
				if system.dialog_finished.is_connected(_on_tutorial_dialog_terminado):
					system.dialog_finished.disconnect(_on_tutorial_dialog_terminado)
				system.dialog_finished.connect(_on_tutorial_dialog_terminado)
			elif system.has_signal("finished"):
				if system.finished.is_connected(_on_tutorial_dialog_terminado):
					system.finished.disconnect(_on_tutorial_dialog_terminado)
				system.finished.connect(_on_tutorial_dialog_terminado)
	
	get_tree().paused = false
	
	# Si NO se inició un tutorial en este frame, se ejecuta el análisis en tiempo real inmediatamente
	if editor_ui and not tutorial_iniciado and not MisionManager.tutorial_bloqueo_activo:
		editor_ui._ejecutar_analisis_tiempo_real()

# 🔄 SOLUCIÓN AL BUG: Forzamos la espera de un frame completo para que se limpie el diálogo previo
func _on_tutorial_dialog_terminado() -> void:
	await get_tree().process_frame # 🛡️ Permite al sistema de diálogos procesar el cierre y poner 'is_active = false'
	
	# Aseguramos que los márgenes se mantengan en 0 para la guía en tiempo real
	if is_inside_tree() and get_tree().root.has_node("DialogGuideSystem"):
		var system = get_tree().root.get_node("DialogGuideSystem")
		var margin_container = system.get_node_or_null("DialogUI/MarginContainer")
		if margin_container and margin_container is MarginContainer:
			margin_container.add_theme_constant_override("margin_right", 0)
			
	var editor_ui = active_panel.get_node_or_null("CodeEditorUI") if is_instance_valid(active_panel) else null
	if editor_ui and not MisionManager.tutorial_bloqueo_activo:
		editor_ui._ejecutar_analisis_tiempo_real()

func _on_codigo_recibido_para_validar(codigo_jugador: String) -> void:
	codigo_guardado = codigo_jugador
	
	var solucion_esperada = expected_code_solution.replace("\r", "").replace("\t", "  ").strip_edges()
	var codigo_limpio = codigo_jugador.replace("\r", "").replace("\t", "  ").strip_edges()
	
	solucion_esperada = _limpiar_espacios_finales_por_linea(solucion_esperada)
	codigo_limpio = _limpiar_espacios_finales_por_linea(codigo_limpio)
	
	var esp_final_clean = solucion_esperada.replace(" ", "")
	var jug_final_clean = codigo_limpio.replace(" ", "")
	
	var editor_ui = active_panel.get_node_or_null("CodeEditorUI")
	
	if jug_final_clean == esp_final_clean and esp_final_clean != "":
		if editor_ui:
			editor_ui.mostrar_mensaje_estado("Código correcto. Ejecutando Script...", false)
			await get_tree().create_timer(1.2).timeout
			
		ejecutar_simulacion_exitosa()
	else:
		if editor_ui:
			editor_ui.mostrar_mensaje_estado("Código incorrecto. No se puede ejecutar. Verifica las instrucciones del asistente.", true)

func ejecutar_simulacion_exitosa() -> void:
	if not is_resolved:
		if LevelManager:
			LevelManager.ganar_xp()
			print("🎉 [PROGRAMMABLE DEVICE]: ¡Código correcto! Se otorgó 1 punto de XP global.")

	is_resolved = true

	if animation_player:
		animation_player.play("activado")

	if is_inside_tree() and get_tree().root.has_node("DialogSystem"):
		get_tree().root.get_node("DialogSystem").hide_dialog()
	if is_inside_tree() and get_tree().root.has_node("DialogGuideSystem"):
		get_tree().root.get_node("DialogGuideSystem").hide_dialog()

	if is_instance_valid(active_panel):
		var editor_ui = active_panel.get_node_or_null("CodeEditorUI")
		var run_ui = active_panel.get_node_or_null("CodeRunUI")
		if editor_ui: editor_ui.visible = false
		if run_ui:
			run_ui.visible = true
			run_ui.solicitud_cierre.connect(close_device_interface)

		if "boton_salida" in run_ui and is_instance_valid(run_ui.boton_salida):
			var acceso_directo = Shortcut.new()
			var evento_accion = InputEventAction.new()
			evento_accion.action = "show_dialogue"
			acceso_directo.events.append(evento_accion)
			run_ui.boton_salida.shortcut = acceso_directo
			run_ui.boton_salida.shortcut_in_tooltip = false

		if run_ui.has_method("inicialucion_simulacion") or run_ui.has_method("inicializar_simulacion"):
			var metodo = "inicializar_simulacion" if run_ui.has_method("inicializar_simulacion") else "inicialucion_simulacion"
			run_ui.call(metodo, self, null)
	
func close_device_interface() -> void:
	is_panel_open = false
	
	var editor_ui = active_panel.get_node_or_null("CodeEditorUI") if is_instance_valid(active_panel) else null
	if editor_ui and editor_ui.has_method("salvar_bloques_para_memoria"):
		lineas_bloques_guardadas = editor_ui.salvar_bloques_para_memoria()
	
	if jugador_ref and is_instance_valid(jugador_ref) and "movimiento_bloqueado" in jugador_ref:
		jugador_ref.movimiento_bloqueado = false
	jugador_ref = null
	
	if is_inside_tree() and get_tree().root.has_node("DialogSystem"):
		get_tree().root.get_node("DialogSystem").hide_dialog()
		
	if is_inside_tree() and get_tree().root.has_node("DialogGuideSystem"):
		var system = get_tree().root.get_node("DialogGuideSystem")
		var margin_container = system.get_node_or_null("DialogUI/MarginContainer")
		if margin_container and margin_container is MarginContainer:
			margin_container.add_theme_constant_override("margin_right", 20)
		system.hide_dialog()
	
	if is_instance_valid(active_panel):
		var run_ui = active_panel.get_node_or_null("CodeRunUI")
		if run_ui and "simulacion_activa" in run_ui and is_instance_valid(run_ui.simulacion_activa):
			run_ui.simulacion_activa.queue_free()
			
		active_panel.queue_free()
		active_panel = null
	if is_instance_valid(game_screen_ref) and "visible" in game_screen_ref:
		game_screen_ref.visible = true
		game_screen_ref = null

func _limpiar_espacios_finales_por_linea(texto: String) -> String:
	var lineas = texto.split("\n")
	var lineas_limpias: Array[String] = []
	for linea in lineas:
		lineas_limpias.append(linea.strip_edges(false, true))
	return "\n".join(lineas_limpias)

func _set_texture(value: Texture2D) -> void:
	texture = value
	if sprite_2d: sprite_2d.texture = value
