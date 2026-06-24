extends Node

# 📍 SEGURO DEL TUTORIAL
var tutorial_bloqueo_activo: bool = true

# 🌟 NUEVA VARIABLE PRO: Bloquea el tipo de cultivo de la fila para evitar mezclas desordenadas
var vegetal_bloqueado_mision: String = ""

var CONFIG_MISIONES = {
	"int": {
		"label_valor": "Número:",
		"comandos": ["Regar"],
		"indices": ["0", "1", "2", "3", "4", "5"],
		"logica": ["==", "!=", "<", ">", "<=", ">="], 
		"valores": ["0", "1", "2", "3", "4", "5", "6", "7"]
	},
	"string": {
		"label_valor": "Texto:",
		"comandos": ["Sembrar", "Desplantar"],
		"indices": ["0", "1", "2", "3", "4", "5"],
		"logica": ["==", "!="],
		"valores": ["'vacio'", "'maiz'", "'tomate'", "'fruto'"]
	},
	"bool": {
		"label_valor": "Estado:",
		"comandos": ["Fumigar", "Regar"],
		"indices": ["0", "1", "2", "3", "4", "5"],
		"logica": ["==", "!="],
		"valores": ["True", "False"]
	}
}

var huerto_persistente: Dictionary = {
	0: ["vacio", "vacio", "vacio", "vacio", "vacio", "vacio"],
	1: ["vacio", "vacio", "vacio", "vacio", "vacio", "vacio"],
	2: ["vacio", "vacio", "vacio", "vacio", "vacio", "vacio"]
}

var tipo_mision_activa: String = "string"
var mision_actual_tipo: String = ""         
var surco_mision_activo: int = 0            

func esta_huerto_completamente_vacio() -> bool:
	for f in huerto_persistente.keys():
		for c in huerto_persistente[f]:
			if typeof(c) != TYPE_STRING or c != "vacio":
				return false
	return true

func notificar_cambio_en_huerto() -> void:
	pass

func generar_actividad_aleatoria() -> Dictionary:
	var filas_completamente_vacias: Array[int] = []
	var filas_con_al_menos_una_planta: Array[int] = []
	var filas_completamente_llenas: Array[int] = []
	
	# Reseteamos el vegetal bloqueado al inicio de cada generación
	vegetal_bloqueado_mision = ""
	
	for f in huerto_persistente.keys():
		var celdas_vacias = 0
		var celdas_con_planta = 0
		
		for c in huerto_persistente[f]:
			if typeof(c) == TYPE_STRING and c == "vacio":
				celdas_vacias += 1
			else:
				celdas_con_planta += 1
				
		if celdas_vacias == 6:
			filas_completamente_vacias.append(f)
		elif celdas_con_planta == 6:
			filas_completamente_llenas.append(f)
			filas_con_al_menos_una_planta.append(f)
		else:
			filas_con_al_menos_una_planta.append(f)

	if esta_huerto_completamente_vacio():
		tipo_mision_activa = "string"
		mision_actual_tipo = ["Sembrar Tomate", "Sembrar Maíz"].pick_random() 
		surco_mision_activo = filas_completamente_vacias.pick_random()
		
		# Guardamos el vegetal explícito de la primera ronda por seguridad
		vegetal_bloqueado_mision = "tomate" if "tomate" in mision_actual_tipo.to_lower() else "maiz"
		
	elif filas_completamente_vacias.size() == 0 and filas_completamente_llenas.size() == 3:
		tipo_mision_activa = ["int", "bool", "string"].pick_random()
		surco_mision_activo = randi() % 3
		if tipo_mision_activa == "int":
			mision_actual_tipo = "Regar"
		elif tipo_mision_activa == "bool":
			mision_actual_tipo = "Fumigar"
		else:
			mision_actual_tipo = "Desplantar"
	else:
		if randf() > 0.5 and filas_completamente_vacias.size() > 0:
			tipo_mision_activa = "string"
			mision_actual_tipo = "Sembrar"
			surco_mision_activo = filas_completamente_vacias.pick_random()
			
			# 🎯 ¡SOLUCIÓN AQUÍ!: Elegimos el vegetal de ESTA fila de una vez por todas para toda la misión
			vegetal_bloqueado_mision = ["tomate", "maiz"].pick_random()
		else:
			tipo_mision_activa = ["int", "bool"].pick_random()
			surco_mision_activo = filas_con_al_menos_una_planta.pick_random()
			mision_actual_tipo = "Regar" if tipo_mision_activa == "int" else "Fumigar"

	if tipo_mision_activa == "int":
		for i in range(6):
			huerto_persistente[surco_mision_activo][i] = randi() % 8 
	elif tipo_mision_activa == "bool":
		for i in range(6):
			huerto_persistente[surco_mision_activo][i] = [true, false].pick_random() 

	tutorial_bloqueo_activo = true

	print("🎯 Misión Activada: '%s' | Fila: %d | Vegetal de la Fila: %s" % [mision_actual_tipo, surco_mision_activo, vegetal_bloqueado_mision])
	return {
		"tipo": mision_actual_tipo,
		"surco": surco_mision_activo
	}
