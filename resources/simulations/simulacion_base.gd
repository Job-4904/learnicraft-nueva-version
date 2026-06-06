class_name SimulacionBase extends Node

var terminal: Node # Referencia para poder escribir en la pantalla negra
var dispositivo: Node2D # Referencia al objeto del mapa (para activar su AnimationPlayer)
var inputs: Array = [] # Aquí se guardarán las respuestas del teclado

# Esta función la tendrán todos, pero cada uno la ejecutará a su manera
func ejecutar() -> void:
	pass
