class_name SimulacionLavavajillas extends SimulacionBase

func ejecutar() -> void:
	if inputs.size() < 2: return
	var pastilla_detergente: bool = inputs[0].to_upper() == "SI"
	var minutos_restantes: int = inputs[1].to_int()
	
	terminal.text += "Ciclo de lavado iniciado.\n"
	if not pastilla_detergente:
		terminal.text += "Advertencia: Lavando solo con agua (sin jabón).\n"
		
	terminal.text += "Paso 1: Llenando tanque y calentando agua...\n"
	terminal.text += "Paso 2: Rociando agua a alta presión...\n"
	
	if dispositivo.has_node("AnimationPlayer"):
		dispositivo.get_node("AnimationPlayer").play("lavavajillas_lavando")
		
	while minutos_restantes > 0:
		terminal.text += "Lavando... Tiempo restante: " + str(minutos_restantes) + " min.\n"
		minutos_restantes -= 15
		await dispositivo.get_tree().create_timer(1.0).timeout
		
	terminal.text += "Paso 3: Drenando agua sucia...\n"
	terminal.text += "Paso 4: Secado por calor activado.\n"
	terminal.text += "¡Proceso terminado! Vajilla limpia.\n"
	
	if dispositivo.has_node("AnimationPlayer"):
		dispositivo.get_node("AnimationPlayer").play("lavavajillas_limpio")
