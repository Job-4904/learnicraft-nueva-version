class_name SimulacionVentilador extends SimulacionBase

func ejecutar() -> void:
	if inputs.size() < 2: return
	var velocidad: int = inputs[0].to_int()
	var oscilar: String = inputs[1].to_upper()
	
	if velocidad > 0:
		terminal.text += "Ventilador encendido a velocidad: " + str(velocidad) + "\n"
		
		if dispositivo.has_node("AnimationPlayer"):
			if oscilar == "SI" or oscilar == "TRUE":
				terminal.text += "El ventilador está girando de izquierda a derecha.\n"
				dispositivo.get_node("AnimationPlayer").play("ventilador_oscilar_vel_" + str(velocidad))
			else:
				terminal.text += "El ventilador está fijo en una posicion.\n"
				dispositivo.get_node("AnimationPlayer").play("ventilador_fijo_vel_" + str(velocidad))
	else:
		terminal.text += "El ventilador está apagado.\n"
		if dispositivo.has_node("AnimationPlayer"):
			dispositivo.get_node("AnimationPlayer").play("ventilador_apagado")
