extends PointLight2D

@export var hora_anochecer: int = 18       
@export var hora_amanecer: int = 6         
@export var energia_maxima: float = 1.0    
@export var tiempo_transicion: float = 2.0  

var es_noche_actualmente: bool = false
var primera_vez: bool = true

func _ready() -> void:
	# Se conecta a tu Autoload DayAndNight
	DayAndNight.time_tick.connect(on_time_tick)

func on_time_tick(day: int, hour: int, minute: int) -> void:
	var deberia_ser_noche = (hour >= hora_anochecer or hour < hora_amanecer)
	
	if primera_vez:
		primera_vez = false
		es_noche_actualmente = deberia_ser_noche
		energy = energia_maxima if deberia_ser_noche else 0.0
		return
		
	if deberia_ser_noche and not es_noche_actualmente:
		es_noche_actualmente = true
		_encender_suave()
		
	elif not deberia_ser_noche and es_noche_actualmente:
		es_noche_actualmente = false
		_apagar_suave()

func _encender_suave() -> void:
	var tween = create_tween()
	tween.tween_property(self, "energy", energia_maxima, tiempo_transicion)

func _apagar_suave() -> void:
	var tween = create_tween()
	tween.tween_property(self, "energy", 0.0, tiempo_transicion)
