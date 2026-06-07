extends Control

# --- CONTROL DE ESTADO DE JUEGO ---
enum ModoPartida { SOLO_OFFLINE, HOST_ONLINE, CLIENTE_ONLINE }
var modo_actual: ModoPartida = ModoPartida.SOLO_OFFLINE # Por defecto, el jugador juega solo

func _ready():
	# Nos suscribimos a la señal del NetworkManager global
	NetworkManager.conexion_partida_lista.connect(_on_red_lista)

# FUNCIÓN AUXILIAR: Extrae el texto de forma 100% segura
func _obtener_nombre_seguro() -> String:
	if has_node("LineEdit") and get_node("LineEdit") != null:
		if $LineEdit.text.strip_edges() != "":
			return $LineEdit.text
	return "Jugador_Anonimo"

func _on_red_lista():
	print("SISTEMA INTERFAZ: Red sincronizada. Enviando datos del perfil...")
	
	var nombre_perfil = _obtener_nombre_seguro()
	var skin_actual = GameManager.skin_index if "skin_index" in GameManager else 0
	
	# Enviamos la variable de texto segura
	NetworkManager.SendPlayerInformation.rpc_id(1, nombre_perfil, multiplayer.get_unique_id(), skin_actual)
	
	if SaveManager.has_method("load_game"):
		SaveManager.load_game()

func _on_host_button_down():
	modo_actual = ModoPartida.HOST_ONLINE # <--- Marcamos que somos el HOST de la partida
	NetworkManager.levantar_servidor_partida()
	
	# CORREGIDO: Uso de la función segura para evitar caídas al hacer Host
	var nombre_perfil = _obtener_nombre_seguro()
	var skin_actual = GameManager.skin_index if "skin_index" in GameManager else 0
	NetworkManager.SendPlayerInformation(nombre_perfil, multiplayer.get_unique_id(), skin_actual)

func _on_join_button_down():
	modo_actual = ModoPartida.CLIENTE_ONLINE # <--- Marcamos que nos unimos a alguien
	var ip_destino = ""
	if get_node_or_null("LineEditIP") and get_node("LineEditIP").text != "":
		ip_destino = get_node("LineEditIP").text
		
	# Delegamos la lógica completa al Autoload global
	NetworkManager.cambiar_a_puerto_partida(ip_destino)

func _on_start_game_button_down():
	# Evaluamos el modo real seleccionado por los botones, sin importar la red de login de fondo
	match modo_actual:
		ModoPartida.CLIENTE_ONLINE:
			# Si el jugador presionó "Join", le prohibimos iniciar la partida de otros
			print("SISTEMA PARTIDA: Un cliente intentó iniciar, pero solo el Host puede.")
			
		ModoPartida.HOST_ONLINE:
			# Si presionó "Host", arranca el juego sincronizado para todos en la partida
			print("SISTEMA PARTIDA: Iniciando juego en modo ONLINE (HOST).")
			StartGame.rpc()
			
		ModoPartida.SOLO_OFFLINE:
			print("SISTEMA PARTIDA: Iniciando juego en modo OFFLINE. Activando Peer Local...")
			
			# Cerramos la red de login de fondo de manera segura
			if multiplayer.multiplayer_peer:
				multiplayer.multiplayer_peer.close()
			
			# Asignamos el peer de simulación offline para evitar los errores del get_unique_id()
			multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
			
			# CORREGIDO: Uso de la función segura también en el modo offline
			var peer_id = multiplayer.get_unique_id()
			var skin_actual = GameManager.skin_index if "skin_index" in GameManager else 0
			GameManager.Players[peer_id] = {
				"name": _obtener_nombre_seguro(),
				"skin_index": skin_actual
			}
			
			# Iniciamos el juego puramente local
			StartGame()

@rpc("any_peer", "call_local", "reliable")
func StartGame():
	self.hide()
	var mundo_raiz = get_node_or_null("/root/World")
	if mundo_raiz and mundo_raiz.has_method("activar_mundo_y_spawn"):
		mundo_raiz.activar_mundo_y_spawn()
