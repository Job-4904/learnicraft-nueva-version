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
		_mostrar_feedback("Error: Los campos no pueden \nestar vacíos.", false)
		return
		
	# Si pasa los filtros, procesamos el envío
	var password_hasheada = Marshalls.utf8_to_base64(password.sha256_text())
	print("UI: Solicitando inicio de sesión...")
	NetworkManager.enviar_solicitud_login(username, password_hasheada)

func _on_ir_a_registro() -> void:
	get_tree().change_scene_to_file("res://scenes/ui_definitive/register_screen.tscn")

# Añadimos async mediante el uso de await interno
func _on_autenticacion_servidor(exito: bool, mensaje: String, datos_jugador: Dictionary) -> void:
	if exito:
		if datos_jugador.size() > 0:
			print("--- [UI LOGIN: ÉXITO] --- ", mensaje)
			# Desactivamos el botón para evitar que el usuario vuelva a clickear mientras espera
			boton_accion.disabled = true
			
			# Mostramos el mensaje de éxito en verde
			_mostrar_feedback("¡Inicio de sesión correcto! Accediendo...", true)
			
			# ESPERA CRÍTICA: Pausa la ejecución de esta función por 2 segundos antes de cambiar de escena
			await get_tree().create_timer(2.0).timeout
			
			# ¡Aquí es donde apagamos la música global para que no suene en el mapa!
			MusicMenu.apagar_musica()
			
			get_tree().change_scene_to_file("res://scenes/levels/world.tscn")
	else:
		# Si el servidor rechaza, lo mostramos en la UI en rojo
		_mostrar_feedback(mensaje, false)

# Función unificada para errores (Rojo) y éxitos (Verde)
func _mostrar_feedback(texto: String, es_exito: bool) -> void:
	if label_error:
		label_error.text = "\n[wave]" + texto + "[/wave]"
		if es_exito:
			label_error.modulate = Color.GREEN
			print("--- [UI FEEDBACK: ÉXITO] --- ", texto)
		else:
			label_error.modulate = Color.RED
			print("--- [UI FEEDBACK: RECHAZADO] --- ", texto)
