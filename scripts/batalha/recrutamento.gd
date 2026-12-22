extends Reference
# Regras para recrutar: batalha em andamento, vaga e saldo, nessa ordem.

signal soldado_recrutado(dados)

enum Resposta { OK, ENCERRADA, LIMITE, SEM_OURO, INDISPONIVEL }

var aberto := true
var _estagio: Resource
var _economia: Reference
var _registro: Reference


func _init(estagio: Resource, economia: Reference, registro: Reference) -> void:
	_estagio = estagio
	_economia = economia
	_registro = registro


func verificar(indice: int) -> int:
	if not aberto:
		return Resposta.ENCERRADA
	if indice < 0 or indice >= _estagio.recrutaveis.size():
		return Resposta.INDISPONIVEL
	if _registro.total() >= _estagio.limite_unidades:
		return Resposta.LIMITE
	if not _economia.pode_pagar(_estagio.recrutaveis[indice].custo):
		return Resposta.SEM_OURO
	return Resposta.OK


func recrutar(indice: int) -> int:
	var resposta := verificar(indice)
	if resposta == Resposta.OK:
		_economia.gastar(_estagio.recrutaveis[indice].custo, "recrutamento")
		emit_signal("soldado_recrutado", _estagio.recrutaveis[indice])
	return resposta
