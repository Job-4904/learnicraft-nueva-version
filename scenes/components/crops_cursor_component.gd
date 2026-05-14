class_name CropsCursorComponent
extends Node

@export var tilled_soil_tilemap_layer: TileMapLayer
@export var crop_fields: Node2D 
@export var interact_distance: float = 40.0

var player: Player 
var corn_plant_scene = preload("res://scenes/objects/plants/coin.tscn")
var tomato_plant_scene = preload("res://scenes/objects/plants/tomato.tscn")

var cell_position: Vector2i
var cell_source_id: int
var global_cell_position: Vector2 
var distance: float

func _ready() -> void:
	await get_tree().process_frame
	player = get_tree().get_first_node_in_group("player")

# CAMBIO: Usamos _input en lugar de _unhandled_input para que no lo bloquee la UI
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("remove_dirt"):
		if ToolManager.selected_tool == DataTypes.Tools.TillGround:
			get_cell_under_mouse()
			#remove_crop()
	elif event.is_action_pressed("hit"):
		if ToolManager.selected_tool == DataTypes.Tools.PlantCorn or ToolManager.selected_tool == DataTypes.Tools.PlantTomato:
			get_cell_under_mouse()
			add_crop()

func get_cell_under_mouse() -> void:
	if not tilled_soil_tilemap_layer or not player:
		return
		
	var local_mouse_pos = tilled_soil_tilemap_layer.get_local_mouse_position() + Vector2(16, 0)
	
	cell_position = tilled_soil_tilemap_layer.local_to_map(local_mouse_pos)
	cell_source_id = tilled_soil_tilemap_layer.get_cell_source_id(cell_position)
	
	var local_cell = tilled_soil_tilemap_layer.map_to_local(cell_position)
	global_cell_position = tilled_soil_tilemap_layer.to_global(local_cell)
	
	distance = player.global_position.distance_to(global_cell_position)

func add_crop() -> void:
	if distance <= interact_distance:
		if ToolManager.selected_tool == DataTypes.Tools.PlantCorn:
			@warning_ignore("unused_variable")
			var corn_instance = corn_plant_scene.instantiate() as Node2D
			crop_fields.add_child(corn_instance) 
			corn_instance.global_position = global_cell_position 
			# Marcamos el evento como manejado para que no se duplique
			get_viewport().set_input_as_handled()
		
		if ToolManager.selected_tool == DataTypes.Tools.PlantTomato:
			var tomato_instance = tomato_plant_scene.instantiate() as Node2D
			crop_fields.add_child(tomato_instance) 
			tomato_instance.global_position = global_cell_position 
			# Marcamos el evento como manejado
			get_viewport().set_input_as_handled()

"""func remove_crop() -> void:
	if distance <= interact_distance:
		var crop_nodes = crop_fields.get_children() 
		
		for node: Node in crop_nodes:
			if node.global_position.distance_to(global_cell_position) < 5.0:
				node.queue_free()
				get_viewport().set_input_as_handled()"""
