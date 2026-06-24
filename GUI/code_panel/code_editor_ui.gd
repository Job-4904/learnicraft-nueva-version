extends Control

signal codigo_enviado(codigo_final: String)
signal solicitud_cierre()

const CODE_BLOCK_MINI_UI = preload("res://GUI/code_panel/code_block_ui.tscn")
const CODE_LABEL_MINI_UI = preload("res://GUI/code_panel/code_label_ui.tscn")

@onready var scroll_container: ScrollContainer = $MarginContainer/VBoxContainer/PanelSuperior
@onready var contenedor_lineas: VBoxContainer = $MarginContainer/VBoxContainer/PanelSuperior/MarginContainer/ContenedorLineas
@onready var teclado_virtual: Control = %Keypad
@onready var line_edit_busqueda: LineEdit = %LineEdit
@onready var play_button: Button = %PlayButton
@onready var contenedor_busqueda_amarillo: Control = $MarginContainer/VBoxContainer/HBoxContainer/VBoxContainer/PanelInferior/MarginContainer/ContenedorLineas
@onready var label_molde: Label = $MarginContainer/VBoxContainer/PanelSuperior/MarginContainer/Label_Numero_Linea
@onready var error_rich_text: RichTextLabel = get_node_or_null("%ErrorLabel")

@export var boton_salida: Button

var dispositivo_activo_ref: ProgrammableDevice = null
var todas_las_palabras_desbloqueadas: Array[CodeWordData] = []
var numero_linea_actual: int = 1
var contenedor_bloques_actual: HBoxContainer = null 
var fila_amarilla_actual: HBoxContainer = null
var es_mayuscula: bool = false

# Variables para el Cursor Virtual Parpadeante
var cursor_virtual: ColorRect

func _ready() -> void:
	if label_molde: label_molde.visible = false
	_limpiar_mensaje_estado()
	
	if teclado_virtual:
		teclado_virtual.tecla_pulsada.connect(_on_teclado_virtual_pulsado)
	if line_edit_busqueda:
		line_edit_busqueda.text_changed.connect(_on_buscar_texto_cambiado)
	if play_button:
		play_button.pressed.connect(enviar_codigo_a_dispositivo)
		
	if boton_salida:
		boton_salida.pressed.connect(_on_boton_salida_pressed)
	
	_inicializar_cursor_virtual()
	
	# 🌟 MODIFICACIÓN ORIGINAL: Solo creamos línea limpia si el dispositivo no inyectó datos guardados previamente
	await Engine.get_main_loop().process_frame
	if contenedor_lineas.get_child_count() == 0:
		crear_nueva_linea_de_codigo()
		
	_crear_palabras_de_ejemplo()
	filtrar_palabras_en_panel_amarillo("")
	_ejecutar_analisis_tiempo_real.call_deferred()

func _on_boton_salida_pressed() -> void:
	solicitud_cierre.emit()

func mostrar_mensaje_estado(mensaje: String, es_error: bool = true) -> void:
	if error_rich_text:
		error_rich_text.bbcode_enabled = true
		error_rich_text.scroll_active = false 
		error_rich_text.mouse_filter = Control.MOUSE_FILTER_IGNORE 
		
		if es_error:
			error_rich_text.text = "[color=red][wave amp=5 freq=7]❌ " + mensaje + "[/wave][/color]"
		else:
			error_rich_text.text = "[color=green][wave amp=5 freq=7]⚡ " + mensaje + "[/wave][/color]"
			
		error_rich_text.show()

func _limpiar_mensaje_estado() -> void:
	if error_rich_text and error_rich_text.visible:
		error_rich_text.text = ""
		error_rich_text.hide()

