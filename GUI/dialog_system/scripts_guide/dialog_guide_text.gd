@tool
@icon("res://GUI/dialog_system/icons/star_bubble.svg")
class_name DialogGuideText extends DialogGuideItem 

@export_multiline var text : String = "Texto guía..." : set = _set_text

func _set_editor_display() -> void:
	if is_instance_valid(example_dialog) and example_dialog.has_method("set_dialog_text"):
		example_dialog.set_dialog_text( self )
		if "content" in example_dialog and example_dialog.content:
			example_dialog.content.visible_characters = -1

func _set_text( value : String ) -> void:
	text = value
	if Engine.is_editor_hint() and example_dialog != null:
		_set_editor_display()
