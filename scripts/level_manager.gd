extends Node

# Variables globales del jugador
var nivel_actual: int = 1
var xp_actual: int = 0 # Corresponde al frame actual del Sprite (0 a 4)

# Señales para avisar a la interfaz que hubo cambios
signal xp_cambiada(nueva_xp)
signal nivel_cambiado(nuevo_nivel)

func ganar_xp() -> void:
	xp_actual += 1
	print("✨ [LEVEL MANAGER]: ¡Jugador ganó 1 punto de XP! XP Actual (Frame): ", xp_actual)
	
	# Si pasa del cuarto frame (índice 4), significa que la barra se llenó completamente
	if xp_actual > 4:
		xp_actual = 0 # Reiniciamos la barra al primer frame
		nivel_actual += 1 # Subimos de nivel
		nivel_cambiado.emit(nivel_actual)
		print("🎉 ¡SUBIDA DE NIVEL! Ahora eres Nivel: ", nivel_actual)
		
	xp_cambiada.emit(xp_actual)
