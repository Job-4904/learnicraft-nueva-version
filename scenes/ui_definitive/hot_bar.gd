extends Panel

@onready var inventory: Inventory = preload("res://resources/inventory/player_inventory.tres")
@onready var slots: Array = $Container.get_children()

# 1. Referencia al nodo selector que creaste (ajusta el nombre si se llama distinto)
@onready var selector = $Selector 

# 2. Variable para saber qué espacio está marcado (0 a 4)
var currently_selected: int = 0

func _ready():
	update()
	inventory.updated.connect(update)
	# Inicializamos la posición del selector al empezar
	update_selector_position()

func update() -> void:
	for i in range(slots.size()):
		var inventory_slot: InventorySlot = inventory.slots[i]
		slots[i].update_to_slot(inventory_slot)

# --- NUEVA LÓGICA DE MANEJO ---

func _unhandled_input(event):
	# Si presionas la tecla para mover el selector (ej. Tab)
	if event.is_action_pressed("move_selector"):
		move_selector()
	
	# Si presionas la tecla para usar el objeto (ej. Tecla 1 o Espacio)
	if event.is_action_pressed("use_item"):
		# Usamos la función que añadimos al recurso Inventory
		inventory.use_item_at_index(currently_selected)

func move_selector():
	# El símbolo '%' asegura que si llegas al final, vuelva a 0
	currently_selected = (currently_selected + 1) % slots.size()
	update_selector_position()

func update_selector_position():
	# Obtenemos el slot visual donde debe ir el selector
	var target_slot = slots[currently_selected]
	
	# Movemos el selector a la posición de ese slot
	# Usamos la posición relativa al contenedor para que encaje perfecto
	selector.position = target_slot.position
