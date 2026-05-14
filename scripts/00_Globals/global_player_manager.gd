extends Node

# Esta es la ruta al RECURSO .tres que el video dice que 'ambos referencian'
var INVENTORY_DATA : InventoryData = preload("res://GUI/Inventory/player_inventory.tres")
var player: Player

@warning_ignore("unused_signal")
signal interact_pressed
