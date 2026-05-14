extends Button

# CAMBIO: Se verificaron las rutas para que coincidan con 'background' y 'CenterContainer'
@onready var backgroundSprite: Sprite2D = $background
@onready var container: CenterContainer = $CenterContainer
@onready var inventory = preload("res://resources/inventory/player_inventory.tres")
signal hovering_started(slot)
signal hovering_ended

func _ready():
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)

func _on_mouse_entered():
	emit_signal("hovering_started", self)

func _on_mouse_exited():
	emit_signal("hovering_ended")

var itemStackGui: ItemStackGui
var index: int

func insert(isg: ItemStackGui):
	if !isg:
		return

	itemStackGui = isg
	backgroundSprite.frame = 1
	
	if itemStackGui.get_parent():
		itemStackGui.get_parent().remove_child(itemStackGui)
		
	container.add_child(itemStackGui)
	
	# CAMBIO: Validación añadida para asegurar que el slot de inventario existe antes de asignar
	if !itemStackGui.inventorySlot || index >= inventory.slots.size():
		return

	if inventory.slots[index] == itemStackGui.inventorySlot:
		return

	inventory.insertSlot(index, itemStackGui.inventorySlot)

func takeItem():
	var item = itemStackGui
	
	container.remove_child(itemStackGui)
	itemStackGui = null
	backgroundSprite.frame = 0
	
	return item

func isEmpty():
	return !itemStackGui
