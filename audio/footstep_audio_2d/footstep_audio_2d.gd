class_name FootstepAudio2D extends AudioStreamPlayer2D

@export var footstep_variants : Array[ AudioStream ]

func play_footstep() -> void:
	# Dynamically change footstep stream source
	play()
