extends Node
class_name ValidadorHuerto

# Flag estático de control definitivo para congelar el sistema al ganar
static var mision_ya_ganada: bool = false

# 📍 Inicializa la lección interactiva en estricto orden cronológico
static func iniciar_guia_didactica_mision(tree: SceneTree) -> void:
	MisionManager.tutorial_bloqueo_activo = true
	mision_ya_ganada = false 
	
	var tipo_dato = MisionManager.tipo_mision_activa
	var mision = MisionManager.mision_actual_tipo
	var terreno_objetivo = MisionManager.surco_mision_activo
	var valores_reales = MisionManager.huerto_persistente[terreno_objetivo]
	
	var valores_legibles = []
	for val in valores_reales:
		if str(val) == "vacio": valores_legibles.append("vacío")
		elif str(val) == "true": valores_legibles.append("True")
		elif str(val) == "false": valores_legibles.append("False")
		else: valores_legibles.append(str(val))
	
	var lineas_crudas: Array[String] = []
	lineas_crudas.append("¡Dron encendido! Te encuentras actualmente en el Huerto del mapa. Aquí programaremos las instrucciones lógicas de nuestro dispositivo robotizado para cuidar todos los cultivos sembrados.")
	lineas_crudas.append("Para controlarlo de forma eficiente, utilizaremos una lista estructurada llamada Array. Frente a ti visualizas tres líneas de terreno: Array 0, Array 1 y Array 2.")
	lineas_crudas.append("Cada Array almacena seis casillas para plantas. En la informática empezamos siempre a enumerar las posiciones desde el número 0 hasta finalizar en la posición 5.")
	lineas_crudas.append("Usa los botones selectores de abajo para elegir el Array, el número de Casilla, la Regla Condicional y el Comando de acción que ejecutará el dron.")
	lineas_crudas.append("Tu misión consiste en: %s en el Array %d. Modifica con cuidado cada uno de tus selectores para completar con éxito este nuevo objetivo educativo." % [mision, terreno_objetivo])
	lineas_crudas.append("Las casillas de este terreno contienen los valores: %s. Revisa detenidamente estos datos reales para configurar tus condiciones lógicas sin equivocarte en los selectores inferiores." % str(valores_legibles))
	lineas_crudas.append("¡Regla de oro del programador! Estás obligado a alternar operadores lógicos: si un bloque usa '==', el siguiente paso debe usar obligatoriamente el operador '!=' siempre.")

	match tipo_dato:
		"int":
			lineas_crudas.append("Para números enteros podrás usar los operadores menor que o mayor que para evaluar rangos numéricos de forma sencilla y eficiente dentro de tus condiciones.")
		"string":
			lineas_crudas.append("Para cadenas de texto recuerda buscar siempre palabras exactas como maiz o tomate escritas tal como las observas en el estado real de la pantalla.")
		"bool":
			lineas_crudas.append("Para los estados booleanos solamente podrás comparar entre opciones lógicas de verdadero o falso para tomar determinaciones correctas sobre el estado actual de salud.")

	var lineas_dialogo: Array[String] = []
	for i in range(lineas_crudas.size()):
		var texto = lineas_crudas[i]
		if i == lineas_crudas.size() - 1:
			texto += "\n\n[color=#50fa7b]➡ Presiona ESPACIO para comenzar la misión...[/color]"
		else:
			texto += "\n\n[color=#aaaaaa]➡ Presiona ESPACIO para continuar...[/color]"
		lineas_dialogo.append(texto)

	if tree and tree.root.has_node("DialogGuideSystem"):
		var system = tree.root.get_node("DialogGuideSystem")
		
		if system.has_signal("dialog_finished"):
			if not system.dialog_finished.is_connected(Callable(ValidadorHuerto, "_on_tutorial_terminado")):
				system.dialog_finished.connect(Callable(ValidadorHuerto, "_on_tutorial_terminado"))
		
		if tree.root.has_node("TutorialInputHandler"):
			tree.root.get_node("TutorialInputHandler").queue_free()
			
		var handler = TutorialInputHandler.new()
		handler.name = "TutorialInputHandler"
		tree.root.add_child(handler)
		handler.iniciar(system, lineas_dialogo, mision, terreno_objetivo)

