@tool
extends NPCBehavior
class_name DronePathController

const COLORS = [ Color(1,0,0), Color(1,1,0), Color(0,1,0), Color(0,1,1), Color(0,0,1), Color(1,0,1) ]
@export var walk_speed : float = 120.0 

var patrol_locations : Array[ DroneLocation ] = []
var viajando : bool = false
var nodo_actual_idx : int = 0

# 🌟 CONTROL DE ESPERA DINÁMICA POR CÓDIGO
var actividad_completada : bool = true 

# VARIABLE DE SEGURIDAD: Almacena al dron real sin importar su tipo de clase estricta
var dron_real : CharacterBody2D 

# 📍 CONTADOR INFALIBLE DE RESOLUCIÓN DE RAÍZ
var pasos_completados : int = 0

signal destino_alcanzado

func _ready() -> void:
	await get_tree().process_frame
	gather_patrol_locations()
	
	if Engine.is_editor_hint():
		child_entered_tree.connect( gather_patrol_locations )
		child_order_changed.connect( gather_patrol_locations )
		return
	
	super()
	
	# Reseteamos el contador al encender el dron
	pasos_completados = 0
	
	if not npc:
		dron_real = get_parent() as CharacterBody2D
	else:
		dron_real = npc
		
	if patrol_locations.size() > 0 and dron_real:
		var punto_inicio = patrol_locations[0]
		dron_real.global_position = punto_inicio.target_position
		nodo_actual_idx = 0
		print("🚁 [DRONE]: ¡Inicializado y posicionado con éxito en el Nodo 0!: ", dron_real.global_position)
	else:
		print("❌ [DRONE ERR]: No se pudo posicionar al inicio. Verifica que tenga hijos DroneLocation.")

	set_process(true)
	set_physics_process(true)

func _physics_process(_delta: float) -> void:
	if Engine.is_editor_hint() or not dron_real: return
	
	if viajando:
		dron_real.move_and_slide()

## MÉTODO POR ÍNDICE (RECOMENDADO): Viaja a un nodo de ruta específico
func viajar_a_nodo_por_indice(indice: int) -> void:
	if not dron_real or patrol_locations.size() == 0: return
	
	if indice < 0 or indice >= patrol_locations.size():
		push_error("❌ [DRONE ERROR]: Se pidió ir al índice %d, pero no existe." % indice)
		return
		
	var nodo_destino = patrol_locations[indice]
	var destino_pos = nodo_destino.target_position
	
	viajando = true
	
	if dron_real.has_method("forzar_estado_vuelo"):
		dron_real.forzar_estado_vuelo("walk")
	elif "state" in dron_real:
		dron_real.state = "walk"
	
	var direction = dron_real.global_position.direction_to(destino_pos)
	if "direction" in dron_real: dron_real.direction = direction
	dron_real.velocity = walk_speed * direction
	
	if dron_real.has_method("update_direction"): dron_real.update_direction(destino_pos)
	if dron_real.has_method("update_animation"): dron_real.update_animation()
	
	# Bucle de acercamiento por aproximación física
	while dron_real.global_position.distance_to(destino_pos) > 4.0:
		direction = dron_real.global_position.direction_to(destino_pos)
		dron_real.velocity = walk_speed * direction
		if dron_real.has_method("update_direction"): 
			dron_real.update_direction(destino_pos)
		await get_tree().physics_frame
	
	# Sincronización exacta al llegar
	dron_real.global_position = destino_pos
	viajando = false
	nodo_actual_idx = indice
	dron_real.velocity = Vector2.ZERO
	
	if dron_real.has_method("forzar_estado_vuelo"):
		dron_real.forzar_estado_vuelo("idle")
	elif "state" in dron_real:
		dron_real.state = "idle"
		
	if dron_real.has_method("update_animation"): dron_real.update_animation()
	
	print("📍 [COORDENADAS] Dron Global: %s | Nodo Destino Fijo: %s" % [str(dron_real.global_position), str(destino_pos)])
	print("✅ [DRONE]: ¡El robot logró llegar a la coordenada de patrulla con éxito!")
	
	# 🌟 CONTADOR DE ÉXITO FÍSICO
	pasos_completados += 1
	_verificar_sobreescritura_total_victoria()
	
	# Lógica de espera acumulativa orgánica
	var _wait_acumulada : float = nodo_destino.wait_time
	while not actividad_completada:
		_wait_acumulada += 1.0 
		if "state" in dron_real: dron_real.state = "idle"
		if dron_real.has_method("update_animation"): dron_real.update_animation()
		await get_tree().create_timer(1.0).timeout 
		
	_wait_acumulada = 0.0
	destino_alcanzado.emit()

