extends Node

# --- CONFIGURACIÓN DE RED UNIFICADA ---
var client_peer: WebSocketMultiplayerPeer = WebSocketMultiplayerPeer.new()

@export var server_ip: String =  "192.168.100.28"           #"127.0.0.1"
@export var login_port: int = 8915
@export var game_port: int = 8910

# Señales para notificar a las diferentes interfaces (UI)
signal autenticacion_procesada(exito: bool, mensaje: String, datos_jugador: Dictionary)
signal conexion_partida_lista()

func _ready() -> void:
	# DETECCIÓN AUTOMÁTICA DE IP PARA CLIENTES WEB (¡Ahora global!)
	if OS.has_feature("web"):
		if JavaScriptBridge.has_method("eval"):
			var web_ip = JavaScriptBridge.eval("window.location.hostname")
			if web_ip and web_ip != "":
				server_ip = web_ip
				print("SISTEMA RED CENTRAL: IP detectada automáticamente desde el navegador -> ", server_ip)

	# Conectamos las señales del sistema de alto nivel de Godot al gestor único
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)

	# Conexión automática inicial al servidor central de logins
	conectar_al_login()

# --- GESTIÓN DE CANALES (PUERTOS) ---

func conectar_al_login() -> void:
	print("SISTEMA RED CENTRAL: Conectando al servidor de autenticación en ", server_ip, ":", login_port, "...")
	var error = client_peer.create_client("ws://" + server_ip + ":" + str(login_port))
	if error == OK:
		multiplayer.multiplayer_peer = client_peer
		print("SISTEMA RED CENTRAL: Esperando handshake del login...")
	else:
		print("SISTEMA RED CENTRAL [ERROR]: Fallo al conectar con autenticación: ", error)

# Esta función la llamará el botón "Join" de tu interfaz de partida
func cambiar_a_puerto_partida(ip_manual: String = "") -> void:
	if ip_manual != "":
		server_ip = ip_manual

	print("SISTEMA RED CENTRAL: Cerrando canal de login y migrando a puerto de partida...")
	
	# Limpiamos el peer anterior de forma segura
	if multiplayer.multiplayer_peer:
		multiplayer.multiplayer_peer.close()
	
	client_peer = WebSocketMultiplayerPeer.new()
	var url_partida = "ws://" + server_ip + ":" + str(game_port)
	print("SISTEMA RED CENTRAL: Conectando a la partida en: ", url_partida)
	
	var error = client_peer.create_client(url_partida)
	if error == OK:
		multiplayer.multiplayer_peer = client_peer
	else:
		print("SISTEMA RED CENTRAL [ERROR]: No se pudo conectar a la partida: ", error)

# Esta función la llamará tu servidor dedicado o tu modo Host
func levantar_servidor_partida() -> void:
	var server_peer = WebSocketMultiplayerPeer.new()
	var error = server_peer.create_server(game_port)
	if error == OK:
		multiplayer.multiplayer_peer = server_peer
		print("SISTEMA RED CENTRAL: Servidor de juego levantado en puerto ", game_port)
	else:
		print("SISTEMA RED CENTRAL [ERROR]: Imposible abrir servidor en puerto ", game_port)

# --- CORRECCIÓN DE LLAMADAS PUENTE ---

func enviar_solicitud_registro(username: String, password_hasheada: String) -> void:
	if _esta_desconectado(): return
	rpc_id(1, "solicitar_registro", username, password_hasheada)

func enviar_solicitud_login(username: String, password_hasheada: String) -> void:
	if _esta_desconectado(): return
	rpc_id(1, "solicitar_login", username, password_hasheada)

func _esta_desconectado() -> bool:
	if multiplayer.multiplayer_peer == null or multiplayer.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_DISCONNECTED:
		print("SISTEMA RED CENTRAL [ERROR]: Sin conexión con el servidor.")
		return true
	return false

# --- SEÑALES DEL MUNDO / MULTIJUGADOR ---

func _on_peer_connected(id: int) -> void:
	print("SISTEMA RED CENTRAL: Jugador detectado en la partida con ID: ", id)

func _on_peer_disconnected(id: int) -> void:
	print("SISTEMA RED CENTRAL: Jugador saliendo de la partida con ID: ", id)
	if GameManager.Players.has(id):
		GameManager.Players.erase(id)

func _on_connected_to_server() -> void:
	print("SISTEMA RED CENTRAL: ¡Handshake de red exitoso con el Host!")
	conexion_partida_lista.emit()

func _on_connection_failed() -> void:
	print("SISTEMA RED CENTRAL [ERROR]: El navegador rechazó el Handshake.")

# --- COMPARTIMIENTO DE DATOS (RPCs) ---

@rpc("any_peer", "reliable")
func SendPlayerInformation(player_name: String, id: int, skin_idx: int) -> void:
	if not GameManager.Players.has(id):
		GameManager.Players[id] = {
			"name" : player_name,
			"id" : id,
			"score": 0,
			"skin_index": skin_idx
		}
	if multiplayer.is_server():
		for i in GameManager.Players:
			SendPlayerInformation.rpc(GameManager.Players[i].name, i, GameManager.Players[i].skin_index)

@rpc("any_peer", "reliable")
func recibir_respuesta_autenticacion(exito: bool, mensaje: String, datos_jugador: Dictionary = {}) -> void:
	# CORREGIDO: Ahora el nombre de la señal coincide con el de la declaración de arriba
	autenticacion_procesada.emit(exito, mensaje, datos_jugador)

# Espejos obligatorios para el compilador de Godot
@rpc("any_peer", "reliable")
func solicitar_registro(_u: String, _p: String) -> void: pass
@rpc("any_peer", "reliable")
func solicitar_login(_u: String, _p: String) -> void: pass