func _on_teclado_virtual_pulsado(caracter: String) -> void:
	# 🛡️ ESCUDO DE SEGURIDAD: Bloquea entrada si el tutorial está activo
	if MisionManager.tutorial_bloqueo_activo: return
	
	_limpiar_mensaje_estado()
	var accion = caracter.to_upper().strip_edges()
	
	# Inyección de TAB limpia de 2 espacios puros
	if accion == "TAB" or caracter == "\t":
		var recurso_tab = CodeWordData.new()
		recurso_tab.word_text = "  " 
		añadir_bloque_al_panel_azul(recurso_tab)
		_finalizar_paso_entrada()
		return

	var entrada_limpia = caracter.strip_edges()
	
	match accion:
		"BORRAR", "BACKSPACE":
			if line_edit_busqueda.text.length() > 0:
				line_edit_busqueda.text = line_edit_busqueda.text.left(line_edit_busqueda.text.length() - 1)
				line_edit_busqueda.text_changed.emit(line_edit_busqueda.text)
			else:
				if contenedor_bloques_actual:
					var bloques = contenedor_bloques_actual.get_children()
					var bloques_validos = []
					for b in bloques:
						if b != cursor_virtual and not b.is_queued_for_deletion(): 
							bloques_validos.append(b)
					if bloques_validos.size() > 0:
						bloques_validos[-1].queue_free()
					else:
						var lineas_totales = contenedor_lineas.get_children()
						if lineas_totales.size() > 1:
							lineas_totales[-1].queue_free()
							var fila_anterior = lineas_totales[-2]
							contenedor_bloques_actual = fila_anterior.get_child(1)
							numero_linea_actual -= 1
		"SHIFT":
			es_mayuscula = !es_mayuscula
			teclado_virtual.actualizar_mayusculas_teclado(es_mayuscula)
		"ENTER":
			crear_nueva_linea_de_codigo()
		"1", "2", "3", "4", "5", "6", "7", "8", "9", "0", \
		".", "_", "@", "#", "$", "^", "&", ";", ":", "\"", "(", ")", "[", "]", "¿", "?", "¡", "!", ",", "%", "|", "{", "}", "`", "'", "+", "-", "*", "/", "\\", "<", ">", "=", " ":
			var recurso_simbolo = CodeWordData.new()
			recurso_simbolo.word_text = caracter
			añadir_bloque_al_panel_azul(recurso_simbolo)
		_:
			if entrada_limpia == "" and caracter != " ": 
				return
				
			if es_mayuscula: line_edit_busqueda.text += entrada_limpia.to_upper()
			else: line_edit_busqueda.text += entrada_limpia.to_lower()
			line_edit_busqueda.text_changed.emit(line_edit_busqueda.text)
			
	_finalizar_paso_entrada()

func _finalizar_paso_entrada() -> void:
	_ejecutar_analisis_tiempo_real()
	_actualizar_posicion_cursor()
	_forzar_autoscroll()

func crear_nueva_linea_de_codigo() -> void:
	var nueva_fila = HBoxContainer.new()
	nueva_fila.alignment = BoxContainer.ALIGNMENT_BEGIN
	contenedor_lineas.add_child(nueva_fila)
	
	if label_molde:
		var label_numero = label_molde.duplicate()
		label_numero.text = str(numero_linea_actual)
		label_numero.visible = true
		nueva_fila.add_child(label_numero)
	
	var fila_de_bloques = HBoxContainer.new()
	fila_de_bloques.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nueva_fila.add_child(fila_de_bloques)
	
	contenedor_bloques_actual = fila_de_bloques
	numero_linea_actual += 1
	
	_ejecutar_analisis_tiempo_real()
	_actualizar_posicion_cursor()
	_forzar_autoscroll()

func añadir_bloque_al_panel_azul(palabra: CodeWordData) -> void:
	if contenedor_bloques_actual == null: return
	_limpiar_mensaje_estado()
	
	var total_caracteres_actuales: int = 0
	for hijo in contenedor_bloques_actual.get_children():
		if hijo is Label and not hijo.is_queued_for_deletion():
			total_caracteres_actuales += hijo.text.length()
	
	if total_caracteres_actuales >= 200:
		crear_nueva_linea_de_codigo()
		
	var nuevo_label_bloque = CODE_LABEL_MINI_UI.instantiate()
	contenedor_bloques_actual.add_child(nuevo_label_bloque)
	
	if "word_data" in nuevo_label_bloque: nuevo_label_bloque.word_data = palabra
	else: nuevo_label_bloque.text = palabra.word_text
		
	nuevo_label_bloque.add_theme_font_size_override("font_size", 12)
	
	_ejecutar_analisis_tiempo_real()
	_actualizar_posicion_cursor()
	_forzar_autoscroll()

