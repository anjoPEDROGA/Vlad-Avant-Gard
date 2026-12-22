extends Reference
# Regras para recrutar tropas e heróis aliados: batalha em andamento,
# disponibilidade, vaga e saldo, nessa ordem.

signal tropa_recrutada(dados)
signal heroi_recrutado(dados)

enum Resposta { OK, ENCERRADA, LIMITE, SEM_OURO, INDISPONIVEL, EM_CAMPO, LIMITE_HEROIS, ESPERA }

var aberto := true
var tropas := [] # DadosTropa, com estrelas e desconto
var herois := [] # DadosClasse dos aliados possíveis
var comprados := [] # DadosClasse já chamados nesta batalha, sem repetir
var _estagio: Resource
var _economia: Reference
var _registro: Reference
var _em_campo := {} # DadosClasse: verdadeiro
var _esperas := {} # DadosClasse: segundos


func _init(estagio: Resource, economia: Reference, registro: Reference, tropas_do_jogador: Array, aliados: Array) -> void:
	_estagio = estagio
	_economia = economia
	_registro = registro
	tropas = tropas_do_jogador
	herois = aliados


func avancar(delta: float) -> void:
	for classe in _esperas.keys():
		_esperas[classe] -= delta
		if _esperas[classe] <= 0.0:
			_esperas.erase(classe)


func verificar(indice: int) -> int:
	if not aberto:
		return Resposta.ENCERRADA
	if indice < 0 or indice >= tropas.size():
		return Resposta.INDISPONIVEL
	return _verificar_vaga_e_saldo(tropas[indice].custo)


func recrutar(indice: int) -> int:
	var resposta := verificar(indice)
	if resposta == Resposta.OK:
		_economia.gastar(tropas[indice].custo, "recrutamento")
		emit_signal("tropa_recrutada", tropas[indice])
	return resposta


func verificar_heroi(indice: int) -> int:
	if not aberto:
		return Resposta.ENCERRADA
	if indice < 0 or indice >= herois.size():
		return Resposta.INDISPONIVEL
	if _em_campo.has(herois[indice]):
		return Resposta.EM_CAMPO
	if _esperas.has(herois[indice]):
		return Resposta.ESPERA
	if _em_campo.size() >= _estagio.maximo_herois_aliados:
		return Resposta.LIMITE_HEROIS
	return _verificar_vaga_e_saldo(herois[indice].custo)


func recrutar_heroi(indice: int) -> int:
	var resposta := verificar_heroi(indice)
	if resposta == Resposta.OK:
		_economia.gastar(herois[indice].custo, "heroi_aliado")
		_em_campo[herois[indice]] = true
		if not herois[indice] in comprados:
			comprados.append(herois[indice])
		emit_signal("heroi_recrutado", herois[indice])
	return resposta


# Um herói aliado caiu: pode voltar após a espera, pagando outra vez.
func heroi_morreu(classe: Resource) -> void:
	if _em_campo.erase(classe) and classe.espera_recrutamento > 0.0:
		_esperas[classe] = classe.espera_recrutamento


func espera(indice: int) -> float:
	return _esperas.get(herois[indice], 0.0)


func _verificar_vaga_e_saldo(custo: int) -> int:
	if _registro.total() >= _estagio.limite_unidades:
		return Resposta.LIMITE
	if not _economia.pode_pagar(custo):
		return Resposta.SEM_OURO
	return Resposta.OK
