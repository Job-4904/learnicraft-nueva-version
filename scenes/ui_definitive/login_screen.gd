extends Control

# Referencias a los nodos de la interfaz
@onready var usuario_input = $NinePatchRect/BoxContainer/Usuario
@onready var contrasena_input = $NinePatchRect/BoxContainer/Contraseña
@onready var boton_accion = $NinePatchRect/BoxContainer/BotonAccion
@onready var boton_ir_a_registro = $NinePatchRect/BoxContainer/BotonModo
@onready var label_error = $NinePatchRect/BoxContainer/LabelError # Nodo para feedback visual

func _ready() -> void:
	# Conexión al Autoload de red
	NetworkManager.autenticacion_procesada.connect(_on_autenticacion_servidor)
	
	# Configuración de botones
	boton_accion.pressed.connect(_on_boton_entrar_pressed)
	boton_ir_a_registro.pressed.connect(_on_ir_a_registro)
	
	# Limpiamos el texto de error al iniciar
	if label_error:
		label_error.text = ""

func _on_boton_entrar_pressed() -> void:
	var username = usuario_input.text.strip_edges()
	var password = contrasena_input.text
	
	# Validación Local
	if username == "" or password == "":
		_mostrar_error("[wave]Error: Los campos no pueden \nestar vacíos.[/wave]")
		return
		
	# Si pasa los filtros, procesamos el envío
	var password_hasheada = Marshalls.utf8_to_base64(password.sha256_text())
	print("UI: Solicitando inicio de sesión...")
	NetworkManager.enviar_solicitud_login(username, password_hasheada)

func _on_ir_a_registro() -> void:
	# Cambia esto por la ruta real de tu nueva escena de registro
	get_tree().change_scene_to_file("res://scenes/ui_definitive/register_screen.tscn")

func _on_autenticacion_servidor(exito: bool, mensaje: String, datos_jugador: Dictionary) -> void:
	if exito:
		# Como estamos en Login, si el servidor devuelve ÉXITO y trae datos, entramos al juego
		if datos_jugador.size() > 0:
			print("--- [UI LOGIN: ÉXITO] --- ", mensaje)
			get_tree().change_scene_to_file("res://scenes/levels/world.tscn")
	else:
		# Si el servidor rechaza (usuario no existe o contraseña mal escrita), lo mostramos en la UI
		_mostrar_error(mensaje)

# Función auxiliar para unificar el comportamiento de los errores
func _mostrar_error(texto: String) -> void:
	print("--- [UI LOGIN: RECHAZADO] --- ", texto)
	if label_error:
		label_error.text = "\n[wave]" + texto + "[/wave]"
		label_error.modulate = Color.RED
