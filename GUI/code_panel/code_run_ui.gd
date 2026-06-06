extends Control

signal solicitud_cierre()
signal entrada_recibida(texto_ingresado: String)

@onready var line_edit_input: LineEdit = %LineEdit
@onready var teclado_virtual: Control = %Keypad
@onready var terminal_historial: RichTextLabel = $MarginContainer/VBoxContainer/HBoxContainer/VBoxContainer/PanelInferior

@export var boton_salida: Button

var dispositivo_objetivo: ProgrammableDevice = null
var respuestas_jugador: Array = []
var indice_pregunta_actual: int = 0
var preguntas_inputs: Array[String] = []
var es_mayuscula: bool = false

var simulacion_activa: Node = null

# Propiedad virtual para evitar el error de 'text' y redirigir al historial
var text: String:
	get:
		return terminal_historial.text if terminal_historial else ""
	set(value):
		if terminal_historial:
			terminal_historial.text = value

func _ready() -> void:
	if teclado_virtual and teclado_virtual.has_signal("tecla_pulsada"):
		teclado_virtual.tecla_pulsada.connect(_on_teclado_virtual_pulsado)
		
	if terminal_historial:
		terminal_historial.text = ""
		terminal_historial.bbcode_enabled = true
		terminal_historial.scroll_following = true
		
	if line_edit_input:
		line_edit_input.text = ""
		line_edit_input.focus_mode = Control.FOCUS_NONE
		line_edit_input.mouse_filter = Control.MOUSE_FILTER_IGNORE
		
	if boton_salida:
		boton_salida.pressed.connect(_on_boton_salida_pressed)

func _on_boton_salida_pressed() -> void:
	if is_instance_valid(simulacion_activa):
		simulacion_activa.queue_free()
	solicitud_cierre.emit()

func escribir_linea_terminal(texto_con_tags: String, animar: bool = true, velocidad_personalizada: float = 0.06) -> void:
	if not is_instance_valid(terminal_historial): return
	
	var texto_filtrado_para_godot = ""
	var lista_pausas = {}
	var lista_velocidades = {}
	var i = 0
	var visible_idx = 0
	
	while i < texto_con_tags.length():
		if texto_con_tags[i] == "[":
			var cierre = texto_con_tags.find("]", i)
			if cierre != -1:
				var tag_completo = texto_con_tags.substr(i, cierre - i + 1)
				if tag_completo.begins_with("[speed="):
					var valor = tag_completo.get_slice("=", 1).replace("]", "").to_float()
					lista_velocidades[visible_idx] = valor
					i = cierre + 1
					continue
				elif tag_completo.begins_with("[wait="):
					var valor = tag_completo.get_slice("=", 1).replace("]", "").to_float()
					lista_pausas[visible_idx] = valor
					i = cierre + 1
					continue
				else:
					texto_filtrado_para_godot += tag_completo
					i = cierre + 1
					continue
					
		texto_filtrado_para_godot += texto_con_tags[i]
		visible_idx += 1
		i += 1
	
	var scroll_bar = terminal_historial.get_v_scroll_bar()
	
	if not animar:
		terminal_historial.append_text(texto_filtrado_para_godot + "\n")
		terminal_historial.visible_characters = -1
		await Engine.get_main_loop().process_frame
		if scroll_bar:
			scroll_bar.value = scroll_bar.max_value
		return
	
	var total_previo = terminal_historial.get_total_character_count()
	terminal_historial.append_text(texto_filtrado_para_godot + "\n")
	
	var total_nuevo = terminal_historial.get_total_character_count()
	var longitud_visible_real = total_nuevo - total_previo
	
	terminal_historial.visible_characters = total_previo
	
	await Engine.get_main_loop().process_frame
	if scroll_bar:
		scroll_bar.value = scroll_bar.max_value
		
	var velocidad_base = velocidad_personalizada
	var velocidad_actual = velocidad_base
	
	for step in range(longitud_visible_real + 1):
		if lista_velocidades.has(step):
			var multiplicador = lista_velocidades[step]
			velocidad_actual = velocidad_base / (multiplicador if multiplicador > 0 else 1.0)
			
		if lista_pausas.has(step):
			await get_tree().create_timer(lista_pausas[step]).timeout
			
		terminal_historial.visible_characters = total_previo + step
		if scroll_bar:
			scroll_bar.value = scroll_bar.max_value
			
		await get_tree().create_timer(velocidad_actual).timeout
		
	terminal_historial.visible_characters = -1
	if scroll_bar:
		scroll_bar.value = scroll_bar.max_value

