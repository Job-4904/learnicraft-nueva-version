extends Resource

class_name Inventory

signal updated
@export var slots: Array[InventorySlot]

func insert(item: InventoryItem):
	for slot in slots:
		if slot == null: continue
			
		if slot.item == item and slot.amount < item.maxAmountPrStack:
			slot.amount += 1
			updated.emit()
			return

	for i in range(slots.size()):
		if slots[i] != null and !slots[i].item:
			slots[i].item = item
			slots[i].amount = 1
			updated.emit()
			return

func insertSlot(index: int, inventorySlot: InventorySlot):
	if inventorySlot == null: return
	
	var oldIndex = slots.find(inventorySlot)
	if oldIndex != -1:
		# Aquí ya usabas la lógica de resetear, pero ahora la haremos función
		remove_at_index(oldIndex)
	
	slots[index] = inventorySlot
	updated.emit()

# --- AÑADE ESTO A PARTIR DE AQUÍ ---

# Esta es la función maestra que el YouTuber creó
func remove_at_index(index: int) -> void:
	if index < 0 or index >= slots.size(): return
	
	# Resetear el slot a uno nuevo y vacío
	slots[index] = InventorySlot.new()
	updated.emit()

# Función para borrar un slot buscando por su objeto
func removeSlot(inventorySlot: InventorySlot):
	var index = slots.find(inventorySlot)
	if index < 0: return
	
	remove_at_index(index)

# Esta es la nueva función que permitirá usar objetos
func use_item_at_index(index: int) -> void:
	if index < 0 or index >= slots.size(): return
	var slot = slots[index]
	
	if slot == null || !slot.item: return
	
	# NUEVA LÓGICA: Si hay más de uno, solo restamos la cantidad
	if slot.amount > 1:
		slot.amount -= 1
		updated.emit() # Refrescamos la visual
	else:
		# Si era el último, usamos la función maestra para limpiar
		remove_at_index(index)
