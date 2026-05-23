extends Node2D

@onready var multiplayer_controller = get_node_or_null("/root/multiplayerScene")
@onready var multiplayer_spawner: MultiplayerSpawner = $MultiplayerSpawner

# Cuenta limpia de jugadores para asignar spawns en orden (0, 1, 2...)
var players_connected_count: int = 0

func _enter_tree() -> void:
	var spawner = get_node_or_null("MultiplayerSpawner")
	if spawner:
		spawner.spawn_function = _custom_player_spawn

func _ready() -> void:
	# FLUJO WEB: Bloqueamos el inicio. El mapa carga en silencio y espera al menú flotante.
	print(" CONSOLA WEB [MUNDO]: Mapa cargado y en espera. Lógica de nacimiento BLOQUEADA hasta presionar Start Game.")

# ESTA FUNCIÓN ES TU NUEVA LOGICA DE FLUJO: Se dispara al apagar el menú
func activar_mundo_y_spawn() -> void:
	print(" CONSOLA WEB [MUNDO]: ¡Señal recibida! Desbloqueando flujo e iniciando el nacimiento masivo...")
	
	# Le damos dos cuadros de física al navegador para que termine de renderizar el mapa 
	# y limpie el espacio que ocupaba el menú UI
	await get_tree().physics_frame
	await get_tree().physics_frame
	
	# DETECCIÓN HÍBRIDA: Verificamos si hay una red multijugador activa
	var tiene_red_activa: bool = multiplayer.multiplayer_peer and multiplayer.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED
	
	if tiene_red_activa:
		if multiplayer.is_server():
			print(" CONSOLA WEB [SERVIDOR]: Conectando señales vivas de red y registrando alumnos en sala...")
			if not multiplayer.peer_connected.is_connected(spawn_player):
				multiplayer.peer_connected.connect(spawn_player)
			if not multiplayer.peer_disconnected.is_connected(remove_player):
				multiplayer.peer_disconnected.connect(remove_player)
			
			# Spawneamos inmediatamente al Host (ID 1)
			spawn_player(1)
			
			# Spawneamos a todos los alumnos que ya esperaban registrados en el GameManager
			for id in multiplayer.get_peers():
				spawn_player(id)
	else:
		# MODO LOCAL / DESARROLLO INDIVIDUAL (Offline):
		print(" CONSOLA WEB [DESARROLLO]: Detectado modo local sin red activa. Forzando spawn directo...")
		# Usamos el ID único actual de Godot (que por defecto en local suele ser 1 o 0)
		spawn_player(multiplayer.get_unique_id())
	
	print(" CONSOLA WEB [MUNDO]: Flujo completado con éxito. El juego está corriendo.")

# 1. EL SERVIDOR O LA INSTANCIA LOCAL CALCULA LOS DATOS
func spawn_player(peer_id: int):
	if has_node(str(peer_id)):
		return
		
	var posicion_final = Vector2(100, 100) # Respaldo seguro
	
	# Verificación de persistencia local
	if peer_id == multiplayer.get_unique_id() and SaveManager.current_save and SaveManager.current_save.get("player", {}).get("pos_x", 0) != 0:
		posicion_final = Vector2(
			SaveManager.current_save.player.pos_x,
			SaveManager.current_save.player.pos_y
		)
	else:
		var spawn_container = get_node_or_null("SpawnLocations")
		if spawn_container and spawn_container.get_child_count() > 0:
			var index = players_connected_count % spawn_container.get_child_count()
			var spawn_node = spawn_container.get_child(index) as Marker2D
			if spawn_node:
				posicion_final = spawn_node.global_position
				print(" CONSOLA WEB [SISTEMA]: Calculando nacimiento ordenado para ID ", peer_id, " en posición: ", posicion_final)
	
	players_connected_count += 1
	
	# Creamos el paquete de datos para el nacimiento
	var datos_nacimiento = {
		"peer_id": peer_id,
		"position": posicion_final
	}
	
	# DETECCIÓN DE RED PARA EL SPAWN:
	var tiene_red_activa: bool = multiplayer.multiplayer_peer and multiplayer.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED
	
	if tiene_red_activa and multiplayer.is_server():
		# Si hay red y somos el servidor, dejamos que el MultiplayerSpawner haga su magia
		if multiplayer_spawner:
			multiplayer_spawner.spawn(datos_nacimiento)
	else:
		# SI ESTAMOS JUGANDO LOCALMENTE SOLOS:
		# Como el MultiplayerSpawner no funciona sin red activa, instanciamos el personaje manualmente
		print(" CONSOLA WEB [LOCAL]: Instanciando personaje de forma manual directa en el árbol.")
		var local_player = _custom_player_spawn(datos_nacimiento)
		add_child(local_player)

# 2. ESTA FUNCIÓN SE EJECUTA POR EL SPAWNER EN RED O MANUALMENTE EN LOCAL
func _custom_player_spawn(data: Dictionary) -> Node:
	var player_scene = load("res://scenes/characters/player/player.tscn")
	var new_player = player_scene.instantiate()
	
	# Seteamos el nombre obligatorio antes de añadirlo
	new_player.name = str(data.peer_id)
	
	# Llamamos a una función diferida para aplicar la posición de forma segura
	_aplicar_posicion_segura.call_deferred(new_player, data.position, data.peer_id)
	
	return new_player

# Función auxiliar para teletransportar al jugador cuando ya existe en el árbol web
func _aplicar_posicion_segura(player_node: Node2D, target_position: Vector2, id: int) -> void:
	if is_instance_valid(player_node) and player_node.is_inside_tree():
		player_node.global_position = target_position
		print(" CONSOLA WEB [CLIENTE/HOST]: Nodo ID ", id, " posicionado de forma SEGURA en el árbol: ", target_position)
	else:
		# Respaldo extremo si la web tarda un cuadro más: esperamos al frame de físicas
		await get_tree().physics_frame
		if is_instance_valid(player_node):
			player_node.global_position = target_position
			print(" CONSOLA WEB [CLIENTE/HOST - RETRASADO]: Posición aplicada en segundo intento para ID: ", id)

func remove_player(peer_id: int) -> void:
	var player_node = get_node_or_null(str(peer_id))
	if player_node:
		player_node.queue_free()
		print(" CONSOLA WEB [SISTEMA RED]: Alumno ", peer_id, " desconectado. Nodo eliminado limpiamente.")
		if players_connected_count > 0:
			players_connected_count -= 1

func _exit_tree() -> void:
	if multiplayer.multiplayer_peer and multiplayer.is_server():
		if multiplayer.peer_connected.is_connected(spawn_player):
			multiplayer.peer_connected.disconnect(spawn_player)
		if multiplayer.peer_disconnected.is_connected(remove_player):
			multiplayer.peer_disconnected.disconnect(remove_player)
