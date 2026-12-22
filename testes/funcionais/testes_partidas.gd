extends "res://testes/funcionais/testes_batalha.gd"
# Partidas inteiras com cada classe: jogando e parado.

const CLASSES := {
	"guerreiro": preload("res://dados/classes/guerreiro.tres"),
	"mago": preload("res://dados/classes/mago.tres"),
	"arqueiro": preload("res://dados/classes/arqueiro.tres"),
	"sacerdote": preload("res://dados/classes/sacerdote.tres"),
}


func _testes() -> Array:
	return [
		["P1", "Partida vencida com o Guerreiro", "_guerreiro"],
		["P2", "Partida vencida com o Mago", "_mago"],
		["P3", "Partida vencida com o Arqueiro", "_arqueiro"],
		["P4", "Partida vencida com o Sacerdote", "_sacerdote"],
		["P5", "Ficar parado perde com as quatro classes", "_parado"],
	]


func _guerreiro():
	return _partida_completa(CLASSES.guerreiro)


func _mago():
	return _partida_completa(CLASSES.mago)


func _arqueiro():
	return _partida_completa(CLASSES.arqueiro)


func _sacerdote():
	return _partida_completa(CLASSES.sacerdote)


func _parado() -> void:
	for nome in CLASSES:
		_anotar(nome)
		yield(_inatividade(CLASSES[nome]), "completed")
		yield(_fechar(), "completed")