func _inicializar_cursor_virtual() -> void:
	cursor_virtual = ColorRect.new()
	cursor_virtual.custom_minimum_size = Vector2(2, 16)
	cursor_virtual.color = Color.WHITE
	cursor_virtual.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_bucle_parpadeo_cursor()

func _actualizar_posicion_cursor() -> void:
	if contenedor_bloques_actual and is_instance_valid(cursor_virtual):
		if cursor_virtual.get_parent():
			cursor_virtual.get_parent().remove_child(cursor_virtual)
		contenedor_bloques_actual.add_child(cursor_virtual)
		cursor_virtual.visible = true

func _bucle_parpadeo_cursor() -> void:
	while true:
		await get_tree().create_timer(0.5).timeout
		if is_instance_valid(cursor_virtual):
			cursor_virtual.visible = !cursor_virtual.visible
		else:
			break

func _forzar_autoscroll() -> void:
	if scroll_container:
		await Engine.get_main_loop().process_frame
		var barra_scroll = scroll_container.get_v_scroll_bar()
		if barra_scroll:
			barra_scroll.value = barra_scroll.max_value

func crear_nueva_linea_en_panel_amarillo() -> void:
	var nueva_fila = HBoxContainer.new()
	nueva_fila.alignment = BoxContainer.ALIGNMENT_BEGIN
	nueva_fila.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	contenedor_busqueda_amarillo.add_child(nueva_fila)
	fila_amarilla_actual = nueva_fila

func _on_buscar_texto_cambiado(nuevo_texto: String) -> void:
	_limpiar_mensaje_estado()
	filtrar_palabras_en_panel_amarillo.call_deferred(nuevo_texto)

func filtrar_palabras_en_panel_amarillo(filtro: String) -> void:
	if not contenedor_busqueda_amarillo: return
	for hijo in contenedor_busqueda_amarillo.get_children(): hijo.queue_free()
	crear_nueva_linea_en_panel_amarillo()
		
	for palabra in todas_las_palabras_desbloqueadas:
		if palabra is CodeWordData and palabra.word_text != null:
			var texto_palabra = palabra.word_text.to_lower()
			var texto_filtro = filtro.to_lower()
			
			if filtro == "" or texto_palabra.contains(texto_filtro):
				var total_caracteres_amarillos = 0
				if fila_amarilla_actual and is_instance_valid(fila_amarilla_actual):
					for hijo in fila_amarilla_actual.get_children():
						if not hijo.is_queued_for_deletion():
							if hijo is Button:
								if "word_data" in hijo and hijo.word_data != null: total_caracteres_amarillos += hijo.word_data.word_text.length()
								else: total_caracteres_amarillos += hijo.text.length()
				
				if total_caracteres_amarillos >= 12: crear_nueva_linea_en_panel_amarillo()
				
				var nuevo_bloque = CODE_BLOCK_MINI_UI.instantiate()
				nuevo_bloque.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
				fila_amarilla_actual.add_child(nuevo_bloque)
				
				if "word_data" in nuevo_bloque: nuevo_bloque.word_data = palabra
				if nuevo_bloque is Button: nuevo_bloque.add_theme_font_size_override("font_size", 12)
				elif nuevo_bloque.has_node("Label"): nuevo_bloque.get_node("Label").add_theme_font_size_override("font_size", 12)
					
				if nuevo_bloque is Button:
					nuevo_bloque.pressed.connect(func(): 
						# 🛡️ ESCUDO DE SEGURIDAD: Evita clics en bloques del panel amarillo durante el tutorial
						if MisionManager.tutorial_bloqueo_activo: return
						_on_palabra_seleccionada_desde_filtro(palabra)
					)

func _unhandled_input(event: InputEvent) -> void:
	if not visible: return
	# 🛡️ ESCUDO DE SEGURIDAD: Evita que el teclado físico escriba mientras dura el tutorial explicativo
	if MisionManager.tutorial_bloqueo_activo: return
	
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_BACKSPACE:
			_on_teclado_virtual_pulsado("BORRAR")
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_ENTER:
			_on_teclado_virtual_pulsado("ENTER")
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_TAB:
			_on_teclado_virtual_pulsado("TAB")
			get_viewport().set_input_as_handled()
		elif event.unicode != 0:
			var caracter_tecleado = char(event.unicode)
			_on_teclado_virtual_pulsado(caracter_tecleado)
			get_viewport().set_input_as_handled()