func inicializar_simulacion(dispositivo: ProgrammableDevice, _recurso_obsoleto = null) -> void:
	dispositivo_objetivo = dispositivo
	respuestas_jugador.clear()
	indice_pregunta_actual = 0
	preguntas_inputs = []
	
	if is_instance_valid(simulacion_activa):
		simulacion_activa.queue_free()
	simulacion_activa = null
	
	if terminal_historial:
		terminal_historial.text = ""
		
	var nombre_dispositivo = dispositivo_objetivo.device_name if dispositivo_objetivo.device_name != "" else "DISPOSITIVO"
	await escribir_linea_terminal("= TERMINAL : [color=green]" + nombre_dispositivo.to_upper() + "[/color] =")
	
	procesar_siguiente_input()

func procesar_siguiente_input() -> void:
	if preguntas_inputs.size() == 0 or indice_pregunta_actual >= preguntas_inputs.size():
		arrancar_logica_hardware()
		return
		
	var pregunta_actual = preguntas_inputs[indice_pregunta_actual]
	await escribir_linea_terminal("[color=yellow]>>[/color] " + pregunta_actual)
	
	if line_edit_input:
		line_edit_input.text = ""
		line_edit_input.focus_mode = Control.FOCUS_ALL
		line_edit_input.mouse_filter = Control.MOUSE_FILTER_STOP
		line_edit_input.grab_focus()

func _on_teclado_virtual_pulsado(caracter: String) -> void:
	if not line_edit_input or line_edit_input.focus_mode == Control.FOCUS_NONE: return
	var entrada_limpia = caracter.strip_edges()
	
	match entrada_limpia.to_upper():
		"BORRAR", "BACKSPACE":
			if line_edit_input.text.length() > 0:
				line_edit_input.text = line_edit_input.text.left(line_edit_input.text.length() - 1)
		"SHIFT":
			es_mayuscula = !es_mayuscula
			if teclado_virtual.has_method("actualizar_mayusculas_teclado"):
				teclado_virtual.actualizar_mayusculas_teclado(es_mayuscula)
		"TAB":
			line_edit_input.text += "    "
		"ENTER":
			confirmar_respuesta_actual()
		_:
			if es_mayuscula:
				line_edit_input.text += entrada_limpia.to_upper()
			else:
				line_edit_input.text += entrada_limpia.to_lower()

func confirmar_respuesta_actual() -> void:
	var respuesta = line_edit_input.text.strip_edges()
	if respuesta == "":
		respuesta = "0"
		
	await escribir_linea_terminal("[color=cyan]Respuesta:[/color] " + respuesta)
	respuestas_jugador.append(respuesta)
	indice_pregunta_actual += 1
	
	# Emitimos la señal para destrabar el await en la simulación
	entrada_recibida.emit(respuesta)
	
	if line_edit_input:
		line_edit_input.text = ""
		line_edit_input.focus_mode = Control.FOCUS_NONE
		line_edit_input.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	if indice_pregunta_actual < preguntas_inputs.size():
		procesar_siguiente_input()

func arrancar_logica_hardware() -> void:
	if line_edit_input:
		line_edit_input.text = "SISTEMA EN EJECUCION"
		line_edit_input.focus_mode = Control.FOCUS_NONE
		line_edit_input.mouse_filter = Control.MOUSE_FILTER_IGNORE
		
	await escribir_linea_terminal("[color=gray][SISTEMA]:[/color] Iniciando script virtual...\n")
	
	if dispositivo_objetivo.has_method("ejecutar_simulacion_hardware"):
		dispositivo_objetivo.ejecutar_simulacion_hardware(self, respuestas_jugador)
	elif "script_simulacion" in dispositivo_objetivo and dispositivo_objetivo.script_simulacion != null:
		var instancia = dispositivo_objetivo.script_simulacion.new()
		if "terminal" in instancia: instancia.terminal = self
		if "dispositivo" in instancia: instancia.dispositivo = dispositivo_objetivo
		if "inputs" in instancia: instancia.inputs = respuestas_jugador
		
		simulacion_activa = instancia
		add_child(simulacion_activa)
		if simulacion_activa.has_method("ejecutar"):
			simulacion_activa.ejecutar()
	else:
		await escribir_linea_terminal("❌ [ERROR] El dispositivo no cuenta con un método o script de simulación de hardware.")

func solicitar_input_simulacion() -> String:
	# 1. Habilitamos el input para que el jugador pueda escribir
	if line_edit_input:
		line_edit_input.text = ""
		line_edit_input.focus_mode = Control.FOCUS_ALL
		line_edit_input.mouse_filter = Control.MOUSE_FILTER_STOP
		line_edit_input.grab_focus()
		
	# 2. Pausamos ESTA función hasta que se emita la señal (se presione ENTER)
	var respuesta = await self.entrada_recibida
	return respuesta
