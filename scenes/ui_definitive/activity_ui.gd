extends Control
class_name InterfazHuerto

@onready var label_fila: Label = $MarginContainer/PanelIzquierdo/HBoxSeccionSuperior/VBoxContainer/LabelFila
@onready var option_fila: OptionButton = $MarginContainer/PanelIzquierdo/HBoxSeccionSuperior/VBoxContainer/OptionFila

@onready var label_accion: Label = $MarginContainer/PanelIzquierdo/HBoxSeccionSuperior/VBoxContainer3/LabelAccion
@onready var option_accion: OptionButton = $MarginContainer/PanelIzquierdo/HBoxSeccionSuperior/VBoxContainer3/OptionAccion

@onready var label_inicio: Label = $MarginContainer/PanelIzquierdo/HBoxSeccionSuperior/HBoxSeccionInferior/VBoxBloqueCondicion/HBoxCondiciones/VBoxInicio/LabelInicio
@onready var option_inicio_idx: OptionButton = $MarginContainer/PanelIzquierdo/HBoxSeccionSuperior/HBoxSeccionInferior/VBoxBloqueCondicion/HBoxCondiciones/VBoxInicio/OptionInicioIdx

@onready var label_operador: Label = $MarginContainer/PanelIzquierdo/HBoxSeccionSuperior/HBoxSeccionInferior/VBoxBloqueCondicion/HBoxCondiciones/VBoxOperador/LabelOperador
@onready var option_operador: OptionButton = $MarginContainer/PanelIzquierdo/HBoxSeccionSuperior/HBoxSeccionInferior/VBoxBloqueCondicion/HBoxCondiciones/VBoxOperador/OptionOperador

@onready var label_valor: Label = $MarginContainer/PanelIzquierdo/HBoxSeccionSuperior/HBoxSeccionInferior/VBoxBloqueCondicion/HBoxCondiciones/VBoxValor/LabelValor
@onready var option_valor: OptionButton = $MarginContainer/PanelIzquierdo/HBoxSeccionSuperior/HBoxSeccionInferior/VBoxBloqueCondicion/HBoxCondiciones/VBoxValor/OptionValor

@onready var btn_agregar_tarea: Button = $MarginContainer/PanelIzquierdo/HBoxSeccionSuperior/HBoxSeccionInferior/BtnAgregarTarea
@onready var lista_tareas_visual: VBoxContainer = $MarginContainer/HBoxDerecho/PanelColaTareas/VBoxContainer/ListaTareasVisual
@onready var btn_limpiar_cola: Button = $MarginContainer/HBoxDerecho/PanelColaTareas/VBoxContainer/BtnLimpiarCola
@onready var visor_codigo: RichTextLabel = $MarginContainer/HBoxDerecho/PanelConsolaCodigo/VBoxContainer/VisorCodigo
@onready var btn_ejecutar_todo: Button = $MarginContainer/HBoxDerecho/PanelConsolaCodigo/VBoxContainer/BtnEjecutarTodo
@onready var etiqueta_estado: RichTextLabel = %ErrorLabel

@export var btn_salir: Button

# 📍 RANURA DE TUTORIAL
@export var validador_tutorial: ValidadorHuertoSeleccion

var cola_instrucciones: Array[Dictionary] = []
var nombre_array_py: String = ""

# 🌟 SISTEMA DE SEGURIDAD UI: Historial permanente de celdas utilizadas en la misión
var indices_ejecutados: Array[String] = []

func _ready() -> void:
	_actualizar_terminal_codigo_vacia()
	_limpiar_etiqueta_estado()
	
	if not btn_salir:
		btn_salir = get_node_or_null("MarginContainer/BtnSalir")
	
	if btn_agregar_tarea: btn_agregar_tarea.pressed.connect(_on_btn_agregar_tarea_pressed)
	if btn_limpiar_cola: btn_limpiar_cola.pressed.connect(_on_btn_limpiar_cola_pressed) 
	if btn_ejecutar_todo: btn_ejecutar_todo.pressed.connect(_on_btn_ejecutar_todo_pressed)
	if btn_salir: btn_salir.pressed.connect(_on_btn_salir_pressed)
	
	if option_fila: option_fila.item_selected.connect(_on_any_option_selected)
	if option_accion: option_accion.item_selected.connect(_on_any_option_selected)
	if option_inicio_idx: option_inicio_idx.item_selected.connect(_on_any_option_selected)
	if option_operador: option_operador.item_selected.connect(_on_any_option_selected)
	if option_valor: option_valor.item_selected.connect(_on_any_option_selected)

