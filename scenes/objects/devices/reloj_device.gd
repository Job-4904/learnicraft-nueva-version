@warning_ignore("missing_tool")
extends ProgrammableDevice

@export_category("Configuración de Simulación")
@export var script_simulacion: Script

var secuencia_reloj: Array[Dictionary] = [
	{"token": "import", "guia": "Escribe la palabra import para iniciar la importación.", "error": "Debes escribir import porque es lo primero que se indica."},
	{"token": "time", "guia": "Muy bien, ahora escribe time para importar la librería de tiempo.", "error": "Debes escribir time pegado a import para completar la librería correcta."},
	{"token": "\n", "guia": "Presiona ENTER para bajar a la siguiente línea.", "error": "Falta presionar ENTER para iniciar una nueva línea de código."},
	
	{"token": "horas", "guia": "Declara la variable horas.", "error": "Debes llamar obligatoriamente 'horas' a la primera variable."},
	{"token": "=", "guia": "Coloca el signo igual (=) para asignar un valor.", "error": "Olvidaste colocar el signo igual (=) para asignar el valor."},
	{"token": "23", "guia": "Asígnale el valor estándar de 23.", "error": "Debes obligatoriamente asignarle 23 a las horas para este ejercicio."},
	{"token": "\n", "guia": "Presiona ENTER para avanzar a la siguiente línea.", "error": "Falta presionar ENTER después de asignar las horas."},
	
	{"token": "minutos", "guia": "Declara la variable minutos para el reloj.", "error": "La segunda variable debe ser obligatoriamente 'minutos'."},
	{"token": "=", "guia": "Coloca el signo igual (=) para los minutos.", "error": "Falta el signo igual (=) para asignar los minutos."},
	{"token": "59", "guia": "Asígnale 59 a los minutos.", "error": "Debes inicializar los minutos en 59."},
	{"token": "\n", "guia": "Presiona ENTER para ir a la siguiente línea.", "error": "Falta presionar ENTER después de asignar los minutos."},
	
	{"token": "segundos", "guia": "Declara la variable segundos.", "error": "La tercera variable debe llamarse 'segundos'."},
	{"token": "=", "guia": "Coloca el signo igual (=) para los segundos.", "error": "Falta el signo igual (=) para asignar los segundos."},
	{"token": "56", "guia": "Asígnale 56 a los segundos.", "error": "Debes inicializar los segundos en 56."},
	{"token": "\n", "guia": "Presiona ENTER para bajar a la sección de impresión.", "error": "Falta presionar ENTER después de asignar los segundos."},
	
	{"token": "print", "guia": "Escribe print para mostrar el mensaje inicial en pantalla.", "error": "Debes usar la función 'print' aquí."},
	{"token": "(", "guia": "Abre paréntesis para la función print.", "error": "Falta abrir el paréntesis '(' para la función."},
	{"token": "\"Reloj Activo\\n\"", "guia": "Inserta el bloque de texto \"Reloj Activo\\n\".", "error": "El mensaje debe ser exactamente el bloque \"Reloj Activo\\n\"."},
	{"token": ")", "guia": "Cierra el paréntesis del print.", "error": "Falta cerrar el paréntesis ')' del mensaje inicial."},
	{"token": "\n", "guia": "Presiona ENTER para preparar el bucle principal.", "error": "Falta presionar ENTER después de cerrar el print inicial."},
	
	{"token": "while", "guia": "Inicia el bucle de control escribiendo while.", "error": "Debes crear un bucle usando la palabra clave 'while'."},
	{"token": "True", "guia": "Escribe True para que el bucle se ejecute indefinidamente.", "error": "El bucle debe ser infinito, escribe 'True' con T mayúscula."},
	{"token": ":", "guia": "Coloca los dos puntos (:) al final de la condición del while.", "error": "Faltan los dos puntos ':' al final de la condición del while."},
	{"token": "\n", "guia": "Presiona ENTER para ingresar al bloque interno del bucle.", "error": "Falta presionar ENTER después de los dos puntos del while."},
	
	{"token": "  ", "guia": "Presiona la tecla TAB para indentar el bloque del bucle.", "error": "Falta indentar el bloque presionando TAB."},
	{"token": "print", "guia": "Usa print para mostrar la actualización de la hora.", "error": "Debes usar 'print' dentro del bucle."},
	{"token": "(", "guia": "Abre paréntesis para este nuevo print.", "error": "Falta abrir el paréntesis '(' del print dinámico."},
	
	{"token": "f\"Hora Base ", "guia": "Inicia la cadena formateada escribiendo la letra f y abriendo comillas con el texto 'Hora Base '.", "error": "Debes iniciar la estructura con f\"Hora Base "},
	{"token": "{", "guia": "Abre llaves '{' para incrustar la variable de las horas.", "error": "Falta abrir la llave '{' para las horas."},
	{"token": "horas", "guia": "Escribe la variable 'horas' dentro de las llaves.", "error": "La primera variable formateada debe ser 'horas'."},
	{"token": ":", "guia": "Coloca dos puntos (:) internos para deﬁnir el formato de visualización.", "error": "Faltan los dos puntos ':' de conﬁguración dentro de las llaves."},
	{"token": "02d", "guia": "Escribe '02d' para forzar a que las horas muestren siempre dos dígitos.", "error": "Falta el formato numérico '02d' para las horas."},
	{"token": "}", "guia": "Cierra las llaves '}' de la sección de las horas.", "error": "Debes cerrar la llave '}' de las horas."},
	
	{"token": ":", "guia": "Coloca el separador de dos puntos (:) externo que dividirá las horas de los minutos.", "error": "Falta colocar el carácter ':' divisor fuera de las llaves."},
	
	{"token": "{", "guia": "Abre llaves '{' para la variable de los minutos.", "error": "Falta abrir la llave '{' para los minutos."},
	{"token": "minutos", "guia": "Escribe la variable 'minutos' dentro de las llaves.", "error": "La segunda variable formateada debe ser 'minutos'."},
	{"token": ":", "guia": "Coloca dos puntos (:) internos para el formato de los minutos.", "error": "Faltan los dos puntos ':' de conﬁguración interna para los minutos."},
	{"token": "02d", "guia": "Escribe '02d' para asegurar dos dígitos en los minutos.", "error": "Falta el formato numérico '02d' para los minutos."},
	{"token": "}", "guia": "Cierra las llaves '}' correspondientes a los minutos.", "error": "Debes cerrar la llave '}' de los minutos."},
	
	{"token": ":", "guia": "Coloca el separador de dos puntos (:) externo que dividirá los minutos de los segundos.", "error": "Falta colocar el carácter ':' divisor antes de los segundos."},
	
	{"token": "{", "guia": "Abre llaves '{' para la variable de los segundos.", "error": "Falta abrir la llave '{' para los segundos."},
	{"token": "segundos", "guia": "Escribe la variable 'segundos' dentro de este último bloque.", "error": "La tercera variable formateada debe ser 'segundos'."},
	{"token": ":", "guia": "Coloca dos puntos (:) internos para conﬁgurar los segundos.", "error": "Faltan los dos puntos ':' de conﬁguración interna para los segundos."},
	{"token": "02d", "guia": "Escribe '02d' para el formato de los segundos.", "error": "Falta el formato numérico '02d' para los segundos."},
	{"token": "}", "guia": "Cierra las llaves '}' de la sección de los segundos.", "error": "Debes cerrar la llave '}' de los segundos."},
	{"token": "\"", "guia": "Cierra las comillas de la cadena de texto formateada.", "error": "Falta cerrar las comillas '\"' al ﬁnal del string."},
	
	{"token": ")", "guia": "Cierra el paréntesis de la función print.", "error": "Falta cerrar el paréntesis ')' del print de la hora."},
	{"token": "\n", "guia": "Presiona ENTER para pasar a la instrucción de pausa.", "error": "Falta presionar ENTER para ir a la siguiente instrucción."},
	
	{"token": "  ", "guia": "Presiona la tecla TAB para mantener la línea indentada.", "error": "Falta indentar la línea con TAB antes de usar la librería time."},
	{"token": "time", "guia": "Llama a la librería time para pausar la ejecución.", "error": "Debes usar 'time' antes de mandar a dormir el código."},
	{"token": ".", "guia": "Coloca un punto (.) para acceder al método interno de time.", "error": "Falta el punto '.' después de time."},
	{"token": "sleep", "guia": "Usa la función sleep para generar el retraso.", "error": "La función para detener el tiempo un instante es 'sleep'."},
	{"token": "(", "guia": "Abre paréntesis para pasar los segundos al sleep.", "error": "Falta abrir el paréntesis '(' para el sleep."},
	{"token": "1", "guia": "Pon un 1 para indicarle que espere un segundo.", "error": "Debes indicarle al sleep que espere exactamente '1' segundo."},
	{"token": ")", "guia": "Cierra el paréntesis del sleep.", "error": "Falta cerrar el paréntesis ')' del sleep."},
	{"token": "\n", "guia": "Presiona ENTER para proceder con el incremento del tiempo.", "error": "Falta presionar ENTER después del sleep."},
	
	{"token": "  ", "guia": "Presiona la tecla TAB para mantener la jeraquía de código.", "error": "Falta añadir la indentación con TAB antes de alterar los segundos."},
	{"token": "segundos", "guia": "Es hora de actualizar el tiempo, escribe segundos.", "error": "Debes modificar la variable 'segundos'."},
	{"token": "+=", "guia": "Usa el operador += para sumar el segundo transcurrido.", "error": "Usa el operador incremental '+='."},
	{"token": "1", "guia": "Suma exactamente 1 a la variable segundos.", "error": "Debes sumarle exactamente '1' a los segundos."},
	{"token": "\n", "guia": "Presiona ENTER para evaluar el límite de los segundos.", "error": "Falta presionar ENTER después de aumentar los segundos."},
	
	{"token": "  ", "guia": "Presiona la tecla TAB para iniciar la estructura condicional.", "error": "Falta indentar la instrucción con TAB."},
	{"token": "if", "guia": "Crea una condición con if para limitar los segundos.", "error": "Usa un 'if' para comprobar los segundos."},
	{"token": "segundos", "guia": "Escribe la variable segundos dentro de la evaluación.", "error": "La condición debe evaluar la variable 'segundos'."},
	{"token": "==", "guia": "Usa el operador de comparación ==.", "error": "Debes usar '==' para validar igualdad."},
	{"token": "60", "guia": "Compara si los segundos llegaron al límite de 60.", "error": "Debes comprobar si los segundos llegaron a 60."},
	{"token": ":", "guia": "Coloca los dos puntos (:) para cerrar el if.", "error": "Faltan los dos puntos ':' al final de la condición del if."},
	{"token": "\n", "guia": "Presiona ENTER para definir el reinicio de los segundos.", "error": "Falta presionar ENTER tras los dos puntos de la condición."},
	
	{"token": "  ", "guia": "Presiona TAB (nivel 1 del while) para la estructura de bloques.", "error": "Falta la primera indentación TAB de este bloque."},
	{"token": "  ", "guia": "Presiona TAB otra vez (nivel 2 del if) para entrar al condicional.", "error": "Falta la segunda indentación TAB (Anidación interna del if)."},
	{"token": "segundos", "guia": "Dentro del if, llama a segundos para restaurar su valor.", "error": "Debes modificar la variable 'segundos' aquí dentro."},
	{"token": "=", "guia": "Usa el signo igual (=) para asignación directa.", "error": "Usa '=' para resetear el valor."},
	{"token": "0", "guia": "Asigna 0 para reiniciar el ciclo de segundos.", "error": "Los segundos deben volver a '0'."},
	{"token": "\n", "guia": "Presiona ENTER para pasar al incremento de minutos.", "error": "Falta presionar ENTER después de resetear segundos."},
	
	{"token": "  ", "guia": "Presiona TAB (nivel 1 del while) para continuar en el bloque principal.", "error": "Falta la primera indentación TAB en la línea de minutos."},
	{"token": "  ", "guia": "Presiona TAB otra vez (nivel 2 del if) para programar la consecuencia.", "error": "Falta la segunda indentación TAB para minutos."},
	{"token": "minutos", "guia": "Ahora debes incrementar la variable minutos.", "error": "Debes modificar la variable 'minutos'."},
	{"token": "+=", "guia": "Usa el operador += para aumentar los minutos.", "error": "Usa '+=' para sumar."},
	{"token": "1", "guia": "Suma 1 a los minutos.", "error": "Debes sumarle '1' a los minutos."},
	{"token": "\n", "guia": "Presiona ENTER para verificar el límite de los minutos.", "error": "Falta presionar ENTER tras actualizar los minutos."},
	
	{"token": "  ", "guia": "Presiona la tecla TAB para declarar la condición de minutos.", "error": "Falta la indentación TAB reglamentaria."},
	{"token": "if", "guia": "Crea otro bloque condicional con if para los minutos.", "error": "Usa un 'if' para comprobar los minutos."},
	{"token": "minutos", "guia": "Escribe la variable minutos en la condición.", "error": "La condición debe evaluar la variable 'minutos'."},
	{"token": "==", "guia": "Usa el comparador de igualdad ==.", "error": "Usa '==' para comparar de forma estricta."},
	{"token": "60", "guia": "Compara si los minutos alcanzaron el valor de 60.", "error": "Debes comprobar si los minutos llegaron a 60."},
	{"token": ":", "guia": "Coloca los dos puntos (:) finales de este if.", "error": "Faltan los dos puntos ':'."},
	{"token": "\n", "guia": "Presiona ENTER para definir las consecuencias de los minutos.", "error": "Falta presionar ENTER tras los dos puntos."},
	
	{"token": "  ", "guia": "Presiona TAB (primer nivel) antes de reiniciar los minutos.", "error": "Falta el primer TAB reglamentario."},
	{"token": "  ", "guia": "Presiona TAB otra vez (segundo nivel) para entrar al bloque del if.", "error": "Falta el segundo TAB para resetear minutos."},
	{"token": "minutos", "guia": "Reinicia la variable minutos.", "error": "Debes modificar la variable 'minutos' aquí dentro."},
	{"token": "=", "guia": "Usa el signo igual (=) para asignar.", "error": "Falta el signo '=' de asignación."},
	{"token": "0", "guia": "Asigna 0 a los minutos.", "error": "Los minutos deben reiniciarse a '0'."},
	{"token": "\n", "guia": "Presiona ENTER para pasar a actualizar las horas.", "error": "Falta presionar ENTER después de resetear minutos."},
	
	{"token": "  ", "guia": "Presiona TAB (primer nivel) en la línea de las horas.", "error": "Falta el primer TAB en la línea de horas."},
	{"token": "  ", "guia": "Presiona TAB otra vez (segundo nivel) para mantener el bloque.", "error": "Falta el segundo TAB para actualizar horas."},
	{"token": "horas", "guia": "Incrementa el valor de las horas.", "error": "Debes modificar la variable 'horas'."},
	{"token": "+=", "guia": "Usa el operador += para sumar.", "error": "Usa '+=' para el incremento."},
	{"token": "1", "guia": "Suma 1 a las horas.", "error": "Suma '1' a las horas."},
	{"token": "\n", "guia": "Presiona ENTER para evaluar el límite del formato de 24 horas.", "error": "Falta presionar ENTER tras actualizar las horas."},
	
	{"token": "  ", "guia": "Presiona la tecla TAB para evaluar la última condición.", "error": "Falta la indentación TAB antes del condicional de horas."},
	{"token": "if", "guia": "Crea el último bloque condicional con un if para las horas.", "error": "Usa un 'if' para evaluar las horas."},
	{"token": "horas", "guia": "Escribe la variable horas.", "error": "Evalúa la variable 'horas'."},
	{"token": "==", "guia": "Compara con el operador de igualdad ==.", "error": "Usa '==' para comparar."},
	{"token": "24", "guia": "Compara si las horas llegaron a 24.", "error": "Debes comprobar si el valor llegó a 24."},
	{"token": ":", "guia": "Coloca los dos puntos (:) finales de la condición.", "error": "Faltan los dos puntos ':' del if."},
	{"token": "\n", "guia": "Presiona ENTER para programar el reinicio total diario.", "error": "Falta presionar ENTER tras los dos puntos de la condición de horas."},
	
	{"token": "  ", "guia": "Presiona TAB (primer nivel) antes de reiniciar las horas.", "error": "Falta el primer TAB en el reseteo de horas."},
	{"token": "  ", "guia": "Presiona TAB de nuevo (segundo nivel) para entrar al bloque final.", "error": "Falta el segundo TAB en el reseteo de horas."},
	{"token": "horas", "guia": "Reinicia el contador de horas.", "error": "Modifica la variable 'horas'."},
	{"token": "=", "guia": "Usa el signo igual (=) para asignar el nuevo valor.", "error": "Usa '=' para guardar el cambio."},
	{"token": "0", "guia": "Asigna 0 para completar el script de simulación.", "error": "Las horas deben volver a '0'."}
]

