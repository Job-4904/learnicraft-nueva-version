@tool
@icon( "res://npc/icons/npc.svg" )
class_name NPC extends CharacterBody2D
var do_behavior : bool = true
signal do_behavior_enabled

var state : String = "idle"
var direction : Vector2 = Vector2.DOWN
var direction_name : String = "down"

@export var npc_resource : NPCResource : set = _set_npc_resource

@onready var animation: AnimationPlayer = $AnimationPlayer
@onready var sprite: Sprite2D = $Sprite2D

# Variable de control de seguridad para las misiones/actividades
var esta_en_actividad: bool = false
var posicion_inicial_patrulla: Vector2 = Vector2.ZERO

func _ready() -> void:
	setup_npc()
	if Engine.is_editor_hint():
		return
	gather_interactables()
	do_behavior_enabled.emit()
	pass

func _physics_process(_delta: float) -> void:
	move_and_slide()

func gather_interactables() -> void:
	for c in get_children():
		if c is DialogInteraction:
			c.player_interacted.connect( _on_player_interacted )
			c.finished.connect( _on_interaction_finished )

func _on_player_interacted() -> void:
	if PlayerManager.player:
		update_direction( PlayerManager.player.global_position )
	
	state = "idle"
	velocity = Vector2.ZERO
	update_animation()
	do_behavior = false
	pass

func _on_interaction_finished() -> void:
	# >> PROTECCIÓN CRUCIAL: Si está en una actividad, ignoramos la reactivación automática
	if esta_en_actividad:
		#(">> [DEBUG] Diálogo cerrado por transición. Manteniendo NPC congelado para la actividad.")
		return
		
	state = "idle"
	update_animation()
	do_behavior = true
	do_behavior_enabled.emit()
	pass

func setup_npc() -> void:
	if npc_resource != null and sprite != null:
		sprite.texture = npc_resource.sprite
	pass

func _set_npc_resource( _npc : NPCResource ) -> void:
	npc_resource = _npc
	setup_npc()

func update_animation() -> void:
	animation.play( state + "_" + direction_name )

func update_direction( target_position : Vector2 ) -> void:
	direction = global_position.direction_to( target_position )
	update_direction_name()
	
	if direction_name == "side" and direction.x < 0:
		sprite.flip_h = true
	else:
		sprite.flip_h = false

func update_direction_name() -> void:
	var threshold : float = 0.45
	if direction.y < -threshold:
		direction_name = "up"
	elif direction.y > threshold:
		direction_name = "down"
	elif direction.x > threshold || direction.x < -threshold:
		direction_name = "side"

## --- NUEVAS FUNCIONES PARA CONTROL EXTERNO (HUERTO) ---

func congelar_npc_mirando_hacia(direccion_deseada: String = "") -> void:
	esta_en_actividad = true
	
	if posicion_inicial_patrulla == Vector2.ZERO:
		posicion_inicial_patrulla = global_position
		#(">> [DEBUG] Ubicación de patrulla original asegurada: ", posicion_inicial_patrulla)
	
	do_behavior = false
	velocity = Vector2.ZERO
	state = "idle"
	
	# Detiene los Timers de comportamiento/patrulla para que no camine internamente
	for child in get_children():
		if child.has_node("Timer"):
			child.get_node("Timer").stop()
	
	if direccion_deseada != "":
		direction_name = direccion_deseada
	elif PlayerManager.player:
		update_direction(PlayerManager.player.global_position)
			
	sprite.flip_h = (direction_name == "side" and direction.x < 0)
	update_animation()

func restaurar_npc_a_posicion_inicial() -> void:
	esta_en_actividad = false
	
	if posicion_inicial_patrulla != Vector2.ZERO:
		global_position = posicion_inicial_patrulla
		#(">> [DEBUG] NPC teletransportado de vuelta a su ruta: ", global_position)
		posicion_inicial_patrulla = Vector2.ZERO
	
	do_behavior = true
	state = "idle"
	
	# >> LA SOLUCIÓN: Reactivamos todos los temporizadores de patrulla/wander que apagamos
	for child in get_children():
		if child.has_node("Timer"):
			child.get_node("Timer").start()
	
	update_animation()
	do_behavior_enabled.emit() # Notifica a los componentes hijos que pueden retomar control
