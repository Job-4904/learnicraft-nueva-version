extends NodeState

@export var player: Player
@export var animated_sprite : LPCAnimatedSprite2D
@export var speed: int = 35

func _on_process(_delta : float) -> void:
	pass

func _on_physics_process(_delta : float) -> void:
	var direction: Vector2 = GameInputEvents.movement_input()
	
	# Adaptamos nombres de caminar para LPC
	if direction.y < 0: # Arriba
		animated_sprite.play("walk_north")
	elif direction.x > 0: # Derecha
		animated_sprite.play("walk_east")
	elif direction.y > 0: # Abajo
		animated_sprite.play("walk_south")
	elif direction.x < 0: # Izquierda
		animated_sprite.play("walk_west")
	
	if direction != Vector2.ZERO:
		player.player_direction = direction
	
	player.velocity = direction * speed
	player.move_and_slide()

func _on_next_transitions() -> void:
	if !GameInputEvents.is_movement_input():
		transition.emit("Idle")

func _on_enter() -> void:
	pass

func _on_exit() -> void:
	animated_sprite.stop()
