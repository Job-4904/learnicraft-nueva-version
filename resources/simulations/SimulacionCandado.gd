class_name SimulacionCandado extends SimulacionBase

func ejecutar() -> void:
	if inputs.size() < 1: return
	var clave_correcta: String = "1234A"
	var clave_ingresada: String = inputs[0].strip_edges()
	
	if clave_ingresada == clave_correcta:
		terminal.text += "¡Clave correcta! Cerrojo retraído. Puerta ABIERTA.\n"
		if dispositivo.has_node("AnimationPlayer"):
			dispositivo.get_node("AnimationPlayer").play("candado_abrir")
	else:
		terminal.text += "Clave incorrecta. Intento fallido.\n"
		terminal.text += "¡ALERTA de seguridad! Candado bloqueado temporalmente.\n"
		if dispositivo.has_node("AnimationPlayer"):
			dispositivo.get_node("AnimationPlayer").play("candado_bloqueado")