func _obtener_seleccion_actual() -> Dictionary:
	return {
		"fila_idx": option_fila.get_selected_id() if option_fila.selected != -1 else 0,
		"accion_txt": option_accion.get_item_text(option_accion.selected) if option_accion.selected != -1 else "",
		"celda_inicio": option_inicio_idx.get_item_text(option_inicio_idx.selected) if option_inicio_idx.selected != -1 else "",
		"operador_txt": option_operador.get_item_text(option_operador.selected) if option_operador.selected != -1 else "",
		"valor_txt": option_valor.get_item_text(option_valor.selected) if option_valor.selected != -1 else ""
	}

func _on_any_option_selected(_index: int) -> void:
	if ValidadorHuerto.mision_ya_ganada:
		return

	if option_fila and option_fila.selected != -1:
		var fila_id = option_fila.get_item_id(option_fila.selected)
		nombre_array_py = "fila_%d_array" % fila_id
		_compilar_codigo_python_completo()
	
	if MisionManager.tutorial_bloqueo_activo:
		return
	
	if validador_tutorial:
		validador_tutorial.evaluar_seleccion_en_tiempo_real(_obtener_seleccion_actual(), cola_instrucciones.size())
	else:
		var pre_resultado = ValidadorHuerto.validar_instruccion_tiempo_real(_obtener_seleccion_actual(), cola_instrucciones)
		ValidadorHuerto.lanzar_mensaje_asistente(get_tree(), pre_resultado["mensaje_guia"] if pre_resultado["valido"] else pre_resultado["error"], !pre_resultado["valido"])

@warning_ignore("unused_parameter")
func configurar_mision_actual(tipo: String, id_fila: int) -> void:
	_limpiar_etiqueta_estado()
	indices_ejecutados.clear() # El historial SOLO se vacía cuando se inicializa una nueva misión
	
	option_fila.clear()
	option_accion.clear()
	option_inicio_idx.clear()
	option_operador.clear()
	option_valor.clear()
	
	label_fila.text = "Seleccionar:"
	for i in range(3):
		option_fila.add_item("Array " + str(i), i)
	
	option_fila.select(0)
	nombre_array_py = "fila_0_array"

	var category = "string"
	if tipo == "Regar": category = "int"
	elif tipo == "Fumigar": category = "bool"

	if not MisionManager.CONFIG_MISIONES.has(category): return
	var reglas = MisionManager.CONFIG_MISIONES[category]
	
	label_inicio.text = "Celda:"
	for idx in reglas["indices"]: option_inicio_idx.add_item(idx)
	option_inicio_idx.select(0)

	label_operador.text = "Lógica:"
	label_valor.text = reglas["label_valor"]
	label_accion.text = "Comando:"
	
	if MisionManager.esta_huerto_completamente_vacio():
		option_accion.add_item("Sembrar Tomate")
		option_accion.add_item("Sembrar Maíz")
	else:
		option_accion.add_item("Sembrar")
		option_accion.add_item("Regar")
		option_accion.add_item("Fumigar")
		option_accion.add_item("Desplantar")
		
	option_accion.select(0)
		
	for signo in reglas["logica"]: option_operador.add_item(signo)
	if option_operador.get_item_count() > 0: option_operador.select(0)
		
	for val in reglas["valores"]: option_valor.add_item(val)
	if option_valor.get_item_count() > 0: option_valor.select(0)

	if validador_tutorial:
		validador_tutorial.cargar_secuencia_didactica(tipo)
		validador_tutorial.evaluar_seleccion_en_tiempo_real(_obtener_seleccion_actual(), cola_instrucciones.size())
	else:
		ValidadorHuerto.iniciar_guia_didactica_mision(get_tree())
		
		var system = get_tree().root.get_node_or_null("DialogGuideSystem")
		if system and system.has_signal("dialog_finished"):
			if not system.dialog_finished.is_connected(_on_tutorial_concluido_interfaz):
				system.dialog_finished.connect(_on_tutorial_concluido_interfaz)
		
		_on_any_option_selected(0)

func _on_tutorial_concluido_interfaz() -> void:
	_on_any_option_selected(0)
	var system = get_tree().root.get_node_or_null("DialogGuideSystem")
	if system and system.has_signal("dialog_finished") and system.dialog_finished.is_connected(_on_tutorial_concluido_interfaz):
		system.dialog_finished.disconnect(_on_tutorial_concluido_interfaz)

