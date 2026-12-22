extends Reference
# Efeitos temporários de uma unidade. Repetir o mesmo efeito só renova a
# duração; entre efeitos do mesmo tipo vale o mais forte. Por isso nada se
# acumula.

signal alterados

const Efeito := preload("res://scripts/modelos/dados_efeito.gd")

var escudo := 0.0 # pontos
var bonus_defesa := 0.0 # fração
var bonus_ataque := 0.0 # fração
var protecao := 0.0 # fração do dano recebido que é evitada
var lentidao := 0.0 # fração
var provocador: Node2D # quem esta unidade é obrigada a atacar

var _ativos := {} # DadosEfeito: [segundos, valor]
var _tempo_escudo := 0.0
var _tempo_provocacao := 0.0


func aplicar(efeito: Resource, valor: float, duracao: float, autor: Node2D) -> void:
	match efeito.tipo:
		Efeito.Tipo.ESCUDO:
			escudo = max(escudo, valor)
			_tempo_escudo = max(_tempo_escudo, duracao)
		Efeito.Tipo.PROVOCACAO:
			provocador = autor
			_tempo_provocacao = duracao
		_:
			_ativos[efeito] = [duracao, valor]
	_recalcular()


func avancar(delta: float) -> void:
	if _ativos.empty() and escudo <= 0.0 and _tempo_provocacao <= 0.0:
		return
	var mudou := false
	for efeito in _ativos.keys():
		_ativos[efeito][0] -= delta
		if _ativos[efeito][0] <= 0.0:
			_ativos.erase(efeito)
			mudou = true
	if escudo > 0.0:
		_tempo_escudo -= delta
		if _tempo_escudo <= 0.0:
			escudo = 0.0
			mudou = true
	if _tempo_provocacao > 0.0:
		_tempo_provocacao -= delta
		if _tempo_provocacao <= 0.0 or not is_instance_valid(provocador) or not provocador.vivo:
			_tempo_provocacao = 0.0
			provocador = null
			mudou = true
	if mudou:
		_recalcular()


# Devolve o dano que sobra depois da proteção e do escudo, nessa ordem.
func absorver(quantia: float) -> float:
	quantia *= 1.0 - protecao
	if escudo <= 0.0:
		return quantia
	var sobra: float = max(0.0, quantia - escudo)
	escudo = max(0.0, escudo - quantia)
	_recalcular()
	return sobra


func limpar() -> void:
	_ativos.clear()
	escudo = 0.0
	provocador = null
	_tempo_provocacao = 0.0
	_recalcular()


func _recalcular() -> void:
	bonus_defesa = _mais_forte(Efeito.Tipo.DEFESA)
	bonus_ataque = _mais_forte(Efeito.Tipo.ATAQUE)
	protecao = _mais_forte(Efeito.Tipo.PROTECAO)
	lentidao = _mais_forte(Efeito.Tipo.LENTIDAO)
	if escudo <= 0.0:
		_tempo_escudo = 0.0
	emit_signal("alterados")


func _mais_forte(tipo: int) -> float:
	var maior := 0.0
	for efeito in _ativos:
		if efeito.tipo == tipo:
			maior = max(maior, _ativos[efeito][1])
	return maior
