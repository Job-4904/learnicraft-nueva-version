extends Control

signal tecla_pulsada(caracter: String)

@onready var vbox_container: VBoxContainer = $PanelContainer/MarginContainer/VBoxContainer

func _ready() -> void:
	# Conexión dinámica automática de todos los botones del teclado
	for fila in vbox_container.get_children():
		if fila is HBoxContainer:
			for boton in fila.get_children():
				if boton is Button:
					boton.pressed.connect(func(): tecla_pulsada.emit(boton.text))

# Función llamada por el panel de control superior para actualizar la visualización
func actualizar_mayusculas_teclado(activado: bool) -> void:
	for fila in vbox_container.get_children():
		if fila is HBoxContainer:
			for boton in fila.get_children():
				if boton is Button:
					# Limpiamos espacios para verificar la longitud real del texto
					var texto_limpio = boton.text.strip_edges()
					if texto_limpio.length() == 1:
						if activado:
							boton.text = boton.text.to_upper()
						else:
							boton.text = boton.text.to_lower()
