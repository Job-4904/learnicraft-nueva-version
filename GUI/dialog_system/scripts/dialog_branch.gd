@tool
@icon( "res://GUI/dialog_system/icons/answer_bubble.svg" )
class_name DialogBranch extends DialogItem

@export var text : String = "ok..." : set = _set_text

## NUEVO: Si se activa, este branch disparará la transición al huerto/actividad al ser seleccionado.
@export var es_disparador_de_actividad : bool = false

var dialog_items : Array[ DialogItem ]
var activity_node : Node = null

func _ready() -> void:
	super()
	
	if Engine.is_editor_hint():
		return
	
	for c in get_children():
		if c is DialogItem:
			dialog_items.append( c )
			
	# NUEVA LÓGICA: Si es el disparador, busca al nodo hermano "Activity" subiendo por el árbol
	if es_disparador_de_actividad:
		_buscar_nodo_actividad()
	pass


## NUEVO: Función auxiliar para encontrar el nodo de la actividad de forma segura
func _buscar_nodo_actividad() -> void:
	# Subimos en la jerarquía: DialogBranch -> DialogChoice -> DialogInteraction -> Npc
	var nodo_actual = get_parent()
	while nodo_actual != null:
		if nodo_actual.has_node("Activity"):
			activity_node = nodo_actual.get_node("Activity")
			# #("DialogBranch: Nodo 'Activity' encontrado con éxito en: ", nodo_actual.name)
			break
		nodo_actual = nodo_actual.get_parent()


## NUEVO: Esta función intercepta cuando el sistema de diálogo procesa este Branch
func al_seleccionar_opcion() -> void:
	# Si no es un disparador, no hacemos nada extra
	if not es_disparador_de_actividad:
		return
		
	print("\n>> [DEBUG BRANCH]: ¡Se seleccionó una opción disparadora de actividad!")
	
	# CORRECCIÓN DE SHADOWED VARIABLE: Quitamos el 'var' para usar la variable global de la clase de forma correcta
	if Engine.has_meta("actividad_01"):
		activity_node = Engine.get_meta("actividad_01")
		#(">> [DEBUG BRANCH]: Nodo Activity localizado mediante metadatos globales.")
		
		# Buscamos al jugador a través de tu PlayerManager global
		var player = null
		if has_node("/root/PlayerManager"):
			var pm = get_node("/root/PlayerManager")
			if "player" in pm:
				player = pm.player
			elif "local_player" in pm: # Por si acaso se llama diferente en tu sistema
				player = pm.local_player
		
		# Si por alguna razón el PlayerManager no tiene la variable expuesta, 
		# lo buscamos directamente en el grupo del jugador por código:
		if not player:
			var jugadores = get_tree().get_nodes_in_group("player")
			if jugadores.size() > 0:
				player = jugadores[0]
		
		# Si encontramos al jugador, ejecutamos la transición
		if player:
			#(">> [DEBUG BRANCH]: Jugador detectado: ", player.name, ". Lanzando transición...")
			activity_node.ejecutar_transicion_actividad(player)
		#else:
			#(">> [DEBUG BRANCH]: ERROR - No se pudo encontrar la referencia del jugador en el mundo.")
	#else:
		#(">> [DEBUG BRANCH]: ERROR - No existe el metadato 'actividad_01' en el motor.")


func _set_editor_display() -> void:
	var _p = get_parent()
	if _p is DialogChoice:
		set_related_text()
		example_dialog.set_dialog_choice( _p )
		pass
	pass


func set_related_text() -> void:
	var _p = get_parent()
	var _p2 = _p.get_parent()
	var _t = _p2.get_child( _p.get_index() - 1 )
	
	if _t is DialogText:
		example_dialog.set_dialog_text( _t )
		example_dialog.content.visible_characters = -1
	pass


func _set_text( value : String ) -> void:
	text = value
	if Engine.is_editor_hint():
		if example_dialog != null:
			_set_editor_display()
	pass
