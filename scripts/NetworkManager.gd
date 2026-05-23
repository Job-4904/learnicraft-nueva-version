extends Node

# Configuración de red para el cliente
var client_peer: WebSocketMultiplayerPeer = WebSocketMultiplayerPeer.new()
@export var server_ip: String = "192.168.100.28" # Cambiar por IP pública en producción
@export var server_port: int = 8915

# Señal para avisarle a la interfaz (login_screen) cuando el servidor responda
signal autenticacion_procesada(exito: bool, mensaje: String, datos_jugador: Dictionary)

func _ready() -> void:
	conectar_al_servidor()

func conectar_al_servidor() -> void:
	print("Conectando al servidor central en ", server_ip, ":", server_port, "...")
	var error = client_peer.create_client("ws://" + server_ip + ":" + str(server_port))
	if error == OK:
		multiplayer.multiplayer_peer = client_peer
		print("Cliente de red inicializado en /root/NetworkManager. Esperando handshake...")
	else:
		print("Error inmediato al intentar inicializar el cliente de red: ", error)

# Funciones puente que llamará tu botón de la interfaz
func enviar_solicitud_registro(username: String, password_hasheada: String) -> void:
	if _esta_desconectado(): return
	# Enviamos de forma explícita y confiable al ID 1 (el servidor)
	rpc_id(1, "solicitar_registro", username, password_hasheada)

func enviar_solicitud_login(username: String, password_hasheada: String) -> void:
	if _esta_desconectado(): return
	# Enviamos de forma explícita y confiable al ID 1 (el servidor)
	rpc_id(1, "solicitar_login", username, password_hasheada)

func _esta_desconectado() -> bool:
	if multiplayer.multiplayer_peer == null or multiplayer.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_DISCONNECTED:
		print("Error: Sin conexión física con el servidor central.")
		return true
	return false

# --- INTERFAZ RPC (RECEPTOR DESDE EL SERVIDOR) ---
# Al estar registrado como Autoload en la raíz del proyecto, el Servidor encontrará la ruta de forma óptima

@rpc("any_peer", "reliable")
func recibir_respuesta_autenticacion(exito: bool, mensaje: String, datos_jugador: Dictionary = {}) -> void:
	# Recibimos del servidor y disparamos la señal para que la UI se entere
	autenticacion_procesada.emit(exito, mensaje, datos_jugador)

# Espejos obligatorios idénticos para que el compilador de red de Godot resuelva las salidas
@rpc("any_peer", "reliable")
func solicitar_registro(_username: String, _password_hasheada: String) -> void: pass

@rpc("any_peer", "reliable")
func solicitar_login(_username: String, _password_hasheada: String) -> void: pass