## MÉTODO POR COORDENADAS COPIA: Ajustado con autodetección de nodo
func volar_a_coordenada(destino: Vector2) -> void:
	if not dron_real: return
	
	var destino_final = destino
	var offset_local = destino - dron_real.global_position
	var nodo_detectado : DroneLocation = null
	
	for nodo in patrol_locations:
		if nodo.position.distance_to(offset_local) < 2.0:
			destino_final = nodo.target_position
			nodo_detectado = nodo
			break
			
	viajando = true
	if "state" in dron_real: dron_real.state = "walk"
	
	var direction = dron_real.global_position.direction_to(destino_final)
	dron_real.velocity = walk_speed * direction
	if dron_real.has_method("update_direction"): dron_real.update_direction(destino_final)
	if dron_real.has_method("update_animation"): dron_real.update_animation()
	
	while dron_real.global_position.distance_to(destino_final) > 4.0:
		direction = dron_real.global_position.direction_to(destino_final)
		dron_real.velocity = walk_speed * direction
		if dron_real.has_method("update_direction"): dron_real.update_direction(destino_final)
		await get_tree().physics_frame
		
	dron_real.global_position = destino_final
	viajando = false
	dron_real.velocity = Vector2.ZERO
	if "state" in dron_real: dron_real.state = "idle"
	if dron_real.has_method("update_animation"): dron_real.update_animation()
	
	print("📍 [COORDENADAS VECTOR] Dron Global: %s | Destino Real Fijo: %s" % [str(dron_real.global_position), str(destino_final)])
	print("✅ [DRONE]: ¡El robot logró llegar a la coordenada de patrulla con éxito!")
	
	# 🌟 CONTADOR DE ÉXITO FÍSICO EN RUTAS BASADAS EN COORDENADAS DIRECTAS
	pasos_completados += 1
	_verificar_sobreescritura_total_victoria()
	
	var _wait_acumulada : float = nodo_detectado.wait_time if nodo_detectado else 0.0
	while not actividad_completada:
		_wait_acumulada += 1.0
		if "state" in dron_real: dron_real.state = "idle"
		if dron_real.has_method("update_animation"): dron_real.update_animation()
		await get_tree().create_timer(1.0).timeout
		
	_wait_acumulada = 0.0
	destino_alcanzado.emit()

# 📍 🛡️ DOMINIO TOTAL INFALIBLE: Fuerza e inyecta la victoria directo al asistente
func _verificar_sobreescritura_total_victoria() -> void:
	if pasos_completados >= 6:
		print("🎉 [DRONE PAD CONTROLLER]: Se han alcanzado las 6 coordenadas con éxito. Forzando reescritura total.")
		
		# 🌟 ¡NUEVA INYECCIÓN PRO!: Otorgamos un punto de experiencia al jugador de forma global
		if LevelManager:
			LevelManager.ganar_xp()
		
		# Forzamos los bloqueos y flags estáticos de victoria en cascada
		ValidadorHuerto.mision_ya_ganada = true
		MisionManager.tutorial_bloqueo_activo = true
		
		# Localizamos el sistema de diálogos y modificamos su texto por encima de todo
		if is_inside_tree() and get_tree().root.has_node("DialogGuideSystem"):
			var system = get_tree().root.get_node("DialogGuideSystem")
			
			# Creamos el recurso de texto adecuado
			var item_victoria = DialogGuideText.new()
			item_victoria.text = "¡Misión cumplida con éxito! Selecciona [X] para salir. Si deseas realizar otra actividad en mi huerto para seguir aprendiendo programación y lógica, ¡regresa cuando quieras!"
			
			# Forzamos el despliegue inmediato en pantalla
			system.set_dialog_text(item_victoria)
			
		# Reseteamos el contador local para futuras actividades limpias
		pasos_completados = 0

func gather_patrol_locations( _n : Node = null ) -> void:
	patrol_locations = []
	for c in get_children():
		if c is DroneLocation: 
			patrol_locations.append( c )
	
	if Engine.is_editor_hint():
		if patrol_locations.size() > 0:
			for i in patrol_locations.size():
				var _p = patrol_locations[ i ] as DroneLocation
				if not _p.transform_changed.is_connected( gather_patrol_locations ):
					_p.transform_changed.connect( gather_patrol_locations )
				_p.update_label( str(i) )
				_p.modulate = _get_color_by_index( i )
				
				var _next : DroneLocation
				if i < patrol_locations.size() - 1:
					_next = patrol_locations[ i + 1 ]
				else:
					_next = patrol_locations[ 0 ]
				_p.update_line( _next.position )

func _get_color_by_index( i : int ) -> Color:
	return COLORS[ i % COLORS.size() ]
