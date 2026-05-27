extends Label

var word_data: CodeWordData:
	set(valor):
		word_data = valor
		text = valor.word_text
