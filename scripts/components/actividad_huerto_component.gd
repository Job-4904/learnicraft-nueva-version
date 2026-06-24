extends Node
class_name ActividadHuertoComponent

const UI_HUERTO_PATH = "res://scenes/ui_definitive/ActivityUI.tscn"
const CORN_SCENE = preload("res://scenes/objects/plants/coin.tscn")
const TOMATO_SCENE = preload("res://scenes/objects/plants/tomato.tscn")

@export var dron_npc: Node2D 

var esta_ejecutando_cola: bool = false
var UI_wrapper_ref: Node = null

func _enter_tree() -> void:
	Engine.set_meta("componente_logica_huerto", self)

func iniciar_mision_huerto_npc() -> void:
	var datos_mision = MisionManager.generar_actividad_aleatoria()
	
	# 🌟 Sincronizamos y encendemos ÚNICAMENTE los labels del surco objetivo
	actualizar_labels_flotantes_huerto(true)
	
	var canvas_layer = get_tree().current_scene.get_node_or_null("CanvasLayer")
	if canvas_layer:
		UI_wrapper_ref = canvas_layer.get_node_or_null("ActivityWrapper")
		
		if not UI_wrapper_ref:
			var escena_ui = load(UI_HUERTO_PATH)
			if escena_ui:
				UI_wrapper_ref = escena_ui.instantiate()
				UI_wrapper_ref.name = "ActivityWrapper"
				canvas_layer.add_child(UI_wrapper_ref)
				
		var ui_instancia = UI_wrapper_ref.get_node_or_null("ActivityUI")
		if ui_instancia:
			if ui_instancia.has_method("configurar_mision_actual"):
				ui_instancia.configurar_mision_actual(datos_mision["tipo"], datos_mision["surco"])
			UI_wrapper_ref.visible = true

func ocultar_interfaz_huerto() -> void:
	if UI_wrapper_ref:
		UI_wrapper_ref.visible = false
	
	# 🌟 Apagamos absolutamente todos los labels al cerrar la interfaz
	actualizar_labels_flotantes_huerto(false)

# 🌟 FILTRADO INTELIGENTE DE LABELS: Solo abre el ojo en el surco de la misión
func actualizar_labels_flotantes_huerto(mostrar: bool) -> void:
	var robot = dron_npc
	if not robot:
		var actividad_mundo = Engine.get_meta("actividad_01") as ZoneActivity
		if actividad_mundo and actividad_mundo.npc_padre:
			robot = actividad_mundo.npc_padre
			
	if not robot: return
	var controlador_ruta = robot.get_node_or_null("NpcBehaviorPatrol")
	if not controlador_ruta or not "patrol_locations" in controlador_ruta: return
	
	var puntos_ruta = controlador_ruta.patrol_locations
	
	# Obtenemos directamente cuál es la fila que el Manager eligió para la misión activa
	var surco_activo = MisionManager.surco_mision_activo
	
	for idx in range(puntos_ruta.size()):
		var nodo_celda = puntos_ruta[idx]
		if nodo_celda and nodo_celda.has_method("mostrar_valor_en_pantalla"):
			@warning_ignore("integer_division")
			var fila = idx / 6
			var celda = idx % 6
			
			# 🎯 CONDICIÓN MAESTRA: Se muestra si la interfaz está abierta Y SI pertenece a la fila de la misión
			var debe_mostrarse = mostrar and (fila == surco_activo)
			
			if debe_mostrarse:
				if MisionManager.huerto_persistente.has(fila) and celda < MisionManager.huerto_persistente[fila].size():
					var valor_ram = MisionManager.huerto_persistente[fila][celda]
					var texto_formateado = str(valor_ram)
					
					# Adaptación de textos para que el jugador entienda qué hay en la memoria RAM
					if typeof(valor_ram) == TYPE_STRING:
						if valor_ram == "vacio": texto_formateado = "Vacío"
						elif valor_ram == "tomate": texto_formateado = "🍅 Tomate"
						elif valor_ram == "maiz": texto_formateado = "🌽 Maíz"
						elif valor_ram == "fruto": texto_formateado = "✨ Fruto"
					elif typeof(valor_ram) == TYPE_BOOL:
						# Muestra "True" o "False" directamente para las misiones booleanas
						texto_formateado = "True" if valor_ram else "False"
					
					# Encendemos este Label específico
					nodo_celda.mostrar_valor_en_pantalla(texto_formateado, true)
			else:
				# Si la celda es de otra fila o terminó la partida, cerramos el "ojo" por completo
				nodo_celda.mostrar_valor_en_pantalla("", false)

func procesar_lote_de_instrucciones(cola: Array[Dictionary]) -> void:
	if esta_ejecutando_cola: return
	
	var robot = dron_npc
	if not robot:
		var actividad_mundo = Engine.get_meta("actividad_01") as ZoneActivity
		if actividad_mundo and actividad_mundo.npc_padre:
			robot = actividad_mundo.npc_padre
			
	if not robot:
		push_error("❌ [COMPONENTE HUERTO]: No se encontró ningún dron asignado.")
		return
		
	var controlador_ruta = robot.get_node_or_null("NpcBehaviorPatrol")
	if not controlador_ruta or not "patrol_locations" in controlador_ruta: return
		
	var puntos_ruta = controlador_ruta.patrol_locations
	esta_ejecutando_cola = true
	
	for instruccion in cola:
		var celda_objetivo = instruccion["celda_inicio"].to_int()
		var fila = instruccion["fila_idx"]          
		var accion = instruccion["accion_txt"]      
		var operador = instruccion["operador_txt"]
		var valor_txt = instruccion["valor_txt"]
		
		await _procesar_evaluacion_celda(celda_objetivo, fila, operador, valor_txt, puntos_ruta, controlador_ruta, accion)
				
	esta_ejecutando_cola = false

