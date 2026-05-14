class_name Player
extends CharacterBody2D

# --- SEÑALES ---
signal direction_changed(new_direction: Vector2)

# --- REFERENCIAS DE NODOS (LPC Plugin & Core) ---
@onready var animated_sprite: LPCAnimatedSprite2D = $LPCAnimatedSprite2D
@onready var hit_component: HitComponent = $HitComponent

# --- REFERENCIAS DE RECURSOS & INVENTARIO ---
@export var inventory: Inventory 
@export var current_tool: DataTypes.Tools = DataTypes.Tools.None

# --- VARIABLES DE MOVIMIENTO ---
@export var speed: int = 60 
var player_direction: Vector2 = Vector2.ZERO # Vector de entrada bruto
var cardinal_direction: Vector2 = Vector2.DOWN # Dirección fija para interacciones

func _ready() -> void:
	# Registro en Singletons para persistencia y gestión de escena
	PlayerManager.player = self
	SceneManager.player = self 
	
	# Carga de posición desde el sistema de guardado (PostgreSQL persistencia)
	if SaveManager.current_save.player.pos_x != 0:
		global_position = Vector2(
			SaveManager.current_save.player.pos_x,
			SaveManager.current_save.player.pos_y
		)
	
	# Conexión opcional con el ToolManager
	# if ToolManager:
	# 	ToolManager.tool_selected.connect(on_tool_selected)

func _physics_process(_delta: float) -> void:
	# Procesamos la dirección cardinal para el sistema de interacciones
	# Independientemente de si el movimiento lo hace la StateMachine o handle_input
	if SceneManager.is_transitioning:
		velocity = Vector2.ZERO # Detenemos el movimiento actual
		move_and_slide()
		return # Salimos de la función para ignorar los inputs de WASD
	
	_update_cardinal_direction()

func _update_cardinal_direction() -> void:
	# Obtenemos la intención de movimiento del usuario
	var move_input = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	
	if move_input == Vector2.ZERO:
		return

	var new_dir: Vector2 = cardinal_direction
	
	# Lógica de priorización de ejes (Evita diagonales en la lógica de interacción)
	if abs(move_input.x) > abs(move_input.y):
		new_dir = Vector2.LEFT if move_input.x < 0 else Vector2.RIGHT
	else:
		new_dir = Vector2.UP if move_input.y < 0 else Vector2.DOWN
	
	# Si la dirección cardinal cambió, notificamos al InteractionsHost
	if new_dir != cardinal_direction:
		cardinal_direction = new_dir
		direction_changed.emit(cardinal_direction)
		# Debug para verificar en consola durante el desarrollo
		# print("Player: Nueva dirección cardinal establecida: ", cardinal_direction)

func handle_input() -> void:
	# Función para movimiento simple (si no se usa StateMachine en algún estado)
	var move_direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = move_direction * speed
	
	if move_direction != Vector2.ZERO:
		player_direction = move_direction

# --- LÓGICA DE HERRAMIENTAS & SISTEMA DE HIT ---
func on_tool_selected(tool: DataTypes.Tools) -> void:
	current_tool = tool
	if hit_component:
		hit_component.current_tool = tool

# --- LÓGICA DE RECOLECCIÓN (Mundo Abierto / Sandbox) ---
func _on_hurt_box_area_entered(area: Area2D) -> void:
	if area.has_method("collect"):
		area.collect(inventory)

func _unhandled_input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("interact"):
		PlayerManager.interact_pressed.emit()
