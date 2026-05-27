class_name ScriptData extends Resource

# Guarda el orden secuencial de los fragmentos de código insertados
@export var code_sequence: Array[CodeWordData] = []

func add_word(word: CodeWordData) -> void:
	code_sequence.append(word)
	emit_changed() # Alerta a la interfaz para que se redibuje

func remove_word_at(index: int) -> void:
	if index >= 0 and index < code_sequence.size():
		code_sequence.remove_at(index)
		emit_changed()
