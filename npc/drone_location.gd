@tool
class_name DroneLocation extends Node2D

signal transform_changed

@export var wait_time : float = 0.0 :
	set( v ):
		wait_time = v
		_update_wait_time_label()

# 📍 VINCULACIONES EXCLUSIVAS DESDE EL INSPECTOR
@export var marcador_planta_asociado: Marker2D 
@export var label_valor_real: Label # 🌟 ¡NUEVA VARIABLE! Aquí arrastrarás tu Label personalizado

var target_position : Vector2 = Vector2.ZERO

func _enter_tree() -> void:
	set_notify_transform( true )

func _notification( what: int ) -> void:
	if what == NOTIFICATION_TRANSFORM_CHANGED:
		transform_changed.emit()

func _ready() -> void:
	target_position = global_position
	_update_wait_time_label()
	
	if Engine.is_editor_hint():
		return
	
	# Eliminamos el sprite de diseño de manera segura validando su existencia previa
	if has_node("Sprite2D"):
		$Sprite2D.queue_free()

# 🌟 FUNCIÓN ACTUALIZADA: Ahora controla el Label profesional que vinculaste en el Inspector
func mostrar_valor_en_pantalla(texto: String, visible_status: bool) -> void:
	if Engine.is_editor_hint(): return
	
	# Validamos que de verdad hayas arrastrado el Label en el Inspector para evitar crashes
	if label_valor_real:
		label_valor_real.text = texto
		label_valor_real.visible = visible_status

func update_label( _s : String ) -> void:
	if has_node("Sprite2D/Label"):
		$Sprite2D/Label.text = _s

func update_line( next_location : Vector2 ) -> void:
	if has_node("Sprite2D/Line2D"):
		var line : Line2D = $Sprite2D/Line2D
		line.points[ 1 ] = next_location - position

func _update_wait_time_label() -> void:
	if Engine.is_editor_hint() and has_node("Sprite2D/Label2"):
		$Sprite2D/Label2.text = "wait: " + str( snappedf( wait_time, 0.1 ) ) + "s"
