extends NodeState

@export var character: CharacterBody2D
@export var animated_sprite_2d: AnimatedSprite2D
@export var idle_state_time_interval: float = 5.0

# Creamos el timer por código, esto está perfecto
@onready var idle_state_timer: Timer = Timer.new()

var idle_state_timeout: bool = false

func _ready() -> void:
	# Corregimos el nombre de la función aquí
	idle_state_timer.timeout.connect(_on_idle_state_timeout)
	add_child(idle_state_timer)

func _on_next_transitions() -> void:
	if idle_state_timeout:
		transition.emit("Walk")

func _on_enter() -> void:
	# Verifica si es "idle" o "Idle" en tu Sprite
	animated_sprite_2d.play("idle")
	
	idle_state_timeout = false
	# Hacemos que el tiempo de espera sea aleatorio antes de empezar
	idle_state_timer.wait_time = randf_range(1.5, idle_state_time_interval)
	idle_state_timer.start()

func _on_exit() -> void:
	animated_sprite_2d.stop()
	idle_state_timer.stop()

# Corregimos el nombre aquí también para que coincida con el connect
func _on_idle_state_timeout() -> void:
	idle_state_timeout = true
