@tool
@icon("res://GUI/dialog_system/icons/chat_bubbles.svg")
class_name DialogGuideInteraction extends Area2D

@warning_ignore("unused_signal")
signal finished

@export var enabled : bool = true

# Guarda los moldes pasivos de la guía
var dialog_items : Array[ DialogGuideItem ]

# Recuperamos la referencia al AnimationPlayer que le añadiste al nodo
@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	
	# Conectamos las señales físicas SOLO para controlar la animación visual
	area_entered.connect( _on_area_enter )
	area_exited.connect( _on_area_exit )
	
	for c in get_children():
		if c is DialogGuideItem:
			dialog_items.append( c )
	pass

func _on_area_enter( _a : Area2D ) -> void:
	if enabled == false || dialog_items.size() == 0:
		return
	if animation_player:
		animation_player.play("show") # Muestra el bocadillo flotante
	pass

func _on_area_exit( _a : Area2D ) -> void:
	if animation_player:
		animation_player.play("hide") # Oculta el bocadillo flotante
	pass

func _get_configuration_warnings() -> PackedStringArray:
	if _check_for_dialog_items() == false:
		return [ "Requires at least one DialogGuideItem node." ]
	else:
		return []

func _check_for_dialog_items() -> bool:
	for c in get_children():
		if c is DialogGuideItem:
			return true
	return false
