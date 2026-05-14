extends NodeState

@export var player: Player
@export var animated_sprite: LPCAnimatedSprite2D

func _on_process(_delta : float) -> void:
	pass

func _on_physics_process(_delta : float) -> void:
	# Verificación de seguridad para evitar errores 'Nil'
	if player == null or animated_sprite == null:
		return
		
	# Actualizado a los nombres reales del plugin LPC (Puntos Cardinales)
	if player.player_direction == Vector2.UP:
		animated_sprite.play("idle_north")
	elif player.player_direction == Vector2.RIGHT:
		animated_sprite.play("idle_east")
	elif player.player_direction == Vector2.DOWN:
		animated_sprite.play("idle_south")
	elif player.player_direction == Vector2.LEFT:
		animated_sprite.play("idle_west")
	else:
		# Por defecto usamos South (Abajo)
		animated_sprite.play("idle_south")

func _on_next_transitions() -> void:
	# 1. Transición a caminar (Esta SÍ debe estar activa)
	if GameInputEvents.movement_input():
		transition.emit("Walk")
	
	# 2. Transiciones de herramientas (Comentadas con '#' para que no estorben)
	# Descoméntalas cuando crees los estados 'Chopping', 'Tilling', etc.
	
	# if player.current_tool == DataTypes.Tools.AxeWood && GameInputEvents.use_tool():
	# 	transition.emit("Chopping")
		
	# if player.current_tool == DataTypes.Tools.TillGround && GameInputEvents.use_tool():
	# 	transition.emit("Tilling")
	
	# if player.current_tool == DataTypes.Tools.WaterCrops && GameInputEvents.use_tool():
	# 	transition.emit("Watering")

func _on_enter() -> void:
	pass

func _on_exit() -> void:
	if animated_sprite:
		animated_sprite.stop()
