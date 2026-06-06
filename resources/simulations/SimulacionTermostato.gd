class_name SimulacionTermostato extends SimulacionBase

func ejecutar() -> void:
	if inputs.size() < 2: return
	var temp_deseada: int = inputs[0].to_int()
	var temp_ambiente: int = inputs[1].to_int()
	
	terminal.text += "--- SISTEMA DE TERMOSTATO ACTIVO ---\n"
	
	if dispositivo.has_node("AnimationPlayer"):
		if temp_ambiente < temp_deseada:
			terminal.text += "Encendiendo la calefaccion. Hace frio.\n"
			dispositivo.get_node("AnimationPlayer").play("termostato_calentar")
		else:
			terminal.text += "Apagando la calefaccion. Temperatura ideal alcanzada.\n"
			dispositivo.get_node("AnimationPlayer").play("termostato_ideal")
