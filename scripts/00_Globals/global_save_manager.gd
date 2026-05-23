extends Node

const SAVE_PATH = "user://"

signal game_loaded
signal game_saved

var current_save : Dictionary = {
	"scene_path" = "res://scenes/levels/world.tscn", 
	"player" = {
		"hp" = 1,
		"max_hp" = 1,
		"pos_x" = 0,
		"pos_y" = 0
	},
	"items" = [],
	"persistence" = [],
	"quests" = [],
	"persistent_objects" = {} # Contenedor seguro para cofres, puertas e interruptores
}

func update_player_data() -> void:
	if PlayerManager.player and is_instance_valid(PlayerManager.player):
		var es_interior = get_tree().current_scene.is_in_group("interiores")
		if not es_interior:
			current_save.player.pos_x = PlayerManager.player.global_position.x
			current_save.player.pos_y = PlayerManager.player.global_position.y

func update_scene_path() -> void:
	var es_interior = get_tree().current_scene.is_in_group("interiores")
	if not es_interior:
		current_save.scene_path = get_tree().current_scene.scene_file_path

func update_item_data() -> void:
	if PlayerManager.INVENTORY_DATA:
		current_save.items = PlayerManager.INVENTORY_DATA.get_save_data()

func save_game() -> void:
	# No guardar si estamos en el menú de red principal o si no se ha iniciado la red
	if get_tree().current_scene.name == "multiplayerScene" or multiplayer.multiplayer_peer == null:
		return
	update_player_data()
	update_scene_path()
	update_item_data()
	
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
		return
		
	current_save = json.get_data() as Dictionary
	
	# Asegurar inicialización de llaves críticas para evitar caídas por nulidad
	if not current_save.has("persistence"): current_save["persistence"] = []
	if not current_save.has("quests"): current_save["quests"] = []
	if not current_save.has("persistent_objects"): current_save["persistent_objects"] = {}
	
	# BLINDAJE RED: Forzamos la escena del mundo multijugador base corregida
	current_save.scene_path = "res://scenes/levels/world.tscn" 
	
	# Cargamos el inventario en memoria silenciosa
	if current_save.has("items") and PlayerManager.INVENTORY_DATA:
		PlayerManager.INVENTORY_DATA.parse_save_data( current_save.items )
	
	game_loaded.emit()

# COMPLEMENTO DE CONTROL DE ENTORNO PERSISTENTE (Cofres, Puertas)

func check_persistent_value(unique_name: String) -> bool:
	if not current_save.has("persistent_objects"):
		current_save["persistent_objects"] = {}
	
	if current_save["persistent_objects"].has(unique_name):
		return current_save["persistent_objects"][unique_name]
	
	return false

func add_persistent_value(unique_name: String) -> void:
	if not current_save.has("persistent_objects"):
		current_save["persistent_objects"] = {}
	
	current_save["persistent_objects"][unique_name] = true
	call_deferred("save_game")
