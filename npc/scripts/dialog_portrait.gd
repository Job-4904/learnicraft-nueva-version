@tool
class_name DialogPortrait extends Sprite2D

var blink : bool = false : set = _set_blink
var open_mouth : bool = false : set = _set_open_mouth
var audio_pitch_base : float = 1.0

@onready var audio_stream_player: AudioStreamPlayer = $"../AudioStreamPlayer"

func _ready() -> void:
	if Engine.is_editor_hint():
		return

	# Desactivamos esta línea para que los managers conecten dinámicamente
	# DialogSystem.letter_added.connect( check_mouth_open ) 

	blinker()

func check_mouth_open( l : String ) -> void:
	# Convertimos la letra a minúsculas para detectar también vocales mayúsculas
	var letra_limpia = l.to_lower()
	
	# Si el caracter es una vocal o un número, abrimos la boca
	if 'aeiouy1234567890'.contains( letra_limpia ):
		open_mouth = true
		
		if audio_stream_player:
			audio_stream_player.pitch_scale = randf_range( audio_pitch_base - 0.04, audio_pitch_base + 0.04 )
			audio_stream_player.play()
		
		# SOLUCIÓN AL BUG: Creamos un temporizador que obligará a cerrar la boca 
		# en 0.08 segundos, sin importar si el texto se detiene abruptamente.
		get_tree().create_timer(0.08).timeout.connect(
			func(): 
				open_mouth = false
		)
		
	# Si es un signo de puntuación, cerramos la boca inmediatamente y hacemos sonido de pausa
	elif '.,!?'.contains( letra_limpia ):
		open_mouth = false
		if audio_stream_player:
			audio_stream_player.pitch_scale = audio_pitch_base - 0.1
			audio_stream_player.play()

func update_portrait() -> void:
	# Define el frame base según la boca (2: abierto, 0: cerrado)
	if open_mouth == true:
		frame = 2
	else:
		frame = 0
	
	# Suma 1 al frame si está parpadeando (cambia a frames 1 o 3)
	if blink == true:
		frame += 1

func blinker() -> void:
	# Ciclo recursivo para parpadeo aleatorio
	if blink == false:
		await get_tree().create_timer( randf_range( 0.1, 3 ) ).timeout
	else:
		await get_tree().create_timer( 0.15 ).timeout
	
	blink = not blink
	blinker()

func _set_blink( _value : bool ) -> void:
	if blink != _value:
		blink = _value
		update_portrait()
	pass

func _set_open_mouth( _value : bool ) -> void:
	if open_mouth != _value:
		open_mouth = _value
		update_portrait()
