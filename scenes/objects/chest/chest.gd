extends Node2D

var balloon_scene = preload("res://dialogue/game_dialogue_balloon.tscn")

var corn_harvest_scene = preload("res://scenes/objects/plants/corn_harvest.tscn")
var tomato_harvest_scene = preload("res://scenes/objects/plants/tomato_harvest.tscn")

@export var dialogue_start_command: String
@export var food_drop_height: int = 40
@export var reward_output_radius: int = 20
@export var output_reward_scenes: Array[PackedScene] = []

@onready var interactable_component: InteractableComponent = $InteractableComponent
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var feed_component: FeedComponent = $FeedComponent
@onready var reward_marker: Marker2D = get_node_or_null("RewardMarker")
@onready var interactable_label_component: Control = $InteractableLabelComponent

var in_range: bool
var is_chest_open: bool

func _ready() -> void:
	interactable_component.interactable_activated.connect(on_interactable_activated)
	interactable_component.interactable_deactivated.connect(on_interactable_deactivated)
	interactable_label_component.hide()
	
	GameDialogueManager.feed_the_animals.connect(on_feed_the_animals)
	feed_component.food_received.connect(on_food_received)

func on_interactable_activated() -> void:
	interactable_label_component.show()
	in_range = true

func on_interactable_deactivated() -> void:
	if is_chest_open:
		animated_sprite_2d.play("chest_close")
	
	is_chest_open = false
	interactable_label_component.hide()
	in_range = false

func _unhandled_input(event: InputEvent) -> void:
	if in_range:
		if event.is_action_pressed("show_dialogue"):
			interactable_label_component.hide()
			animated_sprite_2d.play("chest_open")
			is_chest_open = true
			
			var balloon: BaseGameDialogueBalloon = balloon_scene.instantiate()
			# CAMBIO: Cambiamos current_scene por root (Paso 5)
			get_tree().root.add_child(balloon)
			balloon.start(load("res://dialogue/conversations/chest.dialogue"), dialogue_start_command)

func on_feed_the_animals() -> void:
	if in_range:
		trigger_feed_harvest("corn_harvest", corn_harvest_scene)
		trigger_feed_harvest("tomato_harvest", tomato_harvest_scene)

func trigger_feed_harvest(inventory_item: String, scene: Resource) -> void:
	var inventory: Dictionary = InventoryManager.inventory
	
	if !inventory.has(inventory_item):
		return
	
	var inventory_item_count = inventory[inventory_item]
	
	for index in inventory_item_count:
		var harvest_instance = scene.instantiate() as Node2D
		harvest_instance.global_position = Vector2(global_position.x, global_position.y - food_drop_height)
		get_tree().root.add_child(harvest_instance)
		var target_position = global_position

		var time_delay = randf_range(0.5, 2.0)
		await get_tree().create_timer(time_delay).timeout

		var tween = get_tree().create_tween()
		tween.tween_property(harvest_instance, "position", target_position, 1.0)
		tween.tween_property(harvest_instance, "scale", Vector2(0.5, 0.5), 1.0)
		tween.tween_callback(harvest_instance.queue_free)
		
		InventoryManager.remove_collectable(inventory_item)

func on_food_received(_area: Area2D) -> void:
	await get_tree().create_timer(4).timeout
	add_reward_scene()

func add_reward_scene() -> void:
	for scene in output_reward_scenes:
		if scene == null: continue
		
		var reward_scene = scene.instantiate()
		if reward_scene == null: continue
			
		if reward_scene is Node2D:
			var active_marker = reward_marker
			if active_marker == null:
				active_marker = get_node_or_null("RewardMaker2D")
			
			var base_pos = active_marker.global_position if active_marker != null else global_position
			var offset_personalizado = Vector2(0, 0)
			
			var reward_position: Vector2 = get_random_position_in_circle(base_pos + offset_personalizado, reward_output_radius)
			reward_scene.global_position = reward_position

		get_tree().root.add_child(reward_scene)

func get_random_position_in_circle(center: Vector2, radius: int) -> Vector2:
	var angle = randf() * TAU
	var distance_from_center = randf_range(0, radius)
	var x = center.x + distance_from_center * cos(angle)
	var y = center.y + distance_from_center * sin(angle)
	return Vector2(x, y)
