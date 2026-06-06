@tool
@icon("res://GUI/dialog_system/icons/chat_bubble.svg")
class_name DialogGuideItem extends Node

@export var npc_info : NPCResource

var editor_selection
var example_dialog : DialogGuideSystemNode # Apoya a la nueva clase duplicada

func _ready() -> void:
	if Engine.is_editor_hint():
		editor_selection = Engine.get_singleton( "EditorInterface" ).get_selection()
		editor_selection.selection_changed.connect( _on_selection_changed )
		return

func _on_selection_changed() -> void:
	if editor_selection == null: return
	var sel = editor_selection.get_selected_nodes()
	
	if is_instance_valid(example_dialog):
		example_dialog.queue_free()
	
	if not sel.is_empty():
		if self == sel[0]:
			example_dialog = load("res://GUI/dialog_system/dialog_guide_system.tscn").instantiate() as DialogGuideSystemNode
			if example_dialog == null: return
			
			self.add_child( example_dialog )
			example_dialog.offset = get_parent_global_position() + Vector2( 32, -200 )
			_set_editor_display()

func get_parent_global_position() -> Vector2:
	var p = self
	while p.get_parent():
		p = p.get_parent()
		if p is Node2D: return p.global_position
	return Vector2.ZERO

func _set_editor_display() -> void:
	pass
