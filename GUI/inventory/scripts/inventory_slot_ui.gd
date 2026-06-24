class_name InventorySlotUI extends Button

@onready var texture_rect: TextureRect = $TextureRect
@onready var label: Label = $Label

# Variable con el setter corregido
var slot_data : SlotData : set = set_slot_data 

func _ready() -> void:
	# Limpieza inicial para que no se vea el "99" de la imagen
	texture_rect.texture = null
	label.text = ""
	focus_entered.connect(item_focused)
	focus_exited.connect(item_unfocused)

func set_slot_data(value : SlotData) -> void:
	slot_data = value
	
	# 1. Esperamos a que los nodos ($TextureRect, etc) existan
	if not is_node_ready():
		await ready
	
	# 2. VALIDACIÓN CRUCIAL: ¿Existe el slot y tiene un ítem dentro?
	if slot_data != null and slot_data.item_data != null:
		# Si hay un ítem, mostramos su imagen y cantidad
		texture_rect.texture = slot_data.item_data.texture
		label.text = str(slot_data.quantity)
	else:
		# Si el slot está vacío (Nil), limpiamos el visual para que no se vea nada
		texture_rect.texture = null
		label.text = ""

#func item_focused() -> void:
	#if slot_data != null and slot_data.item_data != null:
		#SaveMenu.update_item_description(slot_data.item_data.description)

#func item_unfocused() -> void:
	#SaveMenu.update_item_description("")
