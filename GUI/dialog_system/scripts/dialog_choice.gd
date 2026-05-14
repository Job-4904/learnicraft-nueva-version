@tool
@icon("res://GUI/dialog_system/icons/question_bubble.svg")
class_name DialogChoice extends DialogItem

var dialog_branches : Array[DialogBranch]

func _ready() -> void:
	super()
	# Eliminamos el return para que el editor también cargue las ramas
	dialog_branches.clear() # Limpiamos para evitar duplicados
	for c in get_children():
		if c is DialogBranch:
			dialog_branches.append( c )

func _get_configuration_warnings() -> PackedStringArray:
	if _check_for_dialog_branches() == false:
		return ["Requires at least 2 DialogBranch nodes."]
	else:
		return []

func _check_for_dialog_branches() -> bool:
	var _count : int = 0
	for c in get_children():
		if c is DialogBranch:
			_count += 1
			if _count > 1:
				return true
	return false

func _set_editor_display() -> void:
	# Set the text based on related DialogText Node
	# Set the dialog choice buttons
	if dialog_branches.size() < 2:
		return
	example_dialog.set_dialog_choice( self )
	pass
