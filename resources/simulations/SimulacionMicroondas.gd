class_name SimulacionMicroondas extends SimulacionBase

func ejecutar() -> void:
	if inputs.size() < 2: return
	var potencia: int = inputs[0].to_int()
	var tiempo_segundos: int = inputs[1].to_int()
	
	terminal.text += "Iniciando cocinado a potencia: " + str(potencia) + "\n"
	terminal.text += "-> Se enciende la luz interna.\n"
	
	if dispositivo.has_node("AnimationPlayer"):
		dispositivo.get_node("AnimationPlayer").play("microondas_encender")
		
	while tiempo_segundos > 0:
		terminal.text += "Tiempo restante: " + str(tiempo_segundos) + " segundos. (Girando plato...)\n"
		tiempo_segundos -= 1
		await dispositivo.get_tree().create_timer(1.0).timeout
		
	terminal.text += "-> Se apaga la luz interna.\n"
	terminal.text += "¡BIP! ¡BIP! Tu comida está lista.\n"
	
	if dispositivo.has_node("AnimationPlayer"):
		dispositivo.get_node("AnimationPlayer").play("microondas_bip")
