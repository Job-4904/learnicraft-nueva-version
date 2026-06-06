class_name SimulacionReloj extends SimulacionBase

func ejecutar() -> void:
	var horas: int = 0
	var minutos: int = 0
	var segundos: int = 0
	
	# Al no pasarle un tercer parámetro, "Reloj Activo" se escribirá lento y detallado (0.04s)
	await terminal.escribir_linea_terminal("Reloj Activo\n")
	
	var animador_interfaz: AnimationPlayer = null
	if is_instance_valid(terminal) and terminal.has_node("AnimationPlayer"):
		animador_interfaz = terminal.get_node("AnimationPlayer") as AnimationPlayer

	while true:
		if not is_instance_valid(terminal) or not is_instance_valid(dispositivo):
			return
			
		var h_str = str(horas).pad_zeros(2)
		var m_str = str(minutos).pad_zeros(2)
		var s_str = str(segundos).pad_zeros(2)
		
		# ⚡ CLAVE: Añadimos '0.015' como tercer parámetro. 
		# Esto fuerza a que la línea de actualización horaria mantenga su efecto typewriter pero de forma súper veloz.
		await terminal.escribir_linea_terminal("Hora Base [color=aquamarine]" + h_str + ":" + m_str + ":" + s_str + "[/color]", true, 0.001)
		
		if animador_interfaz and animador_interfaz.has_animation("reloj_tick"):
			animador_interfaz.play("reloj_tick")
			
		# Espera rigurosa de 1.0 segundo entre ciclos
		await get_tree().create_timer(1.0).timeout
		
		# Incremento del tiempo
		segundos += 1
		if segundos == 60:
			segundos = 0
			minutos += 1
		if minutos == 60:
			minutos = 0
			horas += 1
		if horas == 24:
			horas = 0
