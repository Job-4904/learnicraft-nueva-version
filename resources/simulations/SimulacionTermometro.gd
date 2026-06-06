class_name SimulacionTermometro extends SimulacionBase

func ejecutar() -> void:
	if inputs.size() < 2: return
	var unidades: String = inputs[0].to_upper()
	var lecturas_a_realizar: int = inputs[1].to_int()
	
	terminal.text += "Iniciando termómetro digital...\n"
	terminal.text += "----------------------------------------\n"
	
	while lecturas_a_realizar > 0:
		var temp: float = snapped(randf_range(34.0, 40.0), 0.1)
		terminal.text += "Temperatura actual: " + str(temp) + "°" + unidades + "\n"
		
		if dispositivo.has_node("AnimationPlayer"):
			if temp >= 38.0:
				terminal.text += "¡ALERTA! Fiebre detectada. -> (Encendiendo LED rojo)\n"
				terminal.text += "¡BIP! ¡BIP! (Sonido de alarma)\n"
				dispositivo.get_node("AnimationPlayer").play("termometro_fiebre")
			elif temp < 35.5:
				terminal.text += "¡ALERTA! Hipotermia detectada. -> (Encendiendo LED azul)\n"
				dispositivo.get_node("AnimationPlayer").play("termometro_hipotermia")
			else:
				terminal.text += "Temperatura normal. -> (Encendiendo LED verde)\n"
				dispositivo.get_node("AnimationPlayer").play("termometro_normal")
				
		terminal.text += "----------------------------------------\n"
		lecturas_a_realizar -= 1
		await dispositivo.get_tree().create_timer(1.5).timeout
