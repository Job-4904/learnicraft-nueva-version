extends Node

@export var autosave_interval: float = 90.0
var timer : Timer 

func _ready() -> void:
	# Creamos el cronómetro dinámicamente al iniciar el servicio
	timer = Timer.new()
	timer.name = "InternalAutosaveTimer"
	add_child(timer) # Lo integramos al árbol para que reciba el proceso de tiempo
	
	timer.wait_time = autosave_interval
	timer.one_shot = false
	
	# Conectamos la señal a la función de guardado
	timer.timeout.connect(_on_autosave_timeout)
	
	# Iniciamos el conteo
	timer.start()
	
	#print("SISTEMA: Ciclo de persistencia iniciado (", autosave_interval, "s)")

func _on_autosave_timeout() -> void:
	# Verificamos si el jugador existe en el mundo antes de disparar el guardado
	if PlayerManager.player != null:
		SaveManager.save_game()
		#print("DEBUG: [", Time.get_time_string_from_system(), "] Autoguardado ejecutado con éxito.")
	else:
		# Si esto aparece, el Timer funciona pero el Player no está registrado
		print("DEBUG: [", Time.get_time_string_from_system(), "] Autoguardado saltado: No se detectó instancia del Player.")
