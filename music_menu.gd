extends Node

@onready var reproductor = $AudioStreamPlayer

# Esta función la llamaremos cuando entres a tu mundo
func apagar_musica() -> void:
	reproductor.stop()
