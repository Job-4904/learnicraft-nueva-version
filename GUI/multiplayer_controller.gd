extends Control

func _ready():
	# Nos suscribimos a la señal del NetworkManager global
	NetworkManager.conexion_partida_lista.connect(_on_red_lista)

func _on_red_lista():
	print("SISTEMA INTERFAZ: Red sincronizada. Enviando datos del perfil...")
	NetworkManager.SendPlayerInformation.rpc_id(1, $LineEdit.text, multiplayer.get_unique_id())
	if SaveManager.has_method("load_game"):
		SaveManager.load_game()

func _on_host_button_down():
	NetworkManager.levantar_servidor_partida()
	NetworkManager.SendPlayerInformation($LineEdit.text, multiplayer.get_unique_id())

func _on_join_button_down():
	var ip_destino = ""
	if get_node_or_null("LineEditIP") and get_node("LineEditIP").text != "":
		ip_destino = get_node("LineEditIP").text
		
	# Delegamos la lógica completa al Autoload global
	NetworkManager.cambiar_a_puerto_partida(ip_destino)

func _on_start_game_button_down():
	if multiplayer.multiplayer_peer and multiplayer.is_server():
		StartGame.rpc()
	else:
		StartGame()

@rpc("any_peer", "call_local", "reliable")
func StartGame():
	self.hide()
	var mundo_raiz = get_node_or_null("/root/World")
	if mundo_raiz and mundo_raiz.has_method("activar_mundo_y_spawn"):
		mundo_raiz.activar_mundo_y_spawn()
