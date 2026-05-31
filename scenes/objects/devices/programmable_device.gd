@tool
class_name ProgrammableDevice extends Node2D

const CODE_PANEL_SCENE = preload("res://GUI/code_panel/code_panel.tscn")
const BALLOON_SCENE = preload("res://dialogue/game_dialogue_balloon.tscn")

@export var device_data: DeviceData : set = _set_device_data

@onready var interactable_component: InteractableComponent = $InteractableComponent
@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var interactable_label_component: Control = $InteractableLabelComponent

# Nueva referencia para tu AnimationPlayer local para simular el funcionamiento
@onready var animation_player: AnimationPlayer = $AnimationPlayer

var in_range: bool = false
var is_panel_open: bool = false
var is_resolved: bool = false # Evita que se vuelva a activar si ya se resolvió

var active_panel: Node = null
var active_balloon: Node = null
var game_screen_ref: Node = null

func _ready() -> void:
	_update_texture()
	if Engine.is_editor_hint(): return
	
	interactable_label_component.hide()
	interactable_component.interactable_activated.connect(_on_interactable_activated)
	interactable_component.interactable_deactivated.connect(_on_interactable_deactivated)

func _on_interactable_activated() -> void:
	if not is_panel_open and not is_resolved:
		interactable_label_component.show()
	in_range = true

func _on_interactable_deactivated() -> void:
	interactable_label_component.hide()
	in_range = false
	if is_panel_open:
		# Si se aleja, procesamos lo que tenga escrito como intento de validación automática
		if active_panel and active_panel.has_method("enviar_codigo_a_dispositivo"):
			active_panel.enviar_codigo_a_dispositivo()
		close_device_interface()

func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint(): return
	
	if in_range and not is_resolved:
		if event.is_action_pressed("show_dialogue"): # Tecla "E"
			if not is_panel_open:
				open_device_interface()
			else:
				# Al presionar E para cerrar, validamos el código automáticamente
				if active_panel and active_panel.has_method("enviar_codigo_a_dispositivo"):
					active_panel.enviar_codigo_a_dispositivo()
				close_device_interface()

func open_device_interface() -> void:
	interactable_label_component.hide()
	is_panel_open = true
	
	game_screen_ref = get_tree().current_scene.get_node_or_null("GameScreen")
	if game_screen_ref and "visible" in game_screen_ref:
		game_screen_ref.visible = false
	
	active_panel = CODE_PANEL_SCENE.instantiate()
	get_tree().root.add_child(active_panel)
	
	# CONEXIÓN MAESTRA: Nos conectamos a la señal de validación del panel instanciado
	if active_panel.has_signal("codigo_enviado"):
		active_panel.codigo_enviado.connect(_on_codigo_recibido_para_validar)
	
	if device_data and device_data.dialogue_resource != null:
		active_balloon = BALLOON_SCENE.instantiate()
		get_tree().root.add_child(active_balloon)
		active_balloon.start(device_data.dialogue_resource, device_data.dialogue_start_command)

func _on_codigo_recibido_para_validar(codigo_jugador: String) -> void:
	if not device_data: return
	
	# Eliminamos espacios en blanco de la solución por si acaso
	var solucion_esperada = device_data.expected_code_solution.strip_edges().replace(" ", "")
	
	print("[VALIDACIÓN] Comparando: '" , codigo_jugador, "' contra Solución: '", solucion_esperada, "'")
	
	if codigo_jugador == solucion_esperada and solucion_esperada != "":
		print("[VALIDACIÓN] ¡CÓDIGO CORRECTO! Iniciando ejecución simulada...")
		ejecutar_simulacion_exitosa()
	else:
		print("[VALIDACIÓN] Código incorrecto. Inténtalo de nuevo.")

func ejecutar_simulacion_exitosa() -> void:
	is_resolved = true
	
	# Ejecutamos la animación en el objeto real (Ej: el reloj empieza a girar, la pantalla brilla)
	if animation_player and animation_player.has_animation("funcionando"):
		animation_player.play("funcionando")
	else:
		# Alternativa visual si no tienes animación configurada todavía: modulamos en verde
		var tween = create_tween()
		tween.tween_property(sprite_2d, "modulate", Color(0.3, 1.0, 0.3), 0.5)
		
	# Aquí puedes añadir código para abrir una puerta, dar puntos de experiencia, etc.

func close_device_interface() -> void:
	is_panel_open = false
	
	if is_instance_valid(active_panel):
		active_panel.queue_free()
		active_panel = null
		
	if is_instance_valid(active_balloon):
		active_balloon.queue_free()
		active_balloon = null
		
	if is_instance_valid(game_screen_ref) and "visible" in game_screen_ref:
		game_screen_ref.visible = true
		game_screen_ref = null
		
	if in_range and not is_resolved:
		interactable_label_component.show()

func _set_device_data(value: DeviceData) -> void:
	device_data = value
	_update_texture()

func _update_texture() -> void:
	if device_data and sprite_2d:
		sprite_2d.texture = device_data.texture
