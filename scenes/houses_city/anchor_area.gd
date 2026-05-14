extends Area2D

func _ready() -> void:
	# Conectamos la señal para detectar al jugador
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	# Verificamos que sea el jugador (puedes usar grupos o clase)
	if body.is_in_group("player") or body.name == "Player":
		# 1. Registramos la posición GLOBAL del ancla en el SaveManager
		# Esto garantiza que el jugador reaparezca exactamente aquí.
		SaveManager.current_save.player.pos_x = global_position.x
		SaveManager.current_save.player.pos_y = global_position.y
		
		# 2. Forzamos un guardado para que el archivo .sav se actualice
		SaveManager.save_game()
		
		# Debug para verificar en consola (puedes borrarlo luego)
		#print("Learnicraft: Punto de retorno guardado en ", global_position)
