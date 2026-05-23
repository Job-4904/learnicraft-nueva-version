extends CanvasLayer

signal transition_finished

@onready var animation: AnimationPlayer = $CanvasLayer/TransitionAnimation

var last_scene_name: String = ""
var is_transitioning: bool = false
var player: Node2D = null

func play_fade_out() -> void:
	if is_transitioning: return
	is_transitioning = true
	if animation:
		animation.play("transition_out")
		await animation.animation_finished
	transition_finished.emit()

func play_fade_in() -> void:
	if animation:
		animation.play("transition_in")
		await animation.animation_finished
	is_transitioning = false

# Mantenemos esta función vacía por compatibilidad si algún otro script del juego la llama por error
@warning_ignore("unused_parameter")
func change_scene(from, to_scene_path: String, spawn_point_tag: String = ""):
	print("SCENE_MANAGER WARNING: Intentaste usar change_scene en un mapa único. Usa el sistema de marcadores.")
