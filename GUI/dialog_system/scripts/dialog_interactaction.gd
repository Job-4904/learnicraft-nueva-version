@tool
@icon("res://GUI/dialog_system/icons/chat_bubbles.svg")
class_name DialogInteraction extends Area2D

signal player_interacted
signal finished

@export var enabled : bool = true

var dialog_items : Array[ DialogItem ]

@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	
	area_entered.connect( _on_area_enter )
	area_exited.connect( _on_area_exit )
	
	for c in get_children():
		if c is DialogItem:
			dialog_items.append( c )
	pass

func player_interact() -> void:
	# 1. Emitimos la señal para detener al NPC y que calcule hacia dónde mirar de inmediato
	player_interacted.emit()
	
	# 2. Requerimos únicamente UN cuadro para que Godot procese el cambio de orientación del Sprite
	await get_tree().process_frame
	
	# 3. Lanzamos el diálogo de forma segura una vez rotado el personaje
	DialogSystem.show_dialog( dialog_items )
	DialogSystem.finished.connect( _on_dialog_finished )
	pass

func _on_area_enter( _a : Area2D ) -> void:
	if enabled == false || dialog_items.size() == 0:
		return
	animation_player.play("show")
	PlayerManager.interact_pressed.connect( player_interact )
	pass

func _on_area_exit( _a : Area2D ) -> void:
	animation_player.play("hide")
	PlayerManager.interact_pressed.disconnect( player_interact )
	pass

func _on_dialog_finished() -> void:
	DialogSystem.finished.disconnect( _on_dialog_finished )
	finished.emit()
	pass

func _get_configuration_warnings() -> PackedStringArray:
	if _check_for_dialog_items() == false:
		return [ "Requires at least one DialogItem node." ]
	else:
		return []

func _check_for_dialog_items() -> bool:
	for c in get_children():
		if c is DialogItem:
			return true
	return false