func _on_palabra_seleccionada_desde_filtro(palabra: CodeWordData) -> void:
	añadir_bloque_al_panel_azul(palabra)
	line_edit_busqueda.text = ""
	line_edit_busqueda.text_changed.emit("")

func _crear_palabras_de_ejemplo() -> void:
	var palabras = [
		"import", "time", "horas", "minutos", "segundos", "print", 
		"while", "True", "sleep", "if", "\"Reloj Activo\\n\"",
		"f\"Hora Base {horas:02d}:{minutos:02d}:{segundos:02d}\""
	]
	todas_las_palabras_desbloqueadas.clear()
	for p in palabras:
		var nueva_w = CodeWordData.new()
		nueva_w.word_text = p
		todas_las_palabras_desbloqueadas.append(nueva_w)

func enviar_codigo_a_dispositivo() -> void:
	# 🛡️ ESCUDO DE SEGURIDAD
	if MisionManager.tutorial_bloqueo_activo: return
	
	var total_compilado = obtener_codigo_compuesto()
	codigo_enviado.emit(total_compilado)

func _ejecutar_analisis_tiempo_real() -> void:
	if dispositivo_activo_ref and dispositivo_activo_ref.has_method("evaluar_codigo_en_tiempo_real"):
		var codigo_actual = obtener_codigo_compuesto()
		dispositivo_activo_ref.evaluar_codigo_en_tiempo_real(codigo_actual)

func obtener_codigo_compuesto() -> String:
	var lineas_codigo: Array[String] = []
	for fila in contenedor_lineas.get_children():
		if fila is HBoxContainer and fila.get_child_count() > 1:
			var contenedor_bloques = fila.get_child(1)
			if contenedor_bloques is HBoxContainer:
				var texto_linea = ""
				for hijo in contenedor_bloques.get_children():
					if hijo is Label and hijo != cursor_virtual and not hijo.is_queued_for_deletion():
						texto_linea += hijo.text
				lineas_codigo.append(texto_linea)
	return "\n".join(lineas_codigo)

# 🌟 NUEVAS FUNCIONES DE PERSISTENCIA (AÑADIDAS SIN ALTERAR LO ANTERIOR)

func salvar_bloques_para_memoria() -> Array:
	var datos_totales = []
	for fila in contenedor_lineas.get_children():
		if fila is HBoxContainer and fila.get_child_count() > 1:
			var contenedor_bloques = fila.get_child(1)
			if contenedor_bloques is HBoxContainer:
				var bloques_fila = []
				for hijo in contenedor_bloques.get_children():
					if hijo != cursor_virtual and not hijo.is_queued_for_deletion():
						if "word_data" in hijo and hijo.word_data != null:
							bloques_fila.append(hijo.word_data)
						elif hijo is Label:
							var aux = CodeWordData.new()
							aux.word_text = hijo.text
							bloques_fila.append(aux)
				if bloques_fila.size() > 0:
					datos_totales.append(bloques_fila)
	return datos_totales

func cargar_codigo_desde_memoria(datos: Array) -> void:
	for hijo in contenedor_lineas.get_children():
		hijo.queue_free()
	numero_linea_actual = 1
	contenedor_bloques_actual = null
	
	await get_tree().process_frame
	
	for bloques_fila in datos:
		crear_nueva_linea_de_codigo()
		if cursor_virtual and cursor_virtual.get_parent():
			cursor_virtual.get_parent().remove_child(cursor_virtual)
			
		for palabra in bloques_fila:
			if palabra is CodeWordData:
				var nuevo_label_bloque = CODE_LABEL_MINI_UI.instantiate()
				contenedor_bloques_actual.add_child(nuevo_label_bloque)
				if "word_data" in nuevo_label_bloque:
					nuevo_label_bloque.word_data = palabra
				else:
					nuevo_label_bloque.text = palabra.word_text
				nuevo_label_bloque.add_theme_font_size_override("font_size", 12)
				
	_finalizar_paso_entrada()
