extends Reference
# Efeitos temporários de uma unidade. Repetir o mesmo efeito só renova a
# duração; entre efeitos diferentes do mesmo tipo vale o mais forte. Por isso
# nada se acumula sem limite.

signal alterados

const Efeito := preload("res://scripts/modelos/dados_efeito.gd")

var escudo := 0.0
var multiplicador_dano := 1.0
var multiplicador_velocidade := 1.0

var _restante := {} # DadosEfeito: segundos
var _tempo_escudo := 0.0


func aplicar(efeito: Resource) -> void:
	if efeito.tipo == Efeito.Tipo.ESCUDO:
		escudo = max(escudo, efeito.valor)
		_tempo_escudo = max(_tempo_escudo, efeito.duracao)
	else:
		_restante[efeito] = efeito.duracao
	_recalcular()


func avancar(delta: float) -> void:
	if _restante.empty() and escudo <= 0.0:
		return
	var mudou := false
	for efeito in _restante.keys():
		_restante[efeito] -= delta
		if _restante[efeito] <= 0.0:
			_restante.erase(efeito)
			mudou = true
	if escudo > 0.0:
		_tempo_escudo -= delta
		if _tempo_escudo <= 0.0:
			escudo = 0.0
			mudou = true
	if mudou:
		_recalcular()


# Devolve o dano que sobra depois do escudo.
func absorver(quantia: float) -> float:
	if escudo <= 0.0:
		return quantia
	var sobra: float = max(0.0, quantia - escudo)
	escudo = max(0.0, escudo - quantia)
	_recalcular()
	return sobra


func limpar() -> void:
	_restante.clear()
	escudo = 0.0
	_recalcular()


func _recalcular() -> void:
	multiplicador_dano = 1.0
	multiplicador_velocidade = 1.0
	for efeito in _restante:
		if efeito.tipo == Efeito.Tipo.REFORCO:
			multiplicador_dano = max(multiplicador_dano, efeito.valor)
		elif efeito.tipo == Efeito.Tipo.LENTIDAO:
			multiplicador_velocidade = min(multiplicador_velocidade, efeito.valor)
	if escudo <= 0.0:
		_tempo_escudo = 0.0
	emit_signal("alterados")
