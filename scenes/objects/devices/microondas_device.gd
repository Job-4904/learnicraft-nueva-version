@warning_ignore("missing_tool")
extends ProgrammableDevice

@export_category("Configuración de Simulación")
@export var script_simulacion: Script

# Secuencia léxica adaptada al código del microondas en Python
var secuencia_microondas: Array[Dictionary] = [
	{"token": "import", "guia": "Escribe la palabra import para incluir librerías externas.", "error": "Debes escribir import para iniciar."},
#	{"token": " ", "guia": "Presiona Espacio.", "error": "Falta un espacio."},
#	{"token": "time", "guia": "Escribe time para importar las funciones de tiempo.", "error": "Debes importar la librería 'time'."},
#	{"token": "\n", "guia": "Presiona ENTER para ir a la siguiente línea.", "error": "Falta presionar ENTER."},
#	
#	{"token": "tiempo", "guia": "Declara la variable tiempo.", "error": "La variable debe llamarse 'tiempo'."},
#	{"token": " = ", "guia": "Coloca espacio, igual, espacio ( = ) para asignar.", "error": "Falta el operador de asignación ' = '."},
#	{"token": "int(", "guia": "Usa int( para convertir la entrada a número entero.", "error": "Debes forzar a entero con 'int('."},
#	{"token": "input(", "guia": "Usa input( para pedir datos al usuario.", "error": "Falta la función 'input('."},
#	{"token": "\"Segundos a calentar: \"", "guia": "Escribe el texto exacto: \"Segundos a calentar: \".", "error": "El texto del input debe ser \"Segundos a calentar: \"."},
#	{"token": "))", "guia": "Cierra ambos paréntesis )).", "error": "Faltan los paréntesis de cierre '))'."},
#	{"token": "\n", "guia": "Presiona ENTER para la siguiente variable.", "error": "Falta presionar ENTER."},
#
#	{"token": "potencia_nivel", "guia": "Declara la variable potencia_nivel.", "error": "La variable debe llamarse 'potencia_nivel'."},
#	{"token": " = ", "guia": "Usa el operador de asignación ( = ).", "error": "Falta ' = '."},
#	{"token": "int(input(", "guia": "Usa int(input( de nuevo para pedir el nivel.", "error": "Falta la anidación 'int(input('."},
#	{"token": "\"Nivel potencia (1-10): \"", "guia": "Escribe el texto: \"Nivel potencia (1-10): \".", "error": "El texto debe ser \"Nivel potencia (1-10): \"."},
#	{"token": ")" , "guia": "Cierra ambos paréntesis )).", "error": "Faltan los paréntesis de cierre."))'."},
#	{"token": "\n", "guia": "Presiona ENTER.", "error": "Falta presionar ENTER."},
#
#	{"token": "potencia_watts", "guia": "Crea la variable potencia_watts.", "error": "La variable es 'potencia_watts'."},
#	{"token": " = ", "guia": "Usa ( = ) para asignar la fórmula.", "error": "Falta ' = '."},
#	{"token": "potencia_nivel", "guia": "Llama a tu variable potencia_nivel.", "error": "Debes usar la variable 'potencia_nivel'."},
#	{"token": " * ", "guia": "Usa el asterisco (*) para multiplicar.", "error": "Usa ' * ' para la multiplicación."},
#	{"token": "100", "guia": "Multiplica por 100.", "error": "El factor base es '100'."},
#	{"token": "\n", "guia": "Presiona ENTER.", "error": "Falta presionar ENTER."},
#
#	{"token": "print(", "guia": "Usa print( para mostrar el estado.", "error": "Falta la función 'print('."},
#	{"token": "\"Microondas Activo\\n\"", "guia": "Escribe \"Microondas Activo\\n\".", "error": "El mensaje exacto es \"Microondas Activo\\n\"."},
#	{"token": ")", "guia": "Cierra paréntesis.", "error": "Falta ')'."},
#	{"token": "\n", "guia": "Presiona ENTER.", "error": "Falta ENTER."},
#	
#	{"token": "print(", "guia": "Usa print( para mostrar la potencia.", "error": "Falta 'print('."},
#	{"token": "f\"Potencia: {potencia_watts}W\"", "guia": "Usa un f-string para insertar la variable.", "error": "Escribe exactamente el f-string dado."},
#	{"token": ")", "guia": "Cierra paréntesis.", "error": "Falta ')'."},
#	{"token": "\n", "guia": "Presiona ENTER para preparar el bucle.", "error": "Falta ENTER."},
#
#	{"token": "while ", "guia": "Escribe while y un espacio para iniciar el bucle.", "error": "Debes iniciar con 'while '."},
#	{"token": "tiempo", "guia": "Evalúa la variable tiempo.", "error": "La condición depende de 'tiempo'."},
#	{"token": " > ", "guia": "Usa el operador mayor que ( > ).", "error": "Usa ' > '."},
#	{"token": "0", "guia": "Asegúrate de que el tiempo sea mayor a 0.", "error": "Compara contra '0'."},
#	{"token": ":", "guia": "Cierra con dos puntos (:).", "error": "Falta ':'."},
#	{"token": "\n", "guia": "Presiona ENTER para entrar al bucle.", "error": "Falta ENTER."},
#
#	{"token": "  ", "guia": "Presiona TAB para indentar.", "error": "Falta la indentación (espacios/TAB)."},
#	{"token": "print(", "guia": "Usa print(.", "error": "Falta 'print('."},
#	{"token": "f\"Calentando... Restan: {tiempo}\"", "guia": "Muestra el tiempo restante con un f-string.", "error": "Revisa la sintaxis del f-string."},
#	{"token": ")", "guia": "Cierra paréntesis.", "error": "Falta ')'."},
#	{"token": "\n", "guia": "Presiona ENTER.", "error": "Falta ENTER."},
#
#	{"token": "  ", "guia": "Presiona TAB.", "error": "Falta indentación."},
#	{"token": "time.sleep(1)", "guia": "Detén el script un segundo con time.sleep(1).", "error": "Escribe 'time.sleep(1)'."},
#	{"token": "\n", "guia": "Presiona ENTER.", "error": "Falta ENTER."},
#
#	{"token": "  ", "guia": "Presiona TAB.", "error": "Falta indentación."},
#	{"token": "tiempo", "guia": "Llama a la variable tiempo.", "error": "Modifica 'tiempo'."},
#	{"token": " -= ", "guia": "Usa decremento ( -= ).", "error": "Usa ' -= '."},
#	{"token": "1", "guia": "Resta 1 al tiempo.", "error": "Resta '1'."},
#	{"token": "\n", "guia": "Presiona ENTER para la validación final.", "error": "Falta ENTER."},
#
#	{"token": "  ", "guia": "Presiona TAB (Nivel 1).", "error": "Falta indentación del while."},
#	{"token": "if ", "guia": "Usa if para evaluar si terminó.", "error": "Escribe 'if '."},
#	{"token": "tiempo", "guia": "Evalúa el tiempo.", "error": "La condición es sobre 'tiempo'."},
#	{"token": " == ", "guia": "Usa doble igual ( == ).", "error": "Usa ' == '."},
#	{"token": "0", "guia": "Evalúa si llegó a 0.", "error": "Compara con '0'."},
#	{"token": ":", "guia": "Cierra con dos puntos (:).", "error": "Falta ':'."},
#	{"token": "\n", "guia": "Presiona ENTER.", "error": "Falta ENTER."},
#
#	{"token": "    ", "guia": "Presiona TAB dos veces (Nivel 2).", "error": "Falta doble indentación para el if."},
#	{"token": "print(", "guia": "Usa print(.", "error": "Falta 'print('."},
#	{"token": "\"¡BIP! Comida lista.\"", "guia": "Escribe el mensaje final.", "error": "Escribe \"¡BIP! Comida lista.\""},
#	{"token": ")", "guia": "Cierra el paréntesis final.", "error": "Falta ')'."}
]