func _on_btn_agregar_tarea_pressed() -> void:
	if ValidadorHuerto.mision_ya_ganada: return
	if option_fila.selected == -1 or option_accion.selected == -1 or option_inicio_idx.selected == -1 or option_operador.selected == -1 or option_valor.selected == -1:
		return

	var nueva_instruccion = _obtener_seleccion_actual()
	var celda_actual = nueva_instruccion["celda_inicio"]

	# 🛑 REGLA 1: Evitar duplicar el mismo índice en la lista de tareas actual
	for tarea in cola_instrucciones:
		if tarea["celda_inicio"] == celda_actual:
			var error_dup = "Error: El índice '%s' ya está en la lista de tareas actual." % celda_actual
			_mostrar_estado_ui(error_dup, true)
			ValidadorHuerto.lanzar_mensaje_asistente(get_tree(), error_dup, true)
			return

	# 🛑 REGLA 2: Evitar usar celdas ya ejecutadas anteriormente (Bloqueo absoluto e inquebrantable)
	if indices_ejecutados.has(celda_actual):
		var error_bloqueo = "Error: El índice '%s' ya fue ejecutado y no puede volver a utilizarse." % celda_actual
		_mostrar_estado_ui(error_bloqueo, true)
		ValidadorHuerto.lanzar_mensaje_asistente(get_tree(), error_bloqueo, true)
		return

	var resultado: Dictionary
	if validador_tutorial:
		resultado = validador_tutorial.validar_adicion_tarea(nueva_instruccion, cola_instrucciones.size())
	else:
		resultado = ValidadorHuerto.validar_instruccion_tiempo_real(nueva_instruccion, cola_instrucciones)
	
	if resultado["valido"]:
		cola_instrucciones.append(nueva_instruccion)
		_actualizar_interfaz_cola()
		_compilar_codigo_python_completo()
		_mostrar_estado_ui("Tarea añadida con éxito (%d/6)" % cola_instrucciones.size(), false)
		
		if validador_tutorial:
			validador_tutorial.evaluar_seleccion_en_tiempo_real(_obtener_seleccion_actual(), cola_instrucciones.size())
		else:
			var explicacion_python = resultado["mensaje_guia"] + "\n\nObserva la consola de código: En Python, la palabra 'if' establece la condición. Los dos puntos ':' al final indican que la instrucción de abajo se ejecutará si la condición se cumple."
			ValidadorHuerto.lanzar_mensaje_asistente(get_tree(), explicacion_python, false)
	else:
		_mostrar_estado_ui(resultado["error"], true)
		if not validador_tutorial:
			ValidadorHuerto.lanzar_mensaje_asistente(get_tree(), resultado["error"], true)

func _actualizar_interfaz_cola() -> void:
	for hijo in lista_tareas_visual.get_children(): hijo.queue_free()
	for idx in range(cola_instrucciones.size()):
		var t = cola_instrucciones[idx]
		var label_tarea = Label.new()
		var action = str(t["accion_txt"]).strip_edges()
		if action == "Sembrar Tomate": action = "Tomate"
		elif action == "Sembrar Maíz": action = "Maíz"
		
		label_tarea.text = "%d. Si f_%s[%s] %s %s -> %s" % [idx + 1, str(t["fila_idx"]), str(t["celda_inicio"]), str(t["operador_txt"]), str(t["valor_txt"]), action]
		label_tarea.add_theme_color_override("font_color", Color.BLACK)
		lista_tareas_visual.add_child(label_tarea)
		
func _compilar_codigo_python_completo() -> void:
	if cola_instrucciones.size() == 0:
		_actualizar_terminal_codigo_vacia()
		return
	var codigo_final = "[color=gray]# --- SCRIPT SECUENCIAL DE CONDICIONES ---[/color]\n"
	for t in range(cola_instrucciones.size()):
		var ins = cola_instrucciones[t]
		var ins_nombre_array = "fila_%d_array" % ins["fila_idx"]
		codigo_final += "[color=ff79c6]if[/color] %s[%s] %s %s:\n" % [ins_nombre_array, ins["celda_inicio"], ins["operador_txt"], ins["valor_txt"]]
		codigo_final += "    dron.[color=50fa7b]%s[/color](%s)\n\n" % [ins["accion_txt"].to_lower().replace(" ", "_"), ins["celda_inicio"]]
	visor_codigo.text = codigo_final

