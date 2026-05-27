@tool
class_name ProgrammableDevice extends Node2D

# RUTAS FIJAS EN EL SISTEMA DE ARCHIVOS
const CODE_PANEL_SCENE = preload("res://GUI/code_panel/code_panel.tscn")
const BALLOON_SCENE = preload("res://dialogue/game_dialogue_balloon.tscn")

@export var device_data: DeviceData : set = _set_device_data

@onready var interactable_component: InteractableComponent = $InteractableComponent
@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var interactable_label_component: Control = $InteractableLabelComponent

var in_range: bool = false
var is_panel_open: bool = false

# Punteros dinámicos para controlar las instancias vivas en pantalla
var active_panel: Node = null
var active_balloon: Node = null
var game_screen_ref: Node = null

func _ready() -> void:
	_update_texture()
	if Engine.is_editor_hint(): return
	
	interactable_label_component.hide()
	
	# Conexiones limpias a tus componentes locales de rango
	interactable_component.interactable_activated.connect(_on_interactable_activated)
	interactable_component.interactable_deactivated.connect(_on_interactable_deactivated)

func _on_interactable_activated() -> void:
	if not is_panel_open:
		interactable_label_component.show()
	in_range = true

func _on_interactable_deactivated() -> void:
	interactable_label_component.hide()
	in_range = false
	# Si el jugador se aleja corriendo, le cerramos todo de inmediato
	if is_panel_open:
		close_device_interface()

func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint(): return
	
	if in_range:
		if event.is_action_pressed("show_dialogue"): # Tecla "E"
			if not is_panel_open:
				open_device_interface()
			else:
				close_device_interface()

func open_device_interface() -> void:
	interactable_label_component.hide()
	is_panel_open = true
	
	# 1. Buscamos y ocultamos el GameScreen del mapa para evitar choques visuales
	game_screen_ref = get_tree().current_scene.get_node_or_null("GameScreen")
	if game_screen_ref and "visible" in game_screen_ref:
		game_screen_ref.visible = false
	
	# 2. Instanciamos dinámicamente tu panel de código desde la ruta
	active_panel = CODE_PANEL_SCENE.instantiate()
	get_tree().root.add_child(active_panel)
	
	# 3. Instanciamos el asistente/diálogo si el recurso tiene uno asignado
	if device_data and device_data.dialogue_resource != null:
		active_balloon = BALLOON_SCENE.instantiate()
		get_tree().root.add_child(active_balloon)
		active_balloon.start(device_data.dialogue_resource, device_data.dialogue_start_command)

func close_device_interface() -> void:
	is_panel_open = false
	
	# 1. Borramos el panel de código de la pantalla por completo
	if is_instance_valid(active_panel):
		active_panel.queue_free()
		active_panel = null
		
	# 2. Borramos el globo de diálogo del asistente al mismo tiempo
	if is_instance_valid(active_balloon):
		active_balloon.queue_free()
		active_balloon = null
		
	# 3. Devolvemos la visibilidad al GameScreen (HUD, inventario, exp...)
	if is_instance_valid(game_screen_ref) and "visible" in game_screen_ref:
		game_screen_ref.visible = true
		game_screen_ref = null
		
	# Si el jugador sigue parado en el rango del objeto, reaparece el cartel de "Presiona E"
	if in_range:
		interactable_label_component.show()

func _set_device_data(value: DeviceData) -> void:
	device_data = value
	_update_texture()

func _update_texture() -> void:
	if device_data and sprite_2d:
		sprite_2d.texture = device_data.texture