func _procesar_evaluacion_celda(i: int, fila: int, operador: String, valor_txt: String, puntos_ruta: Array, controlador_ruta: Node, accion: String) -> void:
	var valor_actual = MisionManager.huerto_persistente[fila][i]
	
	if _evaluar_condicion_python(valor_actual, operador, valor_txt):
		if fila != MisionManager.surco_mision_activo: return
		
		var mision_tipo = MisionManager.mision_actual_tipo
		var accion_correcta = false
		
		if mision_tipo == "Sembrar Tomate" and (accion == "Sembrar Tomate" or accion == "Sembrar"):
			accion_correcta = true
		elif mision_tipo == "Sembrar Maíz" and (accion == "Sembrar Maíz" or accion == "Sembrar"):
			accion_correcta = true
		elif accion == mision_tipo:
			accion_correcta = true
			
		if not accion_correcta: return
		
		var indice_nodo_real = (fila * 6) + i
		if indice_nodo_real < puntos_ruta.size():
			var punto_destino = puntos_ruta[indice_nodo_real]
			
			if controlador_ruta.has_method("viajar_a_nodo_por_indice"):
				await controlador_ruta.viajar_a_nodo_por_indice(indice_nodo_real)
			elif controlador_ruta.has_method("volar_a_coordenada"):
				await controlador_ruta.volar_a_coordenada(punto_destino.global_position)
				
			await get_tree().create_timer(0.4).timeout
			
			if "marcador_planta_asociado" in punto_destino and punto_destino.marcador_planta_asociado:
				await _ejecutar_logica_cultivo(accion, punto_destino.marcador_planta_asociado, fila, i)

func _evaluar_condicion_python(valor_actual, operador: String, valor_esperado_str: String) -> bool:
	var valor_esperado_limpio = valor_esperado_str.replace("'", "")
	match typeof(valor_actual):
		TYPE_INT:
			var v_int = valor_esperado_limpio.to_int()
			match operador:
				"==": return valor_actual == v_int
				"!=": return valor_actual != v_int
				"<": return valor_actual < v_int
				">": return valor_actual > v_int
				"<=": return valor_actual <= v_int # 🌟 Añadido soporte para menor o igual en el dron
				">=": return valor_actual >= v_int # 🌟 Añadido soporte para mayor o igual en el dron
		TYPE_BOOL:
			var v_bool = valor_esperado_limpio.to_lower() == "true"
			match operador:
				"==": return valor_actual == v_bool
				"!=": return valor_actual != v_bool
		TYPE_STRING:
			match operador:
				"==": return valor_actual == valor_esperado_limpio
				"!=": return valor_actual != valor_esperado_limpio
	return false

func _ejecutar_logica_cultivo(accion: String, marker: Marker2D, fila: int, celda: int) -> void:
	var datos_surco = MisionManager.huerto_persistente[fila]
	var planta_existente = null
	
	for hijo in marker.get_children():
		if hijo.has_method("ejecutar_accion_dron"):
			planta_existente = hijo
			break
			
	if accion == "Sembrar" or accion.begins_with("Sembrar"):
		if planta_existente == null:
			# Por defecto apuntamos a tomate
			var tipo_planta = "tomate"
			
			# 1. Si el manager tiene un vegetal bloqueado uniforme para esta misión, lo usamos directamente
			if MisionManager.vegetal_bloqueado_mision != "":
				tipo_planta = MisionManager.vegetal_bloqueado_mision
			# 2. Respaldo de seguridad en caso de que provenga de un texto explícito de la UI antigua
			elif "tomate" in accion.to_lower() or "tomate" in str(MisionManager.mision_actual_tipo).to_lower():
				tipo_planta = "tomate"
			elif "maiz" in accion.to_lower() or "maíz" in accion.to_lower() or "maiz" in str(MisionManager.mision_actual_tipo).to_lower():
				tipo_planta = "maiz"
			
			# Instanciamos la escena física correspondiente y actualizamos la memoria RAM de forma limpia
			var nueva_planta: Node2D = null
			if tipo_planta == "maiz":
				nueva_planta = CORN_SCENE.instantiate() as Node2D
				datos_surco[celda] = "maiz"
			else:
				nueva_planta = TOMATO_SCENE.instantiate() as Node2D
				datos_surco[celda] = "tomate"
				
			marker.add_child(nueva_planta)
			nueva_planta.position = Vector2.ZERO
		
		# Refresca inmediatamente los textos del surco activo tras sembrar
		actualizar_labels_flotantes_huerto(true)
		return

	match accion:
		"Regar":
			if planta_existente != null:
				await planta_existente.ejecutar_accion_dron("Regar")
				datos_surco[celda] = "fruto"
		"Fumigar":
			if planta_existente != null:
				await planta_existente.ejecutar_accion_dron("Fumigar")
		"Desplantar", "Eliminar", "Quitar":
			if planta_existente != null:
				planta_existente.queue_free()
				datos_surco[celda] = "vacio"
				
	# Refresca inmediatamente los textos del surco activo tras cualquier otra interacción
	actualizar_labels_flotantes_huerto(true)