func _mostrar_codigo_optimizado_for() -> void:
	var codigo_final = "[color=gray]# --- COMPILADOR: OPTIMIZACIÓN CON BUCLE FOR ---[/color]\n"
	codigo_final += "[color=ff79c6]for[/color] i [color=ff79c6]in[/color] [color=50fa7b]range[/color]([color=bd93f9]0[/color], [color=bd93f9]6[/color]):\n"
	for t in range(cola_instrucciones.size()):
		var ins = cola_instrucciones[t]
		var ins_nombre_array = "fila_%d_array" % ins["fila_idx"]
		codigo_final += "    [color=ff79c6]if[/color] i == %s [color=ff79c6]and[/color] %s[i] %s %s:\n" % [ins["celda_inicio"], ins_nombre_array, ins["operador_txt"], ins["valor_txt"]]
		codigo_final += "        dron.[color=50fa7b]%s[/color](i)\n" % ins["accion_txt"].to_lower().replace(" ", "_")
	visor_codigo.text = codigo_final

# 🧹 El botón limpiar cola física de la UI solo vacía las tareas pendientes, NUNCA los bloqueos de ejecución.
func _on_btn_limpiar_cola_pressed() -> void:
	cola_instrucciones.clear()
	_actualizar_interfaz_cola()
	_actualizar_terminal_codigo_vacia()
	_limpiar_etiqueta_estado()
	
	if not ValidadorHuerto.mision_ya_ganada:
		if validador_tutorial:
			validador_tutorial.evaluar_seleccion_en_tiempo_real(_obtener_seleccion_actual(), cola_instrucciones.size())
		else:
			_on_any_option_selected(0)

func _actualizar_terminal_codigo_vacia() -> void:
	visor_codigo.text = "[color=gray]# Esperando condiciones del huerto...[/color]"

func _on_btn_ejecutar_todo_pressed() -> void:
	if cola_instrucciones.size() == 0 or ValidadorHuerto.mision_ya_ganada: return
	if Engine.has_meta("componente_logica_huerto"):
		var componente_logica = Engine.get_meta("componente_logica_huerto")
		if componente_logica.has_method("procesar_lote_de_instrucciones"):
			btn_ejecutar_todo.disabled = true
			_mostrar_codigo_optimizado_for()
			_mostrar_estado_ui("Ejecutando script optimizado en el dron...", false)
			
			# 🔒 Bloqueamos definitivamente las celdas procesadas enviándolas al historial persistente
			for t in cola_instrucciones:
				if not indices_ejecutados.has(t["celda_inicio"]):
					indices_ejecutados.append(t["celda_inicio"])
			
			await componente_logica.procesar_lote_de_instrucciones(cola_instrucciones)
			
			btn_ejecutar_todo.disabled = false
			_mostrar_estado_ui("Ejecución completada.", false)
			
			# Limpia la lista visual para la siguiente tanda, manteniendo el bloqueo férreo
			_on_btn_limpiar_cola_pressed()

func _mostrar_estado_ui(texto: String, es_error: bool) -> void:
	if etiqueta_estado:
		etiqueta_estado.bbcode_enabled = true
		etiqueta_estado.scroll_active = false
		etiqueta_estado.mouse_filter = Control.MOUSE_FILTER_IGNORE
		
		if es_error:
			etiqueta_estado.text = "[color=red][wave amp=5 freq=7]❌ " + texto + "[/wave][/color]"
		else:
			etiqueta_estado.text = "[color=green][wave amp=5 freq=7]⚡ " + texto + "[/wave][/color]"
		etiqueta_estado.show()

func _limpiar_etiqueta_estado() -> void:
	if etiqueta_estado:
		etiqueta_estado.text = ""
		etiqueta_estado.hide()

func _on_btn_salir_pressed() -> void:
	var id_actividad = "actividad_01" 
	if Engine.has_meta(id_actividad):
		var mapa_manager = Engine.get_meta(id_actividad)
		if mapa_manager.has_method("finalizar_actividad_y_salir"):
			cola_instrucciones.clear()
			indices_ejecutados.clear()
			if is_inside_tree() and get_tree().root.has_node("DialogGuideSystem"):
				get_tree().root.get_node("DialogGuideSystem").hide_dialog()
			mapa_manager.finalizar_actividad_y_salir()
