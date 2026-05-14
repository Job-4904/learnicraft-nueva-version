extends Control

@onready var label = $Label 

func display_info(item_resource):
	# Verificamos que el recurso tenga nombre para evitar errores
	if item_resource:
		label.text = item_resource.name
		show()
