class_name DeviceData extends Resource

@export var device_name: String = ""
@export_multiline var description: String = ""
@export var texture: Texture2D

# Configuración del Asistente/Diálogo para este dispositivo específico
@export var dialogue_resource: Resource # Aquí arrastras el archivo .dialogue
@export var dialogue_start_command: String = "start"

# Configuración del reto
@export var target_exercise_id: String = ""

@export_multiline var expected_code_solution: String = ""
