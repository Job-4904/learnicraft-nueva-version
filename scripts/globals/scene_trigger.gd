extends Area2D
class_name SceneTrigger

@export var entrance_name: String = ""
@export var target_marker: Marker2D 
@export var camera_limit_zone: ReferenceRect # Aquí arrastras el ReferenceRect en las puertas de entrada

var puede_cambiar: bool = false

func _ready() -> void:
	puede_cambiar = false
	await get_tree().create_timer(0.2).timeout
	puede_cambiar = true

func _on_body_entered(body: Node2D) -> void:
	if not puede_cambiar or not target_marker:
		return

	if body.has_method("is_multiplayer_authority") and body.is_multiplayer_authority():
		if SceneManager.is_transitioning:
			return
			
		print("\n--- [INICIO DE TELETRANSPORTE] ---")
		print("1. Trigger tocado: ", self.name)
		print("2. Posición del jugador ANTES de viajar: ", body.global_position)
		print("3. Posición del marcador destino (", target_marker.name, "): ", target_marker.global_position)
		
		puede_cambiar = false
		SceneManager.last_scene_name = entrance_name
		
		SceneManager.play_fade_out()
		await SceneManager.transition_finished
		
		# Viaje
		body.global_position = target_marker.global_position
		print("4. Posición del jugador DESPUÉS de viajar: ", body.global_position)
		
		# Inyección de cámara
		if body.has_node("FollowCam"):
			var cam = body.get_node("FollowCam")
			if "custom_limit_zone" in cam:
				cam.custom_limit_zone = camera_limit_zone 
				await get_tree().process_frame
				cam.actualizar_limites()
		
		SceneManager.play_fade_in()
		print("--- [FIN DE TELETRANSPORTE] ---\n")
		
		await get_tree().create_timer(0.5).timeout
		puede_cambiar = true
