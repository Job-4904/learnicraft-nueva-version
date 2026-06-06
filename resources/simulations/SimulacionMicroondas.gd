class_name SimulacionMicroondas extends SimulacionBase

func ejecutar() -> void:
	# --- 1. Solicitar el Tiempo ---
	terminal.text += "Segundos a calentar: "
	# Pausamos la simulación hasta que el jugador escriba y presione ENTER
	var texto_tiempo: String = await terminal.entrada_recibida
	var tiempo: int = texto_tiempo.to_int()
	
	# --- 2. Solicitar la Potencia ---
	terminal.text += "Nivel potencia (1-10): "
	# Pausamos nuevamente para pedir el segundo dato
	var texto_potencia: String = await terminal.entrada_recibida
	var potencia_nivel: int = texto_potencia.to_int()
	
	# --- 3. Procesar Lógica de Python ---
	# Replicamos la lógica matemática del estudiante
	var potencia_watts: int = potencia_nivel * 100
	
	# Salida inicial exacta a la terminal
	terminal.text += "\nMicroondas Activo\n\n"
	terminal.text += "Potencia: " + str(potencia_watts) + "W\n"
	
	# Mantenemos las animaciones visuales que no están en el texto
	if dispositivo.has_node("AnimationPlayer"):
		dispositivo.get_node("AnimationPlayer").play("microondas_encender")
		
	# Bucle exacto al del jugador
	while tiempo > 0:
		terminal.text += "Calentando... Restan: " + str(tiempo) + "\n"
		
		# Simulamos el time.sleep(1) de Python
		await dispositivo.get_tree().create_timer(1.0).timeout 
		
		tiempo -= 1
		
		# Condición final exacta
		if tiempo == 0:
			terminal.text += "¡BIP! Comida lista.\n"
	
	# Animación de finalización
	if dispositivo.has_node("AnimationPlayer"):
		dispositivo.get_node("AnimationPlayer").play("microondas_bip")
