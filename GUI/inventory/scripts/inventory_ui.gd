class_name InventoryUI extends Control

const INVENTORY_SLOT = preload("res://GUI/inventory/inventory_slot.tscn")
const PLAYER = preload("res://scenes/characters/player/player.tscn")

var player : Player

# En lugar de @export, usamos la data que ya tiene el PlayerManager
@onready var data : InventoryData = PlayerManager.INVENTORY_DATA


#func _ready() -> void:
	#SaveMenu.shown.connect( update_inventory )
	#SaveMenu.hidden.connect( clear_inventory )
	#pass


func clear_inventory() -> void:
	for c in get_children():
		c.queue_free()


func update_inventory() -> void:
	clear_inventory() # Limpia antes de actualizar para no duplicar
	for s in data.slots:
		var new_slot = INVENTORY_SLOT.instantiate()
		add_child( new_slot )
		if s is SlotData:
			new_slot.slot_data = s
	
	if get_child_count() > 0:
		get_child( 0 ).grab_focus()
