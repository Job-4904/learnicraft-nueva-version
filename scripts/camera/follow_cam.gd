extends Camera2D

## --- VARIABLES DE ZOOM CONFIGURABLES ---
@export_group("Configuración de Zoom")
## Zoom que tendrá la cámara cuando el jugador camine por el mundo exterior (calle).
@export var zoom_exterior: Vector2 = Vector2(1.0, 1.0)
## Zoom que tendrá la cámara cuando entre a un interior regulado por un ReferenceRect.
@export var zoom_interior: Vector2 = Vector2(1.5, 1.5)

# Almacenará de forma dinámica la capa base del mapa para calcular las dimensiones
var tilemap_layer: TileMapLayer

# NUEVA VARIABLE DE CONTROL: Almacena el cuadro ReferenceRect de la casa actual
var custom_limit_zone: ReferenceRect = null

func _ready() -> void:
	# 1. BLINDAJE MULTIJUGADOR CRÍTICO
	var peer_id = str(get_parent().name).to_int()
	
	if peer_id != multiplayer.get_unique_id():
		enabled = false
		return
		
	enabled = true
	make_current()

	# 2. BÚSQUEDA AUTOMÁTICA Y SEGURA DEL TILEMAP
	await get_tree().process_frame
	
	var world_scene = get_tree().current_scene
	if world_scene:
		var layers = world_scene.find_children("*", "TileMapLayer", true, false)
		if layers.size() > 0:
			tilemap_layer = layers[0] as TileMapLayer
	
	# 3. ACTUALIZAR LOS LÍMITES EN BASE AL ESTADO ACTUAL
	actualizar_limites()


func actualizar_limites() -> void:
	# SOLUCIÓN INMEDIATA AL EFECTO VIAJE:
	# Apagamos el suavizado antes de reajustar los límites para que la cámara no vuele.
	position_smoothing_enabled = false

	# --- CONTROL DE INTERIORES PRIORITARIO ---
	if custom_limit_zone and is_instance_valid(custom_limit_zone):
		var rect = custom_limit_zone.get_global_rect()
		limit_left = rect.position.x
		limit_top = rect.position.y
		limit_right = rect.end.x
		limit_bottom = rect.end.y
		
		# Aplicamos el zoom configurable de interiores
		zoom = zoom_interior
		
		# Forzamos a la cámara a saltar instantáneamente a la nueva posición sin suavizado
		force_update_transform()
		reset_smoothing()
		
		print(">> CÁMARA: Encerrando cámara en el cuadro '", custom_limit_zone.name, "'")
		print(">> CÁMARA: Límites del cuadro -> X: ", limit_left, " a ", limit_right, " | Y: ", limit_top, " a ", limit_bottom)
		
		# NUEVO: Esperamos un suspiro en negro y reactivamos el suavizado para caminar dentro de la casa
		await get_tree().create_timer(0.1).timeout
		position_smoothing_enabled = true
		return

	# --- CONTROL DEL MUNDO EXTERIOR (Capa Base) ---
	if not tilemap_layer:
		print("Cámara Error: No se pudo encontrar ningún TileMapLayer de forma automática en esta escena.")
		# Si hay un error, reactivamos el suavizado de emergencia para no romper la fluidez
		position_smoothing_enabled = true
		return

	var map_rect = tilemap_layer.get_used_rect()
	var tile_size = tilemap_layer.tile_set.tile_size
	var scale_factor = tilemap_layer.scale
	
	limit_left = map_rect.position.x * tile_size.x * scale_factor.x
	limit_top = map_rect.position.y * tile_size.y * scale_factor.y
	limit_right = map_rect.end.x * tile_size.x * scale_factor.x
	limit_bottom = map_rect.end.y * tile_size.y * scale_factor.y
	
	# Volvemos al zoom original del mundo exterior
	zoom = zoom_exterior
	
	# Forzamos a la cámara a saltar instantáneamente de vuelta al jugador en la calle
	force_update_transform()
	reset_smoothing()
	
	print("MULTIJUGADOR: Límites de cámara fijados con éxito usando la capa: ", tilemap_layer.name)
	
	# NUEVO: Esperamos un suspiro en negro y reactivamos el suavizado para el pueblo
	await get_tree().create_timer(0.1).timeout
	position_smoothing_enabled = true
