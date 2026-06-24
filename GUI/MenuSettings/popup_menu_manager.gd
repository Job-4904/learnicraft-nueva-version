extends MarginContainer

# Pantallas/Contenedores principales
@export var menu_screen: Control         # Asegúrate de arrastrar el nodo 'menu' aquí
@export var help_menu_screen: Control    # Asegúrate de arrastrar el nodo 'helpMenu' aquí
@export var setting_menu_screen: Control # Asegúrate de arrastrar el nodo 'settingMenu' aquí

# Botones de apertura de submenús
@export var open_menu_button: Button
@export var open_help_button: Button
@export var open_settings_button: Button
@export var open_quit_button: Button

# Botones de cierre de submenús
@export var close_menu_button: Button    
@export var close_help_button: Button    
@export var close_settings_button: Button

var in_menu_buttons: Array
var close_menu_buttons: Array
var toggle_popupmenu_buttons: Array

func _ready():
	print("====== [TELEMETRÍA UI] Iniciando Inicialización de Nodos ======")
	
	# Verificación de asignación en el Inspector
	_verificar_referencia_export("menu_screen", menu_screen)
	_verificar_referencia_export("help_menu_screen", help_menu_screen)
	_verificar_referencia_export("setting_menu_screen", setting_menu_screen)
	_verificar_referencia_export("open_menu_button", open_menu_button)
	_verificar_referencia_export("close_menu_button", close_menu_button)
	
	in_menu_buttons = [open_help_button, open_settings_button, open_quit_button]
	toggle_popupmenu_buttons = [open_menu_button, close_menu_button]
	close_menu_buttons = [close_settings_button, close_help_button]
	
	print("====== [TELEMETRÍA UI] Inicialización Completada con Éxito ======\n")

func _verificar_referencia_export(nombre: String, nodo: Node):
	if nodo == null:
		print("❌ [ALERTA INSPECTOR]: El nodo '" + nombre + "' es NULL. No se ha arrastrado en el Inspector.")
	else:
		print("✅ [OK INSPECTOR]: '" + nombre + "' asignado correctamente al nodo: " + str(nodo.name))

func _process(_delta):
	update_button_scale()

func update_button_scale():
	for button in in_menu_buttons:
		if button: button_hov(button, 1.3, 0.2)
	for button in toggle_popupmenu_buttons:
		if button: button_hov(button, 1.8, 0.3)
	for button in close_menu_buttons:
		if button: button_hov(button, 1.5, 0.2)

func button_hov(button: Button, tween_amt: float, duration: float):
	button.pivot_offset = button.size / 2
	if button.is_hovered():
		tween(button, "scale", Vector2.ONE * tween_amt, duration)
	else:
		tween(button, "scale", Vector2.ONE, duration)

func tween(button: Button, property: String, amount: Vector2, duration: float):
	@warning_ignore("shadowed_variable")
	var tween = create_tween()
	tween.tween_property(button, property, amount, duration)

func toggle_visibility(object: Control):
	if not object:
		print("🚨 [CRÍTICO]: Intentando alternar visibilidad de un objeto vacío (NULL).")
		return
		
	var anim = $AnimationPlayer
	if not anim:
		print("🚨 [CRÍTICO]: No se encontró el nodo AnimationPlayer.")
		return

	# Identificamos el estado actual
	var estado_visible_nativo: bool = object.visible
	var animation_type: String = "close_" if estado_visible_nativo else "open_"
	var animation_name: String = animation_type + str(object.name)
	
	print("--- [PROCESANDO ANIMACIÓN] ---")
	print("-> Nodo objetivo: ", object.name)
	print("-> ¿Es visible actualmente en el árbol?: ", estado_visible_nativo)
	print("-> Nombre de animación construido: '", animation_name, "'")
	
	if anim.has_animation(animation_name):
		# ARQUITECTURA PRE-ANIMACIÓN: 
		# Si vamos a abrir el menú, lo hacemos visible INMEDIATAMENTE antes de que corra la animación
		if animation_type == "open_":
			object.visible = true
			print("👁️ [SISTEMA]: Forzando .visible = true en '", object.name, "' antes de abrir.")
			
		print("🎬 [REPRODUCIENDO]: Ejecutando animación '", animation_name, "' ahora mismo.")
		anim.play(animation_name)
		
		# ARQUITECTURA POST-ANIMACIÓN VIA SCRIPT:
		# Desconectamos conexiones viejas para que no se acumulen
		if anim.animation_finished.is_connected(_on_animation_finished):
			anim.animation_finished.disconnect(_on_animation_finished)
			
		# Conectamos la señal para que actúe justo cuando la animación termine de reproducirse
		anim.animation_finished.connect(_on_animation_finished.bind(object, animation_type))
	else:
		print("❌ [ERROR DE ANIMACIÓN]: El AnimationPlayer NO contiene la animación '", animation_name, "'.")
	print("--------------------------------\n")

# Esta función se ejecutará SOLAMENTE cuando el AnimationPlayer termine por completo
func _on_animation_finished(anim_name: String, object: Control, animation_type: String):
	print("🏁 [ANIMACIÓN FINALIZADA]: Terminó de correr '", anim_name, "'")
	
	# Si la animación que acaba de terminar era de cierre, ahora sí apagamos la visibilidad lógica
	if animation_type == "close_":
		object.visible = false
		print("🚫 [SISTEMA]: Ocultando de forma lógica (.visible = false) el nodo '", object.name, "'")

# --- Conexiones de Señales (Signals) con Trazas de Eventos ---

func _on_toggle_menu_button_pressed():
	print("👉 [EVENTO CLIC]: Se presionó el botón del Menú Principal (_on_toggle_menu_button_pressed).")
	toggle_visibility(menu_screen)

func _on_toggle_help_menu_button_pressed():
	print("👉 [EVENTO CLIC]: Se presionó el botón de Ayuda (_on_toggle_help_menu_button_pressed).")
	toggle_visibility(help_menu_screen)

func _on_toggle_setting_menu_button_pressed():
	print("👉 [EVENTO CLIC]: Se presionó el botón de Configuración (_on_toggle_setting_menu_button_pressed).")
	toggle_visibility(setting_menu_screen)

func _on_quit_button_pressed():
	print("👉 [EVENTO CLIC]: Se presionó el botón de Salir del Juego.")
	get_tree().quit()