static func _on_tutorial_terminado() -> void:
	MisionManager.tutorial_bloqueo_activo = false

# 📍 ANALIZADOR DINÁMICO EN TIEMPO REAL
static func validar_instruccion_tiempo_real(nueva_tarea: Dictionary, cola_actual: Array[Dictionary]) -> Dictionary:
	if mision_ya_ganada:
		return {"valido": false, "error": "", "bloqueado_por_tutorial": true}
		
	if MisionManager.tutorial_bloqueo_activo:
		return {"valido": false, "error": "", "bloqueado_por_tutorial": true}

	var comando = nueva_tarea["accion_txt"]
	var operador = nueva_tarea["operador_txt"]
	var casilla = nueva_tarea["celda_inicio"].to_int()
	var array_idx = nueva_tarea["fila_idx"]
	var mision_real = MisionManager.mision_actual_tipo
	
	if cola_actual.size() >= 6:
		var err_msg = "Capacidad máxima alcanzada. El dron solo puede almacenar 6 condicionales a la vez."
		print("❌ [VALIDADOR ERROR]: ", err_msg)
		return {"valido": false, "error": err_msg}
	
	if array_idx != MisionManager.surco_mision_activo:
		var err_msg = "Terreno incorrecto. La misión te pide trabajar específicamente en el Array %d." % MisionManager.surco_mision_activo
		print("❌ [VALIDADOR ERROR]: ", err_msg)
		return {"valido": false, "error": err_msg}
	
	if mision_real.begins_with("Sembrar"):
		if comando != mision_real:
			var err_msg = "Acción errónea. Has seleccionado '%s', pero la misión actual exige estrictamente '%s'." % [comando, mision_real]
			print("❌ [VALIDADOR ERROR]: ", err_msg)
			return {"valido": false, "error": err_msg}
	else:
		if mision_real == "Regar" and comando != "Regar":
			var err_msg = "Acción errónea. Para esta misión debes usar obligatoriamente el comando 'Regar'."
			print("❌ [VALIDADOR ERROR]: ", err_msg)
			return {"valido": false, "error": err_msg}
		if mision_real == "Fumigar" and comando != "Fumigar":
			var err_msg = "Acción errónea. La salud de los cultivos exige usar el comando 'Fumigar'."
			print("❌ [VALIDADOR ERROR]: ", err_msg)
			return {"valido": false, "error": err_msg}
		if mision_real == "Desplantar" and comando != "Desplantar":
			var err_msg = "Acción errónea. Limpia el terreno usando el bloque 'Desplantar'."
			print("❌ [VALIDADOR ERROR]: ", err_msg)
			return {"valido": false, "error": err_msg}

	var restriction_msg = ""
	var tipo_dato = MisionManager.tipo_mision_activa
	if cola_actual.size() > 0:
		if tipo_dato == "int":
			for t in cola_actual:
				if t["operador_txt"] == operador:
					var err_msg = "¡Operador Duplicado! Ya usaste '%s' anteriormente. Usa uno diferente." % operador
					print("❌ [VALIDADOR ERROR]: ", err_msg)
					return {"valido": false, "error": err_msg}
			restriction_msg = "En el siguiente bloque usa un operador matemático distinto."
		elif tipo_dato == "string" or tipo_dato == "bool":
			var last_op = cola_actual[-1]["operador_txt"]
			if last_op == operador:
				var sug = "==" if operador == "!=" else "!="
				var err_msg = "¡Fallo de alternancia! El bloque previo usó '%s'. Este debe usar obligatoriamente '%s'." % [operador, sug]
				print("❌ [VALIDADOR ERROR]: ", err_msg)
				return {"valido": false, "error": err_msg}
			var next_sug = "==" if operador == "!=" else "!="
			restriction_msg = "¡Excelente alternancia! En el siguiente bloque deberás usar '%s'." % next_sug
	else:
		if tipo_dato == "int":
			restriction_msg = "Primer condicional procesado. En el siguiente paso usa un operador diferente."
		else:
			var next_sug = "==" if operador == "!=" else "!="
			restriction_msg = "Primer bloque guardado. Para el siguiente estás obligado a alternar y usar '%s'." % next_sug

	var real_val = MisionManager.huerto_persistente[array_idx][casilla]
	var is_valid_condition = _evaluar_condicion_estatica(real_val, operador, nueva_tarea["valor_txt"])
	
	if not is_valid_condition:
		var err_msg = "La condición no se cumple. El valor real en la casilla %d hace que la regla sea FALSA." % casilla
		print("❌ [VALIDADOR ERROR]: ", err_msg)
		return {"valido": false, "error": err_msg}
	
	print("✔ [VALIDADOR ACIERTO]: Casilla %d del Array %d configurada correctamente para la acción '%s'." % [casilla, array_idx, comando])
	
	var success_text = "Ya que has configurado la Casilla %d del Array %d como correcta, ahora puedes agregar la tarea.\n%s" % [
		casilla, array_idx, restriction_msg
	]

	return {"valido": true, "mensaje_guia": success_text}

