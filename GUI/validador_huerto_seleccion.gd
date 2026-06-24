class_name ValidadorHuertoSeleccion extends Node

@export_category("Referencias de Diálogo (Inspector)")
@export var nodo_texto_guia: DialogGuideText
@export var nodo_texto_error: DialogGuideText

var secuencia_mision: Array[Dictionary] = []
var ultimo_indice_mostrado: int = -1
var ultimo_tipo_mostrado: String = ""

func cargar_secuencia_didactica(tipo_mision: String) -> void:
	secuencia_mision.clear()
	ultimo_indice_mostrado = -1
	ultimo_tipo_mostrado = ""
	
	match tipo_mision:
		"Regar":
			secuencia_mision = [
				{
					"fila_idx": 0, "celda_inicio": "0", "operador_txt": "==", "valor_txt": "5", "accion_txt": "Regar",
					"guia": "EL ARRAY: Es una lista ordenada de casillas. Configura los botones en: Array 0, Casilla 0, regla ==, valor 5 y acción Regar.",
					"error": "Revisa tus botones selectores. Para avanzar debes marcar el Array 0, la Casilla 0, buscar el valor 5 y la acción Regar."
				},
				{
					"fila_idx": 0, "celda_inicio": "1", "operador_txt": ">", "valor_txt": "10", "accion_txt": "Regar",
					"guia": "OPERADORES: El signo '>' compara si un número es mayor que otro. Configura ahora la Casilla 1 con un valor mayor a 10.",
					"error": "¡Atención al operador! Usa el signo '>' junto al valor 10 in la Casilla 1 para continuar con la secuencia de aprendizaje."
				}
			]
		"Fumigar":
			secuencia_mision = [
				{
					"fila_idx": 1, "celda_inicio": "0", "operador_txt": "==", "valor_txt": "True", "accion_txt": "Fumigar",
					"guia": "ESTADOS DEL HUERTO: Las casillas usan True para activo o False para apagado. Evalúa si la Casilla 0 del Array 1 es igual a 'True'.",
					"error": "Para evaluar el estado de salud, selecciona el Array 1, la Casilla 0, la regla '==' y el valor 'True'."
				}
			]

func evaluar_seleccion_en_tiempo_real(datos_interfaz: Dictionary, tareas_actuales_size: int) -> void:
	if ValidadorHuerto.mision_ya_ganada:
		return

	if MisionManager.tutorial_bloqueo_activo:
		return

	if nodo_texto_guia == null or nodo_texto_error == null: return
	
	if tareas_actuales_size >= secuencia_mision.size():
		_actualizar_dialogo_remoto(nodo_texto_guia, "¡Excelente! Has configurado todas las condiciones respetando las reglas lógicas. Presiona 'EJECUTAR TODO' para enviar las instrucciones al Dron.", "guia", 888)
		return

	var paso_actual = secuencia_mision[tareas_actuales_size]
	
	var fila_ok = (datos_interfaz["fila_idx"] == paso_actual["fila_idx"])
	var celda_ok = (datos_interfaz["celda_inicio"] == paso_actual["celda_inicio"])
	var op_ok = (datos_interfaz["operador_txt"] == paso_actual["operador_txt"])
	var val_ok = (datos_interfaz["valor_txt"] == paso_actual["valor_txt"])
	var accion_ok = (datos_interfaz["accion_txt"] == paso_actual["accion_txt"])
	
	if fila_ok and celda_ok and op_ok and val_ok and accion_ok:
		_actualizar_dialogo_remoto(nodo_texto_guia, paso_actual["guia"] + "\n\nConfiguración correcta. Presiona 'Agregar Tarea'.", "guia", tareas_actuales_size)
	else:
		_actualizar_dialogo_remoto(nodo_texto_error, "Ayuda: " + paso_actual["error"], "error", tareas_actuales_size)

func validar_adicion_tarea(datos_interfaz: Dictionary, tareas_actuales_size: int) -> Dictionary:
	if ValidadorHuerto.mision_ya_ganada:
		return {"valido": false, "error": "Actividad ya completada."}

	if tareas_actuales_size >= secuencia_mision.size():
		return {"valido": false, "error": "Ya has alcanzado el límite de instrucciones requeridas."}
		
	var paso_actual = secuencia_mision[tareas_actuales_size]
	
	if datos_interfaz["fila_idx"] == paso_actual["fila_idx"] and \
	   datos_interfaz["celda_inicio"] == paso_actual["celda_inicio"] and \
	   datos_interfaz["operador_txt"] == paso_actual["operador_txt"] and \
	   datos_interfaz["valor_txt"] == paso_actual["valor_txt"] and \
	   datos_interfaz["accion_txt"] == paso_actual["accion_txt"]:
		return {"valido": true, "mensaje_guia": "¡Paso completado!"}
	
	return {"valido": false, "error": paso_actual["error"]}

func _actualizar_dialogo_remoto(nodo_text_target: DialogGuideText, texto: String, tipo: String, indice: int) -> void:
	if ultimo_indice_mostrado == indice and ultimo_tipo_mostrado == tipo:
		return 
		
	ultimo_indice_mostrado = indice
	ultimo_tipo_mostrado = tipo
	nodo_text_target.text = texto
	
	if is_inside_tree() and get_tree().root.has_node("DialogGuideSystem"):
		get_tree().root.get_node("DialogGuideSystem").set_dialog_text(nodo_text_target)
