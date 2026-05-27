class_name CodeWordData extends Resource

@export var word_text: String = ""      # Ej: "if", "while", "calcular_total", "counter"
@export var word_type: String = ""      # Ej: "keyword", "function", "variable", "operator"
@export var required_level: int = 1     # Nivel requerido para desbloquearla
@export var description: String = ""    # La definición educativa que mostrará el asistente
