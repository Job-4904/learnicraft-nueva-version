extends StaticBody2D

@export var items: Dictionary[InventoryItem, int] = {}

@onready var animations: AnimationPlayer = $AnimationPlayer
# Corregido: Item con M y Start con T
@onready var item_start_pos: Vector2 = $ItemStartPos.position 
@onready var item_end_pos: Vector2 = $ItemEndPos.position

@onready var player_inventory = preload("res://resources/inventory/player_inventory.tres")

var is_open: bool = false

func interact(interacter: Node2D) -> void:
	if is_open: return
	if !interacter: return
	
	is_open = true
	animations.play("open")
	
	await animations.animation_finished
	spawn_and_collect(interacter)

func spawn_and_collect(interacter: Node2D) -> void:
	for i: InventoryItem in items:
		for a in range(items[i]):
			var sprite := Sprite2D.new()
			sprite.texture = i.texture
			sprite.position = item_start_pos
			sprite.z_index = interacter.z_index + 1
			
			add_child(sprite)
			
			# Efecto Elástico inicial
			var tween = create_tween().set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
			tween.tween_property(sprite, "position", item_end_pos, 0.3)
			await tween.finished
			
			# Efecto de Vuelo (Corregido a global_position)
			var tween_collect = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
			# IMPORTANTE: Usamos global_position en ambos lados para que el vuelo sea preciso
			tween_collect.tween_property(sprite, "global_position", interacter.global_position, 0.4)
			
			tween_collect.tween_callback(func():
				sprite.queue_free()
				player_inventory.insert(i)
				print("Añadido: ", i.name)
			)
