extends Node

const SAVE_PATH = "user://"

signal game_loaded
signal game_saved

var current_save : Dictionary = {
	"scene_path" = "res://scenes/levels/world.tscn", # Ruta por defecto segura
	"player" = {
		"hp" = 1,
		"max_hp" = 1,
		"pos_x" = 0,
		"pos_y" = 0
	},
	"items" = [],
	"persistence" = [],
	"quests" = [],
}

func _ready() -> void:
	call_deferred("check_for_autosave")

func check_for_autosave() -> void:
	if FileAccess.file_exists(SAVE_PATH + "save.sav"):
		load_game()

# --- FUNCIONES DE ACTUALIZACIÓN (PRE-GUARDADO) ---

func update_player_data() -> void:
	if PlayerManager.player:
		# Verificamos si estamos en una escena marcada como interior
		var es_interior = get_tree().current_scene.is_in_group("interiores")
		
		if not es_interior:
			# SOLO guardamos posición si estamos en el mundo abierto
			current_save.player.pos_x = PlayerManager.player.global_position.x
			current_save.player.pos_y = PlayerManager.player.global_position.y
			# print("SISTEMA: Posición exterior actualizada.")
		else:
			# Si es interior, NO actualizamos posición para mantener el punto de retorno
			pass

func update_scene_path() -> void:
	var es_interior = get_tree().current_scene.is_in_group("interiores")
	
	if not es_interior:
		# Solo guardamos la escena si es el mundo exterior
		current_save.scene_path = get_tree().current_scene.scene_file_path
		#print("SISTEMA: Escena de mundo exterior registrada.")
	else:
		# Si estamos en interior, el archivo mantendrá la última escena de exterior válida
		print("SISTEMA: Escena protegida. Se mantiene el retorno al mundo exterior.")

func update_item_data() -> void:
	if PlayerManager.INVENTORY_DATA:
		current_save.items = PlayerManager.INVENTORY_DATA.get_save_data()

# func update_quest_data() -> void:
#	current_save.quests = QuestManager.current_quests

# --- FLUJO PRINCIPAL DE PERSISTENCIA ---

func save_game() -> void:
	update_player_data()
	update_scene_path()
	update_item_data()
	# update_quest_data() 
	
	var file := FileAccess.open( SAVE_PATH + "save.sav", FileAccess.WRITE )
	if file:
		var save_json = JSON.stringify( current_save )
		file.store_line( save_json )
		game_saved.emit()

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH + "save.sav"): 
		return
		
	var file := FileAccess.open( SAVE_PATH + "save.sav", FileAccess.READ )
	var json := JSON.new()
	var error = json.parse( file.get_line() )
	
	if error != OK:
		printerr("ERROR: No se pudo parsear el archivo de guardado.")
		return
		
	current_save = json.get_data() as Dictionary
	
	# Asegurar claves mínimas para evitar crashes
	if not current_save.has("persistence"): current_save["persistence"] = []
	if not current_save.has("quests"): current_save["quests"] = []
	
	# --- BLINDAJE ANTI-BUCLE ---
	# Si por alguna razón el archivo tiene una casa como escena de carga, forzamos el mundo.
	if current_save.scene_path.contains("Casa") or current_save.scene_path == "":
		current_save.scene_path = "res://scenes/levels/world.tscn" 
	
	# Cambiar de escena usando el SceneManager para consistencia
	if get_tree().current_scene.scene_file_path != current_save.scene_path:
		SceneManager.change_scene(current_save.scene_path, "")
		await get_tree().process_frame
		await get_tree().process_frame
	
	# Cargar posición del jugador (Ahora sincronizada con la escena de exterior)
	if PlayerManager.player:
		PlayerManager.player.global_position = Vector2(
			current_save.player.pos_x,
			current_save.player.pos_y
		)
	
	# Cargar Inventario
	if current_save.has("items") and PlayerManager.INVENTORY_DATA:
		PlayerManager.INVENTORY_DATA.parse_save_data( current_save.items )
	
	# Cargar Misiones
	# QuestManager.current_quests = current_save.quests
	
	game_loaded.emit()
	#print("SISTEMA: Partida cargada y sincronizada en el exterior.")

# --- PERSISTENCIA DE OBJETOS (Cofres, etc.) ---

func add_persistent_value( value : String ) -> void:
	if not current_save.has("persistence"):
		current_save["persistence"] = []
		
	if check_persistent_value( value ) == false:
		current_save.persistence.append( value )

func check_persistent_value( value : String ) -> bool:
	if not current_save.has("persistence"):
		return false
		
	var p = current_save.persistence as Array
	return p.has( value )
