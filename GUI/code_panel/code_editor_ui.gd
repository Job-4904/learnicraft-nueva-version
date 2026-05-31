extends Control

signal codigo_enviado(codigo_final: String)
# ESCENAS CONSTANTES
const CODE_BLOCK_MINI_UI = preload("res://GUI/code_panel/code_block_ui.tscn")
# Nueva escena para los Labels estáticos del panel azul superior
const CODE_LABEL_MINI_UI = preload("res://GUI/code_panel/code_label_ui.tscn")

@onready var contenedor_lineas: VBoxContainer = $MarginContainer/VBoxContainer/PanelSuperior/MarginContainer/ContenedorLineas
@onready var line_edit_busqueda: LineEdit = $MarginContainer/VBoxContainer/HBoxContainer/VBoxContainer/LineEdit
@onready var teclado_virtual: Control = $MarginContainer/VBoxContainer/HBoxContainer/Keypad

# Contenedor inferior (Amarillo) -> Cambiado a VBoxContainer en tu escena para albergar sub-HBox
@onready var contenedor_busqueda_amarillo: Control = $MarginContainer/VBoxContainer/HBoxContainer/VBoxContainer/PanelInferior/MarginContainer/ContenedorLineas

# Tu molde Label para los números de línea
@onready var label_molde: Label = $MarginContainer/VBoxContainer/PanelSuperior/MarginContainer/Label_Numero_Linea

var todas_las_palabras_desbloqueadas: Array[CodeWordData] = []
var numero_linea_actual: int = 1

# Punteros dinámicos a las sub-filas activas actuales
var contenedor_bloques_actual: HBoxContainer = null 
var fila_amarilla_actual: HBoxContainer = null

var es_mayuscula: bool = false

func _ready() -> void:
	if label_molde:
		label_molde.visible = false
	
	teclado_virtual.tecla_pulsada.connect(_on_teclado_virtual_pulsado)
	line_edit_busqueda.text_changed.connect(_on_buscar_texto_cambiado)
	
	# Inicializamos la primera línea del panel azul
	crear_nueva_linea_de_codigo()
	
	_crear_palabras_de_ejemplo()
	filtrar_palabras_en_panel_amarillo("")

func _on_teclado_virtual_pulsado(caracter: String) -> void:
	var entrada_limpia = caracter.strip_edges()
	
	match entrada_limpia.to_upper():
		"BORRAR", "BACKSPACE":
			if line_edit_busqueda.text.length() > 0:
				line_edit_busqueda.text = line_edit_busqueda.text.left(line_edit_busqueda.text.length() - 1)
				line_edit_busqueda.text_changed.emit(line_edit_busqueda.text)
			else:
				if contenedor_bloques_actual:
					var bloques = contenedor_bloques_actual.get_children()
					var bloques_validos = []
					for b in bloques:
						if not b.is_queued_for_deletion():
							bloques_validos.append(b)
							
					if bloques_validos.size() > 0:
						bloques_validos[-1].queue_free()
					else:
						var lineas_totales = contenedor_lineas.get_children()
						if lineas_totales.size() > 1:
							var fila_actual = lineas_totales[-1]
							fila_actual.queue_free()
							
							var fila_anterior = lineas_totales[-2]
							contenedor_bloques_actual = fila_anterior.get_child(1) # El hijo 1 es el HBox de bloques
							numero_linea_actual -= 1
		
		"TAB":
			var recurso_tab = CodeWordData.new()
			recurso_tab.word_text = "  "
			añadir_bloque_al_panel_azul(recurso_tab)
			
		"SHIFT":
			es_mayuscula = !es_mayuscula
			teclado_virtual.actualizar_mayusculas_teclado(es_mayuscula)
			
		"ENTER":
			crear_nueva_linea_de_codigo()
			
		# COMPORTAMIENTO DIRECTO PARA NÚMEROS Y SÍMBOLOS
		"1", "2", "3", "4", "5", "6", "7", "8", "9", "0", \
		".", "_", "@", "#", "$", "^", "&", ";", ":", "\"", "(", ")", "[", "]", "¿", "?", "¡", "!", ",", "%", "|", "{", "}", "`", "'", "+", "-", "*", "/", "\\", "<", ">", "=":
			var recurso_simbolo = CodeWordData.new()
			recurso_simbolo.word_text = entrada_limpia
			añadir_bloque_al_panel_azul(recurso_simbolo)
			
		_: # Letras normales
			if es_mayuscula:
				line_edit_busqueda.text += entrada_limpia.to_upper()
			else:
				line_edit_busqueda.text += entrada_limpia.to_lower()
			line_edit_busqueda.text_changed.emit(line_edit_busqueda.text)

# LÓGICA DEL PANEL SUPERIOR (AZUL)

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

