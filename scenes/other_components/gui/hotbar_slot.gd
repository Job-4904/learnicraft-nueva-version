extends Button

# 1. Rutas actualizadas según tu nueva jerarquía de nodos
@onready var background_sprite: Sprite2D = $background
@onready var item_stack_gui: ItemStackGui = $CenterContainer/Panel

func update_to_slot(slot: InventorySlot) -> void:
	# 2. Validación de seguridad: Evita el error 'Nil' si el slot no existe
	if slot == null:
		if item_stack_gui:
			item_stack_gui.visible = false
		return
		
	# 3. Si el slot existe pero está vacío (sin ítem)
	if !slot.item:
		item_stack_gui.visible = false
		background_sprite.frame = 0 # Sprite de slot vacío
		return
		
	# 4. Si hay un objeto, actualizamos la interfaz del ítem
	item_stack_gui.inventorySlot = slot
	item_stack_gui.update()
	item_stack_gui.visible = true
	
	# 5. Cambiamos el fondo al frame de 'slot ocupado'
	background_sprite.frame = 1
