extends Node2D
class_name ZoneActivity

@export_category("Referencias de Patrulla")
@export var patrol_component: Node 

func _ready() -> void:
	# Nos guardamos en una meta-llave secundaria para no pisar la del NPC
	Engine.set_meta("zona_actividad_huerto", self)
	
	# IMPORTANTE: Asegura que este nodo esté en el grupo "actividad_01" en el inspector de Godot
	if not is_in_group("actividad_01"):
		add_to_group("actividad_01")
	
	if not patrol_component:
		patrol_component = find_child("NpcBehaviorPatrol", true, false)
		if not patrol_component and has_node("NpcsActivity/Npc/NpcBehaviorPatrol"):
			patrol_component = get_node("NpcsActivity/Npc/NpcBehaviorPatrol")
	
	sincronizar_huerto_real_con_memoria()

## ESCANER INTELIGENTE DE NODOS REALES EN EL ESCENARIO
func sincronizar_huerto_real_con_memoria() -> void:
	if not patrol_component or not "patrol_locations" in patrol_component:
		return
		
	var puntos_ruta = patrol_component.patrol_locations
	for idx in range(puntos_ruta.size()):
		@warning_ignore("integer_division")
		var fila = idx / 6
		var celda = idx % 6
		
		if not MisionManager.huerto_persistente.has(fila):
			continue
			
		var punto_nodo = puntos_ruta[idx]
		
		if "marcador_planta_asociado" in punto_nodo and punto_nodo.marcador_planta_asociado:
			var marker = punto_nodo.marcador_planta_asociado
			var contiene_planta = false
			var tipo_planta_detectada = "vacio"
			
			if marker:
				for hijo in marker.get_children():
					if hijo.has_method("ejecutar_accion_dron"):
						contiene_planta = true
						if "tomato" in hijo.name.to_lower() or "start_tomato_frame_offset" in hijo:
							tipo_planta_detectada = "tomate"
						else:
							tipo_planta_detectada = "maiz"
						break
			
			if contiene_planta:
				MisionManager.huerto_persistente[fila][celda] = tipo_planta_detectada
			else:
				MisionManager.huerto_persistente[fila][celda] = "vacio"