var ultimo_indice_mostrado: int = -1
var ultimo_tipo_mostrado: String = ""

func _inicializar_dispositivo() -> void:
	super()
	expected_code_solution = ""
	for paso in secuencia_reloj:
		expected_code_solution += paso["token"]

func evaluar_codigo_en_tiempo_real(codigo_pantalla: String) -> void:
	if nodo_texto_guia == null or nodo_texto_error == null: return
	
	# 🛡️ CONTROL SEGURO: Usamos el estado del Manager directamente para evitar que bloquee el cambio de interfaz
	if DeviceTutorialManager.activo:
		return

	# NORMALIZACIÓN ABSOLUTA DE CARACTERES
	var jugador_limpio = codigo_pantalla.replace("\r\n", "\n").replace("\r", "\n")
	jugador_limpio = jugador_limpio.replace(" ", " ") 
	jugador_limpio = jugador_limpio.replace("\t", "  ") 
	
	var indice_actual = 0
	var acumulado_esperado = ""
	
	for i in range(secuencia_reloj.size()):
		var token_objetivo = secuencia_reloj[i]["token"]
		if jugador_limpio.begins_with(acumulado_esperado + token_objetivo):
			acumulado_esperado += token_objetivo
			indice_actual = i + 1
		else:
			break

	# --- BLOQUE DE PRINT DE DIAGNÓSTICO EN CONSOLA ---
	if indice_actual < secuencia_reloj.size():
		var paso_fallido = secuencia_reloj[indice_actual]
		var token_esperado = paso_fallido["token"]
		var longitud_leida = acumulado_esperado.length()
		var lo_que_escribio_el_jugador = jugador_limpio.substr(longitud_leida)
		
		if token_esperado.strip_edges() == "" or lo_que_escribio_el_jugador.begins_with(" "):
			print("\n=== [DIAGNÓSTICO DE TABULACIÓN] ===")
			print("Índice de la secuencia roto: ", indice_actual)
			print("Token esperado por el juego: '", token_esperado.replace("\n", "\\n"), "'")
			print("Lo que el jugador mandó en esa posición: '", lo_que_escribio_el_jugador.left(10).replace("\n", "\\n"), "...'")
			
			var bytes_esperados = []
			for c in token_esperado: bytes_esperados.append(c.unicode_at(0))
			print("Códigos Unicode Esperados: ", bytes_esperados)
			
			var bytes_jugador = []
			var max_analisis = min(lo_que_escribio_el_jugador.length(), max(1, token_esperado.length() + 2))
			for idx in range(max_analisis): bytes_jugador.append(lo_que_escribio_el_jugador.unicode_at(idx))
			print("Códigos Unicode Recibidos del Jugador: ", bytes_jugador)
			print("===================================\n")
	# -------------------------------------------------

	if indice_actual >= secuencia_reloj.size():
		var residuo_extra = jugador_limpio.substr(acumulado_esperado.length())
		if residuo_extra.strip_edges().length() > 0:
			_actualizar_dialogo_remoto(nodo_texto_error, "[color=red]Error:[/color] El script ha excedido las sentencias requeridas para su correcta ejecución. Por favor, remueva los caracteres o líneas adicionales para mantener la integridad del programa original.", "error", 999)
		else:
			_actualizar_dialogo_remoto(nodo_texto_guia, "¡Código perfecto! Presiona PLAY para compilar e iniciar el reloj. Recuerda que podrás volver a abrir este panel y consultar tu código estructurado cuando lo desees.", "guia", 888)
		return
		
	var residuo_jugador = jugador_limpio.substr(acumulado_esperado.length())
	var paso_actual = secuencia_reloj[indice_actual]
	
	if residuo_jugador.length() > 0:
		if not paso_actual["token"].begins_with(residuo_jugador):
			_actualizar_dialogo_remoto(nodo_texto_error, "[color=red]Error:[/color] " + paso_actual["error"], "error", indice_actual)
		else:
			_actualizar_dialogo_remoto(nodo_texto_guia, paso_actual["guia"], "guia", indice_actual)
	else:
		_actualizar_dialogo_remoto(nodo_texto_guia, paso_actual["guia"], "guia", indice_actual)

func _actualizar_dialogo_remoto(nodo_text_target: DialogGuideText, texto: String, tipo: String, indice: int) -> void:
	if ultimo_indice_mostrado == indice and ultimo_tipo_mostrado == tipo:
		# Si se intenta refrescar el mismo estado pero el diálogo se desactivó internamente, lo despertamos
		if is_inside_tree() and get_tree().root.has_node("DialogGuideSystem"):
			var system = get_tree().root.get_node("DialogGuideSystem")
			if system.get("is_active") == false:
				nodo_text_target.text = texto
				system.show_dialog([nodo_text_target])
		return 
		
	ultimo_indice_mostrado = indice
	ultimo_tipo_mostrado = tipo
	nodo_text_target.text = texto
	
	if is_inside_tree() and get_tree().root.has_node("DialogGuideSystem"):
		var system = get_tree().root.get_node("DialogGuideSystem")
		# 🌟 EVITA EL BUG "NAME": Si el diálogo se cerró o se reinició por defecto, usamos 'show_dialog'
		# para inicializarlo correctamente con su configuración, avatares y estilos limpios.
		if system.get("is_active") == false:
			system.show_dialog([nodo_text_target])
		else:
			system.set_dialog_text(nodo_text_target)
