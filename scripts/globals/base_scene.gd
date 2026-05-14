extends Node2D
class_name BaseScene

var player 
var entrance_markers 

func _ready():
	# print("--- [BASE_SCENE]: Iniciando escena: ", name)
	entrance_markers = get_node_or_null("EntranceMarkers")
	
	if SceneManager.player:
		# print("--- [BASE_SCENE]: SceneManager entregó un jugador. Posicionando...")
		position_player()
	else:
		# print("--- [BASE_SCENE]: No hay jugador en el Manager. Buscando local...")
		# Buscamos 'Player' que es el nuevo nombre que asignaste
		var root_player = get_node_or_null("Player")
		if not root_player: 
			root_player = get_node_or_null("PlayerLPC")
			
		if root_player:
			self.player = root_player
			SceneManager.player = root_player
			# print("--- [BASE_SCENE]: Jugador local encontrado y registrado.")

func position_player():
	# Esperamos un frame para asegurar que los nodos hijos y grupos estén listos
	await get_tree().process_frame
	
	var last_scene = SceneManager.last_scene_name.to_lower().strip_edges()
	
	# Mapeo: Si salimos de la escena interior, buscamos el nodo de la casa en el mundo
	if last_scene == "insidehouse" or last_scene == "inside_house":
		last_scene = "house_01"

	# print("--- [BASE_SCENE]: Buscando marcador para venir de: '", last_scene, "'")

	var player_positioned = false
	
	# 1. BUSCAR EN GRUPO 'HOUSES'
	var houses = get_tree().get_nodes_in_group("houses")
	# print("--- [BASE_SCENE]: Casas detectadas en el grupo 'houses': ", houses.size())

	for node in houses:
		if node.name.to_lower() == last_scene:
			# Buscamos el marcador de salida (el que está frente a la puerta)
			var house_marker = node.find_child("insidehouse", true, false)
			if not house_marker: 
				house_marker = node.find_child("InsideHouse", true, false)
				
			if house_marker:
				# print("--- [BASE_SCENE]: Marcador de casa hallado en: ", node.name)
				_place_player_at_marker(house_marker)
				player_positioned = true
				break

	# 2. BUSCAR EN MARCADORES LOCALES (Para entrar a edificios)
	if not player_positioned and entrance_markers:
		# print("--- [BASE_SCENE]: Buscando en marcadores locales de EntranceMarkers...")
		for marker in entrance_markers.get_children():
			if marker.name.to_lower() == last_scene:
				_place_player_at_marker(marker)
				player_positioned = true
				break
	
	# 3. SISTEMA DE RESCATE (Para evitar que el jugador desaparezca del Remoto)
	if not player_positioned:
		# print("--- [BASE_SCENE WARNING]: No se halló marcador específico. Intentando rescate...")
		var world_marker = entrance_markers.get_node_or_null("World") if entrance_markers else null
		
		if world_marker:
			# print("--- [BASE_SCENE]: Usando marcador 'World' por defecto.")
			_place_player_at_marker(world_marker)
		else:
			# print("--- [BASE_SCENE ERROR]: ¡Sin marcadores! Forzando aparición en (0,0)")
			_force_spawn_at_zero()

func _place_player_at_marker(marker):
	if SceneManager.player and marker:
		if SceneManager.player.get_parent():
			SceneManager.player.get_parent().remove_child(SceneManager.player)
		
		add_child(SceneManager.player)
		self.player = SceneManager.player
		# set_deferred es vital para evitar errores de cambio de padre
		SceneManager.player.set_deferred("global_position", marker.global_position)
		# print("--- [BASE_SCENE]: Jugador colocado en ", marker.name, " pos: ", marker.global_position)

func _force_spawn_at_zero():
	if SceneManager.player:
		if SceneManager.player.get_parent():
			SceneManager.player.get_parent().remove_child(SceneManager.player)
		add_child(SceneManager.player)
		self.player = SceneManager.player
		SceneManager.player.set_deferred("global_position", Vector2.ZERO)
		# print("--- [BASE_SCENE]: Rescate completado. Jugador en el origen del mapa.")