static func _evaluar_condicion_estatica(valor_actual, operador: String, valor_esperado_str: String) -> bool:
	var limpio = valor_esperado_str.replace("'", "")
	match typeof(valor_actual):
		TYPE_INT:
			var v = limpio.to_int()
			match operador:
				"==": return valor_actual == v
				"!=": return valor_actual != v
				"<": return valor_actual < v
				">": return valor_actual > v
				"<=": return valor_actual <= v # 🌟 Añadido soporte para menor o igual
				">=": return valor_actual >= v # 🌟 Añadido soporte para mayor o igual
		TYPE_BOOL:
			var v = limpio.to_lower() == "true"
			match operador:
				"==": return valor_actual == v
				"!=": return valor_actual != v
		TYPE_STRING:
			match operador:
				"==": return valor_actual == limpio
				"!=": return valor_actual != limpio
	return false

static func lanzar_mensaje_asistente(tree: SceneTree, mensaje: String, _es_error: bool = true) -> void:
	if MisionManager.tutorial_bloqueo_activo or mision_ya_ganada:
		return
		
	if tree and tree.root.has_node("DialogGuideSystem"):
		var nodo_txt = DialogGuideText.new()
		nodo_txt.text = mensaje
		tree.root.get_node("DialogGuideSystem").set_dialog_text(nodo_txt)

# 🛡️ CLASE INTERNA CONTROLADORA
class TutorialInputHandler extends Node:
	var lineas: Array[String] = []
	var indice_actual: int = 0
	var system_nodo: Node = null
	var mision_txt: String = ""
	var surco_idx: int = 0

	func iniciar(node_sistema_dialogos: Node, lista_textos: Array[String], mision: String, surco: int) -> void:
		system_nodo = node_sistema_dialogos
		lineas = lista_textos
		mision_txt = mision
		surco_idx = surco
		indice_actual = 0
		_desplegar_texto_en_pantalla()

	func _input(event: InputEvent) -> void:
		if MisionManager.tutorial_bloqueo_activo and event.is_action_pressed("ui_accept"):
			get_viewport().set_input_as_handled()
			_avanzar_secuencia()

	func _desplegar_texto_en_pantalla() -> void:
		if indice_actual < lineas.size():
			var item = DialogGuideText.new()
			item.text = lineas[indice_actual]
			
			if indice_actual == 0:
				system_nodo.show_dialog([item])
			else:
				system_nodo.set_dialog_text(item)

	func _avanzar_secuencia() -> void:
		indice_actual += 1
		if indice_actual < lineas.size():
			_desplegar_texto_en_pantalla()
		else:
			var recordatorio = DialogGuideText.new()
			recordatorio.text = "[color=#ffb86c]📋 RECORDATORIO DE MISIÓN:[/color]\n• Objetivo: [color=#f1fa8c]%s[/color] en el [color=#8be9fd]Array %d[/color].\n• Regla: Es obligatorio alternar operadores ('==' y '!=').\n• Nota: Configura una condición verdadera para que la estructura 'if' se procese en Python." % [mision_txt, surco_idx]
			
			system_nodo.set_dialog_text(recordatorio)
			print("🚀 [MISION]: Modo aprendizaje finalizado. Interfaz de usuario liberada.")
			ValidadorHuerto._on_tutorial_terminado()
			queue_free()
