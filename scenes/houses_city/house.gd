extends StaticBody2D
class_name House

func _ready():
	# Esto añade la casa al grupo automáticamente por código, 
	# así no tienes que hacerlo a mano en el editor.
	add_to_group("houses")
	# print("Casa registrada en el grupo: ", name)
