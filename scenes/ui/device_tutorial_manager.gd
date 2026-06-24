extends Node

### GESTOR DE TUTORIAL INTERACTIVO (CONFIGURADO COMO AUTOLOAD) ###

var lineas: Array[String] = []
var indice_actual: int = 0
var system_nodo: Node = null
var margin_container_ref: MarginContainer = null
var dispositivo_ref: Node2D = null
var activo: bool = false

func iniciar_tutorial_dispositivo(tree: SceneTree, nombre_dispositivo: String, dispositivo_contexto: Node2D) -> void:
	MisionManager.tutorial_bloqueo_activo = true
	activo = true
	dispositivo_ref = dispositivo_contexto
	indice_actual = 0
	
	var lineas_crudas: Array[String] = [
		"Frente a ti tienes el panel de programación principal. Desde aquí escribirás código estructurado en el lenguaje de esta área para configurar y dar instrucciones de funcionamiento directas al dispositivo lógico actual.",
		"Puedes usar el mouse de tu computadora para hacer clic en el teclado virtual o escribir con tu teclado físico. Al presionar letras, el buscador filtrará las palabras clave de este ejercicio.",
		"Al seleccionar los comandos válidos, verás cómo tu código estructurado se organiza automáticamente en los paneles inferior y central de color amarillo y azul, aplicando la sangría e indentación profesional correspondiente.",
		"Cuando tu secuencia esté completamente libre de errores, presiona el botón de ejecución para abrir el panel de simulación en tiempo real y observar cómo este %s activa sus funciones lógicas." % nombre_dispositivo
	]
	
	lineas = []
	for i in range(lineas_crudas.size()):
		var texto = lineas_crudas[i]
		if i == lineas_crudas.size() - 1:
			texto += "\n\n[color=#50fa7b]➡ Presiona ESPACIO para comenzar a programar...[/color]"
		else:
			texto += "\n\n[color=#aaaaaa]➡ Presiona ESPACIO para continuar...[/color]"
		lineas.append(texto)
		
	if tree and tree.root.has_node("DialogGuideSystem"):
		system_nodo = tree.root.get_node("DialogGuideSystem")
		margin_container_ref = system_nodo.get_node_or_null("DialogUI/MarginContainer")
		
		if margin_container_ref and margin_container_ref.has_method("add_theme_constant_override"):
			margin_container_ref.add_theme_constant_override("margin_right", 0)
		
		_desplegar_texto_en_pantalla()

func _unhandled_input(event: InputEvent) -> void:
	if activo and MisionManager.tutorial_bloqueo_activo and event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_avanzar_secuencia()

func _desplegar_texto_en_pantalla() -> void:
	if indice_actual < lineas.size():
		var item = DialogGuideText.new()
		item.text = lineas[indice_actual]
		
		if indice_actual == 0:
			system_nodo.show_dialog([item])
		else:
			system_nodo.set_dialog_text(item)

func _avanzar_secuencia() -> void:
	indice_actual += 1
	if indice_actual < lineas.size():
		_desplegar_texto_en_pantalla()
	else:
		_finalizar_tutorial()

func _finalizar_tutorial() -> void:
	activo = false
	MisionManager.tutorial_bloqueo_activo = false
	
	# 🛠️ SE ELIMINÓ: El ajuste forzado de margin_right a 20. 
	# El panel de código necesita que se mantenga en 0. ProgrammableDevice se encargará de restaurarlo a 20 al salir.
	
	if is_instance_valid(dispositivo_ref) and dispositivo_ref.active_panel:
		var editor_ui = dispositivo_ref.active_panel.get_node_or_null("CodeEditorUI")
		if editor_ui and editor_ui.has_method("_ejecutar_analisis_tiempo_real"):
			# 🌟 SOLUCIÓN: Llamada diferida para que el sistema de diálogos complete sus transiciones internas primero
			editor_ui.call_deferred("_ejecutar_analisis_tiempo_real")