var ultimo_indice_mostrado: int = -1
var ultimo_tipo_mostrado: String = ""

func _inicializar_dispositivo() -> void:
	super()
	expected_code_solution = ""
	for paso in secuencia_microondas:
		expected_code_solution += paso["token"]

func evaluar_codigo_en_tiempo_real(codigo_pantalla: String) -> void:
	if nodo_texto_guia == null or nodo_texto_error == null: return
	
	var jugador_limpio = codigo_pantalla.replace("\r", "")
	var indice_actual = 0
	var acumulado_esperado = ""
	
	# Recorre la secuencia específica del microondas
	for i in range(secuencia_microondas.size()):
		var token_objetivo = secuencia_microondas[i]["token"]
		if jugador_limpio.begins_with(acumulado_esperado + token_objetivo):
			acumulado_esperado += token_objetivo
			indice_actual = i + 1
		else:
			break

	# CONTROL DE CONCLUSIÓN / ERROR POR EXCESO
	if indice_actual >= secuencia_microondas.size():
		var residuo_extra = jugador_limpio.substr(acumulado_esperado.length())
		if residuo_extra.strip_edges().length() > 0:
			_actualizar_dialogo_remoto(nodo_texto_error, "[color=red]Error:[/color] El script ha excedido las sentencias requeridas. Remueva caracteres adicionales.", "error", 999)
		else:
			_actualizar_dialogo_remoto(nodo_texto_guia, "¡Código del microondas estructurado con éxito! Presiona PLAY para simular su funcionamiento.", "guia", 888)
		return
		
	var residuo_jugador = jugador_limpio.substr(acumulado_esperado.length())
	var paso_actual = secuencia_microondas[indice_actual]
	
	if residuo_jugador.length() > 0:
		if not paso_actual["token"].begins_with(residuo_jugador):
			_actualizar_dialogo_remoto(nodo_texto_error, "[color=red]Error:[/color] " + paso_actual["error"], "error", indice_actual)
		else:
			_actualizar_dialogo_remoto(nodo_texto_guia, paso_actual["guia"], "guia", indice_actual)
	else:
		_actualizar_dialogo_remoto(nodo_texto_guia, paso_actual["guia"], "guia", indice_actual)

func _actualizar_dialogo_remoto(nodo_text_target: DialogGuideText, texto: String, tipo: String, indice: int) -> void:
	if ultimo_indice_mostrado == indice and ultimo_tipo_mostrado == tipo:
		return 
		
	ultimo_indice_mostrado = indice
	ultimo_tipo_mostrado = tipo
	nodo_text_target.text = texto
	DialogGuideSystem.set_dialog_text(nodo_text_target)
