#class_name Player
extends CharacterBody2D

# --- REFERENCIAS (Componentes y Herramientas) ---
@onready var hit_component: HitComponent = $HitComponent
@export var current_tool: DataTypes.Tools = DataTypes.Tools.None

# --- REFERENCIAS (Inventario y Animación) ---
@export var inventory: Inventory 

# --- VARIABLES DE MOVIMIENTO ---
@export var speed: int = 50 # Un poco más rápido para Sprout Lands
var player_direction: Vector2 = Vector2.DOWN

#func _ready() -> void:
#	# Registro para la cámara y el SceneManager
#	SceneManager.player = self 
#	
#	# Conexión de herramientas de Crop Tales
#	if ToolManager:
#		ToolManager.tool_selected.connect(on_tool_selected)

func _physics_process(_delta: float) -> void:
	# Si NO estás usando una Máquina de Estados para moverte, 
	# descomenta las siguientes dos líneas:
	# handle_input()
	# move_and_slide()
	pass

func handle_input() -> void:
	var move_direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = move_direction * speed
	
	if move_direction != Vector2.ZERO:
		player_direction = move_direction

# --- LÓGICA DE HERRAMIENTAS (Crop Tales) ---
func on_tool_selected(tool: DataTypes.Tools) -> void:
	current_tool = tool
	if hit_component:
		hit_component.current_tool = tool

# --- LÓGICA DE RECOLECCIÓN (Ninja) ---
func _on_hurt_box_area_entered(area: Area2D) -> void:
	# Esto permite recoger las semillas y objetos del suelo
	if area.has_method("collect"):
		area.collect(inventory)
