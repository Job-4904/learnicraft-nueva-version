extends Control

@export var Address: String = "127.0.0.1"
@export var port: int = 8910
var peer: WebSocketMultiplayerPeer 

@export var PlayerScene : PackedScene = preload("res://scenes/characters/player/player.tscn") 

func _ready():
	multiplayer.peer_connected.connect(peer_connected)
	multiplayer.peer_disconnected.connect(peer_disconnected)
	multiplayer.connected_to_server.connect(connected_to_server)
	multiplayer.connection_failed.connect(connection_failed)
	
	if "--server" in OS.get_cmdline_args():
		hostGame()
		
	# DETECCIÓN AUTOMÁTICA DE IP PARA CLIENTES WEB
	if OS.has_feature("web"):
		if JavaScriptBridge.has_method("eval"):
			var web_ip = JavaScriptBridge.eval("window.location.hostname")
			if web_ip and web_ip != "":
				Address = web_ip
				print("SISTEMA RED WEB: IP del Host detectada automáticamente desde el navegador: ", Address)

func peer_connected(id):
	print("SISTEMA RED WEB: Jugador detectado en el socket con ID: " + str(id))
	
func peer_disconnected(id):
	print("SISTEMA RED WEB: Jugador saliendo del socket con ID: " + str(id))
	GameManager.Players.erase(id)

func connected_to_server():
	print("SISTEMA RED WEB: ¡Navegador enlazado al Servidor exitosamente!")
	# Enviamos el nombre del alumno que está en el LineEdit de la interfaz
	SendPlayerInformation.rpc_id(1, $LineEdit.text, multiplayer.get_unique_id())
	
	if SaveManager.has_method("load_game"):
		SaveManager.load_game()

func connection_failed():
	print("SISTEMA RED WEB: Error de handshake. Conexión rechazada por el navegador.")

@rpc("any_peer")
@warning_ignore("shadowed_variable_base_class")
func SendPlayerInformation(name, id):
	if !GameManager.Players.has(id):
		GameManager.Players[id] = {
			"name" : name,
			"id" : id,
			"score": 0
		}
	
	if multiplayer.is_server():
		for i in GameManager.Players:
			SendPlayerInformation.rpc(GameManager.Players[i].name, i)

func hostGame():
	peer = WebSocketMultiplayerPeer.new()
	
	# El servidor escucha exclusivamente en el puerto 8910
	var error = peer.create_server(port) 
	
	if error != OK:
		print("SISTEMA RED ERROR WEB: No se pudo abrir el puerto WebSocket: ", error) 
		return
	
	multiplayer.set_multiplayer_peer(peer)
	print("SISTEMA RED WEB: Servidor WebSocket levantado en puerto ", port, ". Esperando conexiones de alumnos...")
	
	if SaveManager.has_method("load_game"):
		SaveManager.load_game()

func _on_host_button_down():
	hostGame()
	SendPlayerInformation($LineEdit.text, multiplayer.get_unique_id())

func _on_join_button_down():
	# Si por casualidad necesitas cambiar la IP manualmente en pruebas de escritorio (.exe)
	# y decides añadir un nodo llamado LineEditIP en el futuro, el código lo soportará.
	if get_node_or_null("LineEditIP") and get_node("LineEditIP").text != "":
		Address = get_node("LineEditIP").text

	peer = WebSocketMultiplayerPeer.new()
	
	# Construcción de la URL dinámica
	var websocket_url = "ws://" + Address + ":" + str(port)
	
	print("SISTEMA RED WEB: Conectando por WebSocket local a: ", websocket_url)
	
	var error = peer.create_client(websocket_url)
	if error != OK:
		print("SISTEMA RED ERROR WEB: No se pudo crear el cliente: " + str(error))
		return
	
	multiplayer.set_multiplayer_peer(peer)

func _on_start_game_button_down():
	# Si estamos en una sesión multijugador real como servidor, ordenamos a todos iniciar
	if multiplayer.multiplayer_peer and multiplayer.is_server():
		print("SISTEMA RED: Enviando orden de inicio global por RPC...")
		StartGame.rpc()
	else:
		# SI ESTÁS PROBANDO SOLO (Modo offline / desarrollo): Ejecuta directo
		print("SISTEMA RED: Iniciando juego en modo local/desarrollo (Sin Host activo)...")
		StartGame()

@rpc("any_peer", "call_local", "reliable")
func StartGame():
	print("CONSOLA WEB [INTERFAZ]: Recibida la orden global StartGame. Desvaneciendo menú UI...")
	self.hide()
	
	var mundo_raiz = get_node_or_null("/root/World")
	if mundo_raiz and mundo_raiz.has_method("activar_mundo_y_spawn"):
		print("CONSOLA WEB [INTERFAZ]: Conexión exitosa con el mapa raíz. Enviando señal de spawn...")
		mundo_raiz.activar_mundo_y_spawn()
	else:
		print("CONSOLA WEB [ERROR CRÍTICO]: El menú no pudo encontrar el nodo raíz '/root/World' o la función 'activar_mundo_y_spawn'")
