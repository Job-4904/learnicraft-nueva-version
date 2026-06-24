@tool
@icon("res://GUI/dialog_system/icons/star_bubble.svg")
class_name DialogGuideSystemNode extends CanvasLayer

signal finished
signal letter_added( l : String )

var is_active : bool = false
var text_in_progress : bool = false
var text_speed : float = 0.02
var text_length : int = 0
var plain_text : String

# El sistema de guías interactivo maneja textos dirigidos
var current_text_node : DialogGuideText = null

# --- ÚNICAMENTE LOS NODOS QUE TIENE TU ESCENA ---
@onready var dialog_ui : Control = $DialogUI
@onready var content: RichTextLabel = $DialogUI/MarginContainer/PanelContainer/RichTextLabel
@onready var name_label: Label = $DialogUI/NameLabel
@onready var portrait_sprite: DialogPortrait = $DialogUI/MarginContainer/PortraitSprite
@onready var audio_stream_player: AudioStreamPlayer = $DialogUI/MarginContainer/AudioStreamPlayer
@onready var timer: Timer = $DialogUI/Timer

func _ready() -> void:
	if Engine.is_editor_hint():
		if get_viewport() is Window:
			get_parent().remove_child( self )
		return
	
	timer.timeout.connect( _on_timer_timeout )
	hide_dialog()
	
	if portrait_sprite and portrait_sprite.has_method("check_mouth_open"):
		letter_added.connect(portrait_sprite.check_mouth_open)

func show_dialog( _items : Array ) -> void:
	if _items.is_empty(): return
	is_active = true
	dialog_ui.visible = true
	dialog_ui.process_mode = Node.PROCESS_MODE_ALWAYS
		
	var primer_item = _items[0]
	if primer_item is DialogGuideText:
		set_dialog_text(primer_item)

func hide_dialog() -> void:
	is_active = false
	dialog_ui.visible = false
	dialog_ui.process_mode = Node.PROCESS_MODE_DISABLED
	get_tree().paused = false
	finished.emit()

func set_dialog_text( _d : DialogGuideText ) -> void:
	is_active = true
	dialog_ui.visible = true
	dialog_ui.process_mode = Node.PROCESS_MODE_ALWAYS
	
	current_text_node = _d
	content.text = _d.text
	
	if _d.npc_info:
		name_label.text = _d.npc_info.npc_name
		portrait_sprite.texture = _d.npc_info.portrait
		portrait_sprite.audio_pitch_base = _d.npc_info.dialog_audio_pitch
	
	content.visible_characters = 0
	text_length = content.get_total_character_count()
	plain_text = content.get_parsed_text()
	text_in_progress = true
	start_timer()

func start_timer() -> void:
	timer.wait_time = text_speed
	if content.visible_characters > 0:
		var _char = plain_text[ content.visible_characters - 1 ]
		if '.!?:;'.contains( _char ):
			timer.wait_time *= 4
		elif ', '.contains( _char ):
			timer.wait_time *= 2
	timer.start()

func _on_timer_timeout() -> void:
	content.visible_characters += 1
	if content.visible_characters <= text_length:
		letter_added.emit( plain_text[ content.visible_characters - 1 ] )
		start_timer()
	else:
		text_in_progress = false
