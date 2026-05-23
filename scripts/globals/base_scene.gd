extends Node2D
class_name BaseScene

var spawn_locations: Node2D

func _ready() -> void:
	# Buscamos el contenedor de spawns iniciales del mundo exterior
	spawn_locations = get_node_or_null("SpawnLocations")
	
	await get_tree().process_frame
	
	if multiplayer.is_server():
		multiplayer.peer_connected.connect(spawn_player_initial)
		multiplayer.peer_disconnected.connect(remove_player_from_scene)
		
		# Spawn del Host (Servidor)
		spawn_player_initial(1)
		
		# Spawn de los alumnos conectados
		for id in multiplayer.get_peers():
			spawn_player_initial(id)

func spawn_player_initial(peer_id: int):
	if has_node(str(peer_id)):
		return
		
	var player_scene = load("res://scenes/characters/player/player.tscn")
	var new_player = player_scene.instantiate()
	new_player.name = str(peer_id)
	
	var posicion_final = Vector2.ZERO
	
	# Usamos tus nodos de SpawnLocations visibles en tu árbol (0, 1, etc.)
	if spawn_locations and spawn_locations.get_child_count() > 0:
		# Si hay un spawn para el ID lo toma, si no, toma el primero disponible
		var index = peer_id % spawn_locations.get_child_count()
		var marker = spawn_locations.get_child(index) as Marker2D
		if marker:
			posicion_final = marker.global_position

	new_player.global_position = posicion_final
	
	# IMPORTANTE: Los jugadores nacen como hijos directos del mundo, 
	# NO dentro de los TileMaps ni de las casas. Así el MultiplayerSpawner no se confunde.
	add_child(new_player)
	print("BASE_SCENE RED: Jugador ", peer_id, " posicionado en el mundo exterior.")

func remove_player_from_scene(peer_id: int) -> void:
	var player_node = get_node_or_null(str(peer_id))
	if player_node:
		player_node.queue_free()
