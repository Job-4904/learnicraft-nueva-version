extends Sprite2D
class_name PlayerLevelUI

# 📍 Vincula aquí el Label que dice "NVL 1" desde el Inspector de Godot
@export var label_nivel_asociado: Label

func _ready() -> void:
	# Nos conectamos a las señales globales del LevelManager
	LevelManager.xp_cambiada.connect(_on_xp_cambiada)
	LevelManager.nivel_cambiado.connect(_on_nivel_cambiado)
	
	# Inicializamos la interfaz con los valores actuales al arrancar el juego
	frame = LevelManager.xp_actual
	_actualizar_texto_nivel(LevelManager.nivel_actual)

func _on_xp_cambiada(nueva_xp: int) -> void:
	# El frame del sprite cambia directamente al valor de la XP (0, 1, 2, 3, 4)
	frame = nueva_xp

func _on_nivel_cambiado(nuevo_nivel: int) -> void:
	_actualizar_texto_nivel(nuevo_nivel)

func _actualizar_texto_nivel(nivel: int) -> void:
	if label_nivel_asociado:
		label_nivel_asociado.text = "NVL " + str(nivel)
