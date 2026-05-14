@tool
class_name TreasureChest extends Node2D

@export var item_data : ItemData : set = _set_item_data
@export var quantity : int = 1 : set = _set_quantity

var is_open : bool = false

@onready var sprite: Sprite2D = $ItemSprite
@onready var label: Label = $ItemSprite/Label
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var interact_area: Area2D = $Area2D
@onready var is_open_data: PersistentDataHandler = $IsOpen

func _ready() -> void:
	_update_texture()
	_update_label()
	
	if Engine.is_editor_hint():
		return
		
	interact_area.area_entered.connect( _on_area_enter )
	interact_area.area_exited.connect( _on_area_exit )
	
	# Conectamos la señal de persistencia antes de intentar cargar el estado
	is_open_data.data_loaded.connect( set_chest_state )
	
	# Intentamos establecer el estado inicial por si los datos ya están listos
	set_chest_state()

func set_chest_state() -> void:
	# Sincronizamos la variable local con la del Handler de datos
	is_open = is_open_data.value
	
	if is_open:
		# Si ya estaba abierto en el guardado, saltamos directo al frame final
		animation_player.play("opened")
	else:
		# Si no, se mantiene visualmente cerrado
		animation_player.play("closed")

func player_interact() -> void:
	if is_open:
		return
		
	is_open = true
	
	# IMPORTANTE: Informamos al sistema de persistencia que este cofre cambió
	is_open_data.set_value()
	
	# Ejecutamos la animación de apertura (la que tiene sonido/partículas)
	animation_player.play("open_chest")
	
	# Lógica de entrega de ítems
	if item_data and quantity > 0:
		PlayerManager.INVENTORY_DATA.add_item( item_data, quantity )
	else:
		printerr("No Items in Chest!")
		push_error("No Items in Chest! Chest Name: ", name)

func _on_area_enter( _a : Area2D ) -> void:
	# Usamos el PlayerManager para detectar la pulsación de tecla de interacción
	if not PlayerManager.interact_pressed.is_connected( player_interact ):
		PlayerManager.interact_pressed.connect( player_interact )

func _on_area_exit( _a : Area2D ) -> void:
	if PlayerManager.interact_pressed.is_connected( player_interact ):
		PlayerManager.interact_pressed.disconnect( player_interact )

func _set_item_data( value : ItemData ) -> void:
	item_data = value
	_update_texture()

func _set_quantity( value : int ) -> void:
	quantity = value
	_update_label()

func _update_texture() -> void:
	if item_data and sprite:
		sprite.texture = item_data.texture

func _update_label() -> void:
	if label:
		label.text = "x" + str(quantity) if quantity > 1 else ""
