extends Camera2D

# 1. Nodo de referencia para los límites
@export var tilemap_layer: TileMapLayer

func _ready():
	# Pequeña espera para asegurar que el TileMap se haya cargado en memoria
	await get_tree().process_frame
	actualizar_limites()

func actualizar_limites():
	if not tilemap_layer:
		print("Cámara Error: No hay TileMapLayer asignado en el inspector.")
		return

	# Obtenemos los datos del rectángulo usado
	var map_rect = tilemap_layer.get_used_rect()
	var tile_size = tilemap_layer.tile_set.tile_size
	
	# IMPORTANTE: Consideramos la escala del TileMapLayer por si acaso
	var scale_factor = tilemap_layer.scale
	
	# 2. Configuración de límites (multiplicamos por escala para precisión)
	limit_left = map_rect.position.x * tile_size.x * scale_factor.x
	limit_top = map_rect.position.y * tile_size.y * scale_factor.y
	limit_right = map_rect.end.x * tile_size.x * scale_factor.x
	limit_bottom = map_rect.end.y * tile_size.y * scale_factor.y
	
	# Activar suavizado para que no se sienta rígido (opcional)
	position_smoothing_enabled = true
	# rint("Límites de cámara actualizados con éxito.")

func _physics_process(_delta):
	# 3. Verificación de seguridad para seguir al jugador
	if SceneManager.player:
		global_position = SceneManager.player.global_position
	else:
		# Si por alguna razón el Singleton se vació, intentamos re-vincular
		var p = get_tree().current_scene.find_child("Player", true, false)
		if p:
			SceneManager.player = p
