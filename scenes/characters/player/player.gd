class_name Player
extends CharacterBody2D

@warning_ignore("unused_signal")
signal direction_changed(new_direction: Vector2)

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var hit_component: HitComponent = get_node_or_null("HitComponent") 
@onready var sprite: Sprite2D = $Sprite2D 

@export var skins_disponibles: Array[Texture2D]

@export var inventory: Inventory 
@export var current_tool: DataTypes.Tools = DataTypes.Tools.None

@export var speed: int = 40
var cardinal_direction: Vector2 = Vector2.DOWN 
var current_facing: String = "south" 
var is_moving: bool = false

func _enter_tree() -> void:
	# DETECCIÓN INTELIGENTE DE RED ONLINE:
	# Es una red de partida real si está conectada Y NO es el peer offline ficticio de simulación
	var tiene_red_partida: bool = multiplayer.multiplayer_peer and \
								  multiplayer.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED and \
								  not (multiplayer.multiplayer_peer is OfflineMultiplayerPeer)
	
	var peer_id: int = 1
	
	if tiene_red_partida:
		# Si hay red activa, el nombre del nodo asignado por el Spawner es el ID correcto
		peer_id = str(name).to_int()
		if peer_id == 0: peer_id = multiplayer.get_unique_id()
	else:
		# MODO OFFLINE / LOCAL SEGURO: La autoridad por defecto siempre es el ID 1
		peer_id = 1
	
	# Aplicamos la autoridad real calculada de manera blindada
	set_multiplayer_authority(peer_id)
	
	if has_node("MultiplayerSynchronizer"):
		$MultiplayerSynchronizer.set_multiplayer_authority(peer_id)
		
	print("--- [PLAYER LOG] --- Autoridad asignada de forma segura al ID: ", peer_id)

func _ready() -> void:
	if is_multiplayer_authority():
		PlayerManager.player = self
		if "player" in SceneManager: SceneManager.player = self
		if SaveManager.current_save and SaveManager.current_save.get("player") and SaveManager.current_save.player.get("pos_x", 0) != 0:
			global_position = Vector2(SaveManager.current_save.player.pos_x, SaveManager.current_save.player.pos_y)
			if "skin_index" in GameManager:
				_sync_skin.rpc(GameManager.skin_index)
	else:
		set_physics_process(false)
		set_process(false)
		if has_node("StateMachine"):
			$StateMachine.set_physics_process(false)
			$StateMachine.set_process(false)

func _process(_delta: float) -> void:
	if is_multiplayer_authority() and animation_player:
		# VERIFICACIÓN DE RED ONLINE REAL:
		# Evitamos disparar llamadas de red remotas si estamos jugando en modo offline
		var tiene_red_activa: bool = multiplayer.multiplayer_peer and \
									  multiplayer.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED and \
									  not (multiplayer.multiplayer_peer is OfflineMultiplayerPeer)
		
		if tiene_red_activa:
			_sync_visuals.rpc(animation_player.current_animation)

@rpc("call_remote", "unreliable")
func _sync_visuals(anim_name: String) -> void:
	if animation_player and animation_player.current_animation != anim_name:
		animation_player.play(anim_name)

func _physics_process(_delta: float) -> void:
	if not is_multiplayer_authority(): return
	if SceneManager.is_transitioning:
		velocity = Vector2.ZERO 
		move_and_slide()
		return 
	
	handle_input()
	move_and_slide()
	update_state_visuals()

func handle_input() -> void:
	var move_direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	
	if move_direction != Vector2.ZERO:
		velocity = move_direction * speed 
		is_moving = true
		
		if abs(move_direction.x) > abs(move_direction.y):
			current_facing = "west" if move_direction.x < 0 else "east"
		else:
			current_facing = "north" if move_direction.y < 0 else "south"
	else:
		velocity = velocity.move_toward(Vector2.ZERO, speed * 0.4)
		if velocity.length() < 2:
			velocity = Vector2.ZERO
			is_moving = false

func update_state_visuals() -> void:
	if not animation_player: return
	var anim_name = ("walk_" if is_moving else "idle_") + current_facing
	if animation_player.current_animation != anim_name:
		animation_player.play(anim_name)

func _on_hurt_box_area_entered(area: Area2D) -> void:
	if not is_multiplayer_authority(): return
	if area.has_method("collect"): area.collect(inventory)

func _unhandled_input(_event: InputEvent) -> void:
	if not is_multiplayer_authority(): return
	if Input.is_action_just_pressed("interact"): PlayerManager.interact_pressed.emit()

@rpc("any_peer", "call_local", "reliable")
func _sync_skin(skin_id: int) -> void:
	if skins_disponibles.size() > 0 and skin_id < skins_disponibles.size():
		sprite.texture = skins_disponibles[skin_id]
