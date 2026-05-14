extends Control

var isOpen: bool = false

signal opened
signal closed

@onready var inventory: Inventory = preload("res://resources/inventory/player_inventory.tres")
@onready var ItemStackGuiClass = preload("res://scenes/other_components/gui/item_stack_gui.tscn")

@onready var hotbar_slots: Array = $NinePatchRect/HBoxContainer.get_children()
@onready var slots: Array = hotbar_slots + $NinePatchRect/GridContainer.get_children()
@onready var info_panel = $InfoPanel

var ItemInHand: ItemStackGui 
var oldIndex: int = -1

func _ready():
	connectSlots()
	inventory.updated.connect(update)
	update()
	# ELIMINADO: Se borró el bucle de "get_nodes_in_group" porque causaba errores de conexión duplicada.

func connectSlots():
	for i in range(slots.size()):
		var slot = slots[i]
		slot.index = i
		
		# Conexión para el click
		var callable = Callable(self, "onSlotClicked")
		callable = callable.bind(slot)
		slot.pressed.connect(callable)
		
		# Conexión para el Hover (Panel de Info)
		# Se conecta aquí una sola vez para evitar errores.
		slot.hovering_started.connect(_on_slot_hovering_started)
		slot.hovering_ended.connect(_on_slot_hovering_ended)

func update():
	for i in range(min(inventory.slots.size(), slots.size())):
		var inventorySlot: InventorySlot = inventory.slots[i]
		
		if !inventorySlot || !inventorySlot.item: 
			if !slots[i].isEmpty():
				slots[i].takeItem()
			continue
		
		var itemStackGui: ItemStackGui = slots[i].itemStackGui
		if !itemStackGui:
			itemStackGui = ItemStackGuiClass.instantiate()
			slots[i].insert(itemStackGui)
			
		itemStackGui.inventorySlot = inventorySlot
		itemStackGui.update()

func onSlotClicked(slot):
	if slot.isEmpty() && ItemInHand:
		insertItemInSlot(slot)
		return
		
	if !ItemInHand && !slot.isEmpty():
		takeItemFromSlot(slot)
		return
		
	if ItemInHand && !slot.isEmpty():
		if slot.itemStackGui.inventorySlot.item == ItemInHand.inventorySlot.item:
			stackItems(slot)
		else:
			swapItems(slot)
		return

func takeItemFromSlot(slot):
	ItemInHand = slot.takeItem()
	add_child(ItemInHand)
	updateItemInHand()
	oldIndex = slot.index

func insertItemInSlot(slot):
	var item = ItemInHand
	remove_child(ItemInHand)
	ItemInHand = null
	slot.insert(item)
	oldIndex = -1

func swapItems(slot):
	var tempItem = slot.takeItem()
	insertItemInSlot(slot)
	ItemInHand = tempItem
	add_child(ItemInHand)
	updateItemInHand()

func stackItems(slot):
	var slotItem: ItemStackGui = slot.itemStackGui
	var maxAmount = slotItem.inventorySlot.item.maxAmountPrStack
	var totalAmount = slotItem.inventorySlot.amount + ItemInHand.inventorySlot.amount
	
	if slotItem.inventorySlot.amount == maxAmount:
		swapItems(slot)
		return
		
	if totalAmount <= maxAmount:
		slotItem.inventorySlot.amount = totalAmount
		
		if oldIndex != -1:
			inventory.remove_at_index(oldIndex)
		
		remove_child(ItemInHand)
		ItemInHand = null
		oldIndex = -1
	else:
		slotItem.inventorySlot.amount = maxAmount
		ItemInHand.inventorySlot.amount = totalAmount - maxAmount
		
	slotItem.update()
	if ItemInHand: ItemInHand.update()

func updateItemInHand():
	if !ItemInHand: return
	ItemInHand.global_position = get_global_mouse_position() - ItemInHand.size / 2

func putItemBack():
	if oldIndex < 0:
		var emptySlots = slots.filter(func (s): return s.isEmpty())
		if emptySlots.is_empty(): return
		oldIndex = emptySlots[0].index
		
	var targetSlot = slots[oldIndex]
	var _tween = create_tween()
	var targetPosition = targetSlot.global_position + targetSlot.size / 2
	_tween.tween_property(ItemInHand, "global_position", targetPosition, 0.2)
	
	await _tween.finished
	insertItemInSlot(targetSlot)

func _input(_event):
	if ItemInHand && Input.is_action_just_pressed("rightClick"):
		putItemBack()
	updateItemInHand()

func open():
	visible = true
	isOpen = true
	opened.emit()

func close():
	visible = false
	isOpen = false
	closed.emit()

func _on_slot_hovering_started(slot):
	# Verificamos que el slot tenga un ítem visual
	if !slot.isEmpty() && slot.itemStackGui.inventorySlot:
		var item_resource = slot.itemStackGui.inventorySlot.item
		if item_resource:
			info_panel.display_info(item_resource)
			# Posición ajustada con +5 píxeles para que el panel no "pise" al mouse
			info_panel.global_position = slot.global_position + Vector2(0, slot.size.y + 5)

func _on_slot_hovering_ended():
	info_panel.hide()
