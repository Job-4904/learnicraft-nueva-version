extends Area2D
class_name SceneTrigger

@export_file("*.tscn") var connected_scene: String
@export var entrance_name: String = ""

func _on_body_entered(body):
	if body.name == "Player":
		# print("--- [TRIGGER]: Colisión con Player detectada.")
		SceneManager.last_scene_name = entrance_name
		
		if connected_scene != "":
			# print("--- [TRIGGER]: Enviando a escena: ", connected_scene, " | Marcador: ", entrance_name)
			set_deferred("monitoring", false)
			SceneManager.change_scene(get_tree().current_scene, connected_scene)
		else:
			print("--- [TRIGGER ERROR]: No hay escena conectada en el inspector.")
