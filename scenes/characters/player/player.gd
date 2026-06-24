class_name Player
extends CharacterBody2D

@warning_ignore("unused_signal")
signal direction_changed(new_direction: Vector2)

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var sprite: Sprite2D = $Sprite2D 

# MODIFICADO: Tipado estricto al nuevo recurso contenedor
@export var skins_disponibles: Array[SkinResource]

@export var inventory: Inventory 

@export var speed: int = 40
var cardinal_direction: Vector2 = Vector2.DOWN 
var current_facing: String = "south" 
var is_moving: bool = false

# NUEVO: Control exclusivo para la actividad del huerto.
# Al ser independiente de SceneManager, entrar a casas u otros triggers ordinarios NO lo afectará.
var movimiento_bloqueado: bool = false

func _enter_tree() -> void:
	var tiene_red_partida: bool = multiplayer.multiplayer_peer and \
								  multiplayer.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED and \
								  not (multiplayer.multiplayer_peer is OfflineMultiplayerPeer)
	
	var peer_id: int = 1
	
	if tiene_red_partida:
		peer_id = str(name).to_int()
		if peer_id == 0: peer_id = multiplayer.get_unique_id()
	else:
		peer_id = 1
	
	set_multiplayer_authority(peer_id)
	
	if has_node("MultiplayerSynchronizer"):
		$MultiplayerSynchronizer.set_multiplayer_authority(peer_id)
		
	print("--- [PLAYER LOG] --- Autoridad asignada de forma segura al ID: ", peer_id)

func _ready() -> void:
	PlayerManager.player = self 
	var peer_id: int = str(name).to_int()
	if peer_id == 0: peer_id = multiplayer.get_unique_id()

	if is_multiplayer_authority():
		PlayerManager.player = self
		if "player" in SceneManager: SceneManager.player = self
		if SaveManager.current_save and SaveManager.current_save.get("player") and SaveManager.current_save.player.get("pos_x", 0) != 0:
			global_position = Vector2(SaveManager.current_save.player.pos_x, SaveManager.current_save.player.pos_y)
			
		# Sincronizamos la skin a los demás peers de forma remota y local
		if "skin_index" in GameManager:
			_sync_skin.rpc(GameManager.skin_index)
	else:
		set_physics_process(false)
		set_process(false)
		if has_node("StateMachine"):
			$StateMachine.set_physics_process(false)
			$StateMachine.set_process(false)
			
	# AÑADIDO: Carga defensiva instantánea. Si el NetworkManager ya sabe qué skin 
	# le toca a este Peer ID, la dibuja al instante sin esperar la latencia del RPC.
	if GameManager.Players.has(peer_id) and GameManager.Players[peer_id].has("skin_index"):
		_aplicar_textura_skin(GameManager.Players[peer_id]["skin_index"])

func _process(_delta: float) -> void:
	if is_multiplayer_authority() and animation_player:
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
	# NUEVO: Interceptamos el movimiento físico del mando/teclado si está en la actividad.
	# Esto congela los vectores de velocidad, pero mantiene libre los eventos de entrada de texto de la UI.
	if movimiento_bloqueado:
		velocity = Vector2.ZERO
		is_moving = false
		return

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
	
	# 1. Armamos el nombre base de la animación (ej: "idle_south")
	var anim_name = ("walk_" if is_moving else "idle_") + current_facing
	
	# 2. Le agregamos el prefijo de tu librería "player/"
	var anim_completa = "player/" + anim_name
	
	# 3. La reproducimos usando el nombre completo
	if animation_player.current_animation != anim_completa:
		animation_player.play(anim_completa)

func _on_hurt_box_area_entered(area: Area2D) -> void:
	if not is_multiplayer_authority(): return
	if area.has_method("collect"): area.collect(inventory)

func _unhandled_input(_event: InputEvent) -> void:
	if not is_multiplayer_authority(): return
	if Input.is_action_just_pressed("interact"): PlayerManager.interact_pressed.emit()

@rpc("any_peer", "call_local", "reliable")
func _sync_skin(skin_id: int) -> void:
	_aplicar_textura_skin(skin_id)

# AÑADIDO: Función interna modular para leer la hoja de sprites del recurso
func _aplicar_textura_skin(skin_id: int) -> void:
	if skins_disponibles.size() > 0 and skin_id < skins_disponibles.size():
		var data_skin = skins_disponibles[skin_id]
		if data_skin and data_skin.sprite_sheet and sprite:
			# Extraemos la textura real que el AnimationPlayer va a trocear
			sprite.texture = data_skin.sprite_sheet

## NUEVO: Fuerza la dirección del personaje ("north", "south", etc.) y actualiza 
## la hoja de animación de forma inmediata para el peer local y la red.
func forzar_direccion_mirada(direccion: String) -> void:
	current_facing = direccion
	is_moving = false
	velocity = Vector2.ZERO
	update_state_visuals()
	
	if is_multiplayer_authority() and animation_player:
		var tiene_red_activa: bool = multiplayer.multiplayer_peer and \
									  multiplayer.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED and \
									  not (multiplayer.multiplayer_peer is OfflineMultiplayerPeer)
		if tiene_red_activa:
			_sync_visuals.rpc(animation_player.current_animation)
