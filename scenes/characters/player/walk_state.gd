extends NodeState

@export var player: Player

func _on_next_transitions() -> void:
	if player and not player.is_moving:
		transition.emit("Idle")
