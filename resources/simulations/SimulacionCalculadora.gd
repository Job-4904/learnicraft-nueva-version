class_name SimulacionCalculadora extends SimulacionBase

func ejecutar() -> void:
	if inputs.size() < 3: return
	var numero1: float = inputs[0].to_float()
	var numero2: float = inputs[1].to_float()
	var operacion: String = inputs[2].strip_edges()
	
	terminal.text += "Bienvenido a la Calculadora\n"
	var resultado: float = 0.0
	
	if dispositivo.has_node("AnimationPlayer"):
		dispositivo.get_node("AnimationPlayer").play("calculadora_procesar")
	
	match operacion:
		"+":
			resultado = numero1 + numero2
			terminal.text += "Resultado de la suma: " + str(resultado) + "\n"
		"-":
			resultado = numero1 - numero2
			terminal.text += "Resultado de la resta: " + str(resultado) + "\n"
		"*":
			resultado = numero1 * numero2
			terminal.text += "Resultado de la multiplicacion: " + str(resultado) + "\n"
		"/":
			if numero2 == 0:
				terminal.text += "Error: No se puede dividir entre cero.\n"
				if dispositivo.has_node("AnimationPlayer"):
					dispositivo.get_node("AnimationPlayer").play("calculadora_error")
			else:
				resultado = numero1 / numero2
				terminal.text += "Resultado de la division: " + str(resultado) + "\n"
		_:
			terminal.text += "Operacion no valida. Intenta con +, -, * o /.\n"
