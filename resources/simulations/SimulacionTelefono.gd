#class_name SimulacionTelefono extends SimulacionBase
#
#func ejecutar() -> void:
	#if inputs.size() < 1: return
	#var digito_marcado: int = inputs[0].to_int()
	#
	#terminal.text += "Tono de línea... Listo para marcar.\n"
	#terminal.text += "Girando la rueda en el número: " + str(digito_marcado) + "\n"
	#
	#if dispositivo.has_node("AnimationPlayer"):
		#dispositivo.get_node("AnimationPlayer").play("telefono_girar")
	#
	#for pulsos in range(1, digito_marcado + 1):
		#terminal.text += "¡CLACK! (Pulso " + str(pulsos") + " enviado)\n"
		#await dispositivo.get_tree().create_timer(0.2).timeout
		#
	#terminal.text += "Dígito " + str(digito_marcado) + " registrado en la central.\n"
	#terminal.text += "Auricular puesto en la base. Llamada colgada.\n"
	#
	#if dispositivo.has_node("AnimationPlayer"):
		#dispositivo.get_node("AnimationPlayer").play("telefono_colgar")
