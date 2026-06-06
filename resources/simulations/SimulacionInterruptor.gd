class_name SimulacionInterruptor extends SimulacionBase

func ejecutar() -> void:
	if inputs.size() < 1: return
	# Invierte el estado inicial ingresado por el usuario
	var luz_encendida: bool = inputs[0].to_upper() == "ENCENDIDA"
	luz_encendida = not luz_encendida
	
	if dispositivo.has_node("AnimationPlayer"):
		if luz_encendida:
			terminal.text += "¡Clic! Foco encendido. Habitación iluminada.\n"
			dispositivo.get_node("AnimationPlayer").play("interruptor_on")
		else:
			terminal.text += "¡Clic! Foco apagado. Habitación a oscuras.\n"
			dispositivo.get_node("AnimationPlayer").play("interruptor_off")
