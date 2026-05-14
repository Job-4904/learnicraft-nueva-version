extends Area2D

var can_interact: Array[CollisionObject2D] = []


func _on_body_entered(body) -> void:
	if body.has_method("interact"):
		can_interact.push_back(body)


func _on_body_exited(body) -> void:
	if can_interact.has(body):
		can_interact.erase(body)

func _unhandled_key_input(event) -> void:
	if event.is_action_pressed("interact"):
		for o in can_interact:
			# Pasamos 'owner' (el jugador) como argumento para que el cofre 
			# sepa hacia dónde deben volar los ítems
			o.interact(owner)