func añadir_bloque_al_panel_azul(palabra: CodeWordData) -> void:
	if contenedor_bloques_actual == null: return
	
	var total_caracteres_actuales: int = 0
	for hijo in contenedor_bloques_actual.get_children():
		if hijo is Label and not hijo.is_queued_for_deletion():
			total_caracteres_actuales += hijo.text.length()
	
	if total_caracteres_actuales >= 36:
		crear_nueva_linea_de_codigo()
		
	var nuevo_label_bloque = CODE_LABEL_MINI_UI.instantiate()
	contenedor_bloques_actual.add_child(nuevo_label_bloque)
	
	if "word_data" in nuevo_label_bloque:
		nuevo_label_bloque.word_data = palabra
	else:
		nuevo_label_bloque.text = palabra.word_text
		
	nuevo_label_bloque.add_theme_font_size_override("font_size", 12)

# LÓGICA DEL PANEL INFERIOR (AMARILLO)

func crear_nueva_linea_en_panel_amarillo() -> void:
	var nueva_fila = HBoxContainer.new()
	nueva_fila.alignment = BoxContainer.ALIGNMENT_BEGIN
	nueva_fila.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	contenedor_busqueda_amarillo.add_child(nueva_fila)
	fila_amarilla_actual = nueva_fila

func _on_buscar_texto_cambiado(nuevo_texto: String) -> void:
	# SOLUCIÓN MAESTRA: Diferimos la llamada para que se ejecute de manera segura al final del frame
	filtrar_palabras_en_panel_amarillo.call_deferred(nuevo_texto)

func filtrar_palabras_en_panel_amarillo(filtro: String) -> void:
	if not contenedor_busqueda_amarillo: return
	
	# Ahora queue_free es 100% seguro porque la función corre de forma diferida
	for hijo in contenedor_busqueda_amarillo.get_children():
		hijo.queue_free()
		
	# Inicializamos la primera sub-fila vacía para el panel amarillo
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
								if "word_data" in hijo and hijo.word_data != null:
									total_caracteres_amarillos += hijo.word_data.word_text.length()
								else:
									total_caracteres_amarillos += hijo.text.length()
				
				# REGLA: Si la suma supera o es igual a 8 caracteres, saltamos de sub-fila
				if total_caracteres_amarillos >= 8:
					crear_nueva_linea_en_panel_amarillo()
				
				# Instanciamos el botón interactivo
				var nuevo_bloque = CODE_BLOCK_MINI_UI.instantiate()
				nuevo_bloque.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
				fila_amarilla_actual.add_child(nuevo_bloque)
				
				if "word_data" in nuevo_bloque:
					nuevo_bloque.word_data = palabra
				
				if nuevo_bloque is Button:
					nuevo_bloque.add_theme_font_size_override("font_size", 12)
				elif nuevo_bloque.has_node("Label"):
					nuevo_bloque.get_node("Label").add_theme_font_size_override("font_size", 12)
					
				nuevo_bloque.pressed.connect(func(): _on_palabra_seleccionada_desde_filtro(palabra))

func _on_palabra_seleccionada_desde_filtro(palabra: CodeWordData) -> void:
	añadir_bloque_al_panel_azul(palabra)
	line_edit_busqueda.text = ""
	line_edit_busqueda.text_changed.emit("")

func _crear_palabras_de_ejemplo() -> void:
	var palabras = ["if", "while", "for", "var", "print", "calcular_puntos", "jugador_vida", "bucle"]
	todas_las_palabras_desbloqueadas.clear()
	for p in palabras:
		var nueva_w = CodeWordData.new()
		nueva_w.word_text = p
		todas_las_palabras_desbloqueadas.append(nueva_w)

# 2. Agrega esta función al final del script para compilar los tokens
func obtener_codigo_compuesto() -> String:
	var codigo_completo: String = ""
	
	# Recorremos cada fila dentro del contenedor de líneas azul
	for fila in contenedor_lineas.get_children():
		if fila is HBoxContainer:
			# El segundo hijo (índice 1) es el 'fila_de_bloques' que contiene tus CODE_LABEL_MINI_UI
			var contenedor_bloques = fila.get_child(1)
			if contenedor_bloques and contenedor_bloques is HBoxContainer:
				for label_bloque in contenedor_bloques.get_children():
					if label_bloque is Label and not label_bloque.is_queued_for_deletion():
						# Sumamos el texto de forma consecutiva ignorando espacios vacíos externos
						codigo_completo += label_bloque.text.strip_edges()
						
	print("[DEBUG Editor] Código compuesto generado: ", codigo_completo)
	return codigo_completo

# 3. Función auxiliar para cuando agregues un botón de "Ejecutar" en tu UI, o para cuando se cierra
func enviar_codigo_a_dispositivo() -> void:
	var codigo_jugador = obtener_codigo_compuesto()
	codigo_enviado.emit(codigo_jugador)
