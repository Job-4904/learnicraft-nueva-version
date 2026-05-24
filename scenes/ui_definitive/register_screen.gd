extends Control

@onready var usuario_input = $NinePatchRect/BoxContainer/Usuario
@onready var contrasena_input = $NinePatchRect/BoxContainer/Contraseña
@onready var confirmar_contrasena_input = $NinePatchRect/BoxContainer/ConfirmarContraseña
@onready var boton_accion = $NinePatchRect/BoxContainer/BotonAccion
@onready var boton_volver_a_login = $NinePatchRect/BoxContainer/BotonModo
@onready var label_error = $NinePatchRect/BoxContainer/LabelError # Para mostrar alertas en la UI

func _ready() -> void:
	NetworkManager.autenticacion_procesada.connect(_on_autenticacion_servidor)
	boton_accion.pressed.connect(_on_boton_registrar_pressed)
	boton_volver_a_login.pressed.connect(_on_volver_a_login)
	
	if label_error:
		label_error.text = ""

func _on_boton_registrar_pressed() -> void:
	var username = usuario_input.text.strip_edges()
	var password = contrasena_input.text
	var confirm_password = confirmar_contrasena_input.text
	
	# Validaciones Locales
	if username == "" or password == "" or confirm_password == "":
		_mostrar_feedback("Error: Todos los campos \nson obligatorios.", false)
		return
		
	if password.length() < 6:
		_mostrar_feedback("La contraseña debe tener \nal menos 6 caracteres.", false)
		return
		
	if password != confirm_password:
		_mostrar_feedback("Las contraseñas no coinciden.", false)
		return
		
	# Si pasa los filtros, procesamos el envío
	var password_hasheada = Marshalls.utf8_to_base64(password.sha256_text())
	print("UI: Campos validados. Enviando solicitud de registro...")
	NetworkManager.enviar_solicitud_registro(username, password_hasheada)

func _on_volver_a_login() -> void:
	get_tree().change_scene_to_file("res://scenes/ui_definitive/login_screen.tscn")

# Añadimos la espera asíncrona antes de regresar al login
func _on_autenticacion_servidor(exito: bool, mensaje: String, _datos_jugador: Dictionary) -> void:
	if exito:
		print("--- [UI REGISTRO: ÉXITO] --- ", mensaje)
		# Desactivamos el botón para evitar doble envío durante la animación de espera
		boton_accion.disabled = true
		
		# Mostramos el mensaje en verde (puedes usar el 'mensaje' que viene del servidor o uno personalizado)
		_mostrar_feedback("¡Registro exitoso! Redirigiendo al Login", true)
		
		# ESPERA CRÍTICA: Espera 2.5 segundos para que el jugador lea el texto verde antes de cambiar
		await get_tree().create_timer(2.5).timeout
		
		get_tree().change_scene_to_file("res://scenes/ui_definitive/login_screen.tscn")
	else:
		_mostrar_feedback(mensaje, false)

# Función unificada para manejar el feedback visual
func _mostrar_feedback(texto: String, es_exito: bool) -> void:
	if label_error:
		label_error.text = "[wave]" + texto + "[/wave]"
		if es_exito:
			label_error.modulate = Color.GREEN
		else:
			label_error.modulate = Color.RED
