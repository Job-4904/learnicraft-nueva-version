class_name FieldCursorComponent
extends Node

@export var grass_tilemap_layer: TileMapLayer
@export var tilled_soil_tilemap_layer: TileMapLayer
@export var terrain_set: int = 0
@export var terrain: int = 3
@export var interact_distance: float = 30.0 

# CAMBIO: Quitamos el @onready (Paso 4)
var player: Player 

var cell_position: Vector2i
var cell_source_id: int
var global_cell_position: Vector2 
var distance: float

# CAMBIO: Añadimos _ready para esperar el cuadro de procesamiento (Paso 4)
func _ready() -> void:
	await get_tree().process_frame
	player = get_tree().get_first_node_in_group("player")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("remove_dirt"): 
		if ToolManager.selected_tool == DataTypes.Tools.TillGround:
			get_cell_under_mouse()
			remove_tilled_soil_cell()
	elif event.is_action_pressed("hit"): 
		if ToolManager.selected_tool == DataTypes.Tools.TillGround:
			get_cell_under_mouse()
			add_tilled_soil_cell()

func get_cell_under_mouse() -> void:
	if not grass_tilemap_layer or not player:
		return
		
	var local_mouse_pos = grass_tilemap_layer.get_local_mouse_position() + Vector2(16, 0)
	
	cell_position = grass_tilemap_layer.local_to_map(local_mouse_pos)
	cell_source_id = grass_tilemap_layer.get_cell_source_id(cell_position)
	
	var local_cell = grass_tilemap_layer.map_to_local(cell_position)
	global_cell_position = grass_tilemap_layer.to_global(local_cell)
	
	distance = player.global_position.distance_to(global_cell_position)

func add_tilled_soil_cell() -> void:
	if distance <= interact_distance && cell_source_id != -1:
		tilled_soil_tilemap_layer.set_cells_terrain_connect([cell_position], terrain_set, terrain, true)

func remove_tilled_soil_cell() -> void:
	if distance <= interact_distance:
		tilled_soil_tilemap_layer.set_cells_terrain_connect([cell_position], 0, -1, true)
