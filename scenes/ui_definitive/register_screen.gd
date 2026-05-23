extends Control

@onready var usuario_input = $NinePatchRect/BoxContainer/Usuario
@onready var contrasena_input = $NinePatchRect/BoxContainer/Contraseña
@onready var confirmar_contrasena_input = $NinePatchRect/BoxContainer/ConfirmarContraseña
@onready var boton_accion = $NinePatchRect/BoxContainer/BotonAccion
@onready var boton_volver_a_login = $NinePatchRect/BoxContainer/BotonModo
@onready var titulo = $NinePatchRect/BoxContainer/Titulo
@onready var label_error = $NinePatchRect/BoxContainer/LabelError # Opcional: Para mostrar alertas en la UI

func _ready() -> void:
	NetworkManager.autenticacion_procesada.connect(_on_autenticacion_servidor)
	boton_accion.pressed.connect(_on_boton_registrar_pressed)
	boton_volver_a_login.pressed.connect(_on_volver_a_login)
	
	titulo.text = "Registrar Usuario"
	boton_accion.text = "Crear Cuenta"
	boton_volver_a_login.text = " Ya tengo cuenta (Volver) "

func _on_boton_registrar_pressed() -> void:
	var username = usuario_input.text.strip_edges()
	var password = contrasena_input.text
	var confirm_password = confirmar_contrasena_input.text
	
	# Validaciones Locales (No gastan recursos de red ni de base de datos)
	if username == "" or password == "" or confirm_password == "":
		_mostrar_error("Error: Todos los campos son obligatorios.")
		return
		
	if password.length() < 6:
		_mostrar_error("Seguridad: La contraseña debe tener al menos 6 caracteres.")
		return
		
	if password != confirm_password:
		_mostrar_error("Validación: Las contraseñas no coinciden.")
		return
		
	# Si pasa los filtros, procesamos el envío
	var password_hasheada = Marshalls.utf8_to_base64(password.sha256_text())
	print("UI: Campos validados. Enviando solicitud de registro...")
	NetworkManager.enviar_solicitud_registro(username, password_hasheada)

func _on_volver_a_login() -> void:
	get_tree().change_scene_to_file("res://scenes/ui_definitive/login_screen.tscn")

func _on_autenticacion_servidor(exito: bool, mensaje: String, _datos_jugador: Dictionary) -> void:
	if exito:
		print("--- [UI REGISTRO: ÉXITO] --- ", mensaje)
		# ¡Aquí ocurre la magia! Al registrar con éxito, lo mandamos directo al login para que digite sus datos.
		get_tree().change_scene_to_file("res://scenes/ui_definitive/login_screen.tscn")
	else:
		_mostrar_error(mensaje)

func _mostrar_error(texto: String) -> void:
	print(texto)
	if label_error:
		label_error.text = texto
		label_error.modulate = Color.RED
