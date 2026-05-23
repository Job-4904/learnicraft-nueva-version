extends Node

@export var autosave_interval: float = 90.0
var timer : Timer 

func _ready() -> void:
	timer = Timer.new()
	timer.name = "InternalAutosaveTimer"
	add_child(timer)
	
	timer.wait_time = autosave_interval
	timer.one_shot = false
	timer.timeout.connect(_on_autosave_timeout)
	timer.start()

func _on_autosave_timeout() -> void:
	# BLINDAJE MULTIJUGADOR: Si no hay conexión de red activa o estamos en el menú, no hacemos nada
	if multiplayer.multiplayer_peer == null or multiplayer.get_unique_id() == 0:
		return

	# Verificamos si el jugador local existe e instanció correctamente
	if PlayerManager.player != null and is_instance_valid(PlayerManager.player):
		SaveManager.save_game()
	else:
		# Silencioso en el menú, no ensucia la consola
		pass
