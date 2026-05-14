extends CanvasLayer

signal shown
signal hidden

# Referencias a tu nueva estructura de nodos
@onready var tab_container: TabContainer = $Control/TabContainer
@onready var button_save: Button = $Control/TabContainer/System/VBoxContainer/ButtonSave
@onready var button_load: Button = $Control/TabContainer/System/VBoxContainer/ButtonLoad
@onready var button_quit: Button = $Control/TabContainer/System/VBoxContainer/ButtonQuit
@onready var item_description: Label = $Control/TabContainer/Inventory/ItemDescription

var menu_abierto : bool = false

func _ready() -> void:
	hide_menu() # Usamos tu nombre de función original
	# Conexiones de los nuevos botones
	button_save.pressed.connect( _on_save_pressed )
	button_load.pressed.connect( _on_load_pressed )
	button_quit.pressed.connect( _on_quit_pressed )

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if menu_abierto == false:
			# Si hay un diálogo, no permitimos abrir el menú (evita solapamiento)
			if DialogSystem.is_active:
				return
			show_menu()
		else:
			hide_menu()
		get_viewport().set_input_as_handled()

# res://GUI/save_menu.gd

# res://GUI/save_menu.gd

func show_menu() -> void:
	visible = true
	menu_abierto = true
	tab_container.current_tab = 0 
	
	# Detectamos si el entorno actual es un interior protegido
	var es_interior = get_tree().current_scene.is_in_group("interiores")
	
	if es_interior:
		# BLOQUEO DE GUARDADO: Protege la posición exterior
		button_save.disabled = true
		button_save.text = "No puedes guardar en un interior"
		
		# BLOQUEO DE CARGA: Evita desajustes de posición dentro del interior
		button_load.disabled = true
		button_load.text = "Carga no disponible"
		
		# Cambiamos el foco al botón de salir (Quit) o al de cerrar para que sea usable
		button_quit.grab_focus()
	else:
		# Restauramos la funcionalidad completa en el mundo exterior
		button_save.disabled = false
		button_save.text = "Guardar Partida"
		
		button_load.disabled = false
		button_load.text = "Cargar Partida"
		
		button_save.grab_focus()
	
	shown.emit()

func hide_menu() -> void:
	visible = false
	menu_abierto = false
	hidden.emit()

func _on_save_pressed() -> void:
	SaveManager.save_game()
	hide_menu()

func _on_load_pressed() -> void:
	# En el video se sugiere verificar que el menú esté activo para cargar
	if menu_abierto == false:
		return
	SaveManager.load_game()
	hide_menu()

func _on_quit_pressed() -> void:
	get_tree().quit()

func update_item_description( new_text : String ) -> void:
	item_description.text = new_text

func change_tab( _i : int = 1 ) -> void:
	# Función para cambiar pestañas con botones laterales (LB/RB)
	tab_container.current_tab = wrapi(
		tab_container.current_tab + _i,
		0,
		tab_container.get_tab_count()
	)
	tab_container.get_tab_bar().grab_focus()
