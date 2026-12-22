extends Reference
# Habilidades de uma unidade, a recarga de cada uma, a Mana e a barra da
# Ultimate. Aceita qualquer quantidade de habilidades.

enum Situacao { PRONTA, INEXISTENTE, BLOQUEADA, RECARGA, SEM_MANA, SEM_CARGA }

const REGRAS := preload("res://dados/regras.tres")
const CARGA_CHEIA := 100.0

var lista := [] # DadosHabilidade
var mana := 0.0
var mana_maxima := 0.0
var carga := 0.0 # da Ultimate, de 0 a 100
var usos := [] # quantas vezes cada uma foi usada
var tudo_liberado := false # ignora o nível exigido; só na batalha de teste

var _dados: Resource
var _nivel := 1
var _recargas := []
var _reducao := 0.0
var _tempo_em_combate := 0.0


func _init(dados: Resource, nivel: int) -> void:
	_dados = dados
	_nivel = nivel
	lista = dados.habilidades
	_reducao = clamp(dados.reducao_recarga, 0.0, dados.teto_reducao_recarga)
	if not lista.empty():
		mana_maxima = REGRAS.mana_maxima
		mana = mana_maxima
	for _h in lista:
		_recargas.append(0.0)
		usos.append(0)


func avancar(delta: float) -> void:
	if lista.empty():
		return
	mana = min(mana_maxima, mana + _dados.regeneracao_no_nivel(_nivel) * delta)
	if _tempo_em_combate > 0.0:
		_carregar(REGRAS.carga_em_combate * min(delta, _tempo_em_combate))
		_tempo_em_combate = max(0.0, _tempo_em_combate - delta)
	for i in _recargas.size():
		if _recargas[i] > 0.0:
			_recargas[i] = max(0.0, _recargas[i] - delta)


func existe(indice: int) -> bool:
	return indice >= 0 and indice < lista.size()


func liberada(indice: int) -> bool:
	return tudo_liberado or _nivel >= lista[indice].nivel_desbloqueio


# `reservada`: Mana de outros pedidos que ainda vão sair.
func situacao(indice: int, reservada := 0.0) -> int:
	if not existe(indice):
		return Situacao.INEXISTENTE
	if not liberada(indice):
		return Situacao.BLOQUEADA
	if lista[indice].ultimate:
		return Situacao.PRONTA if carga >= CARGA_CHEIA else Situacao.SEM_CARGA
	if _recargas[indice] > 0.0:
		return Situacao.RECARGA
	return Situacao.PRONTA if mana - reservada >= lista[indice].mana else Situacao.SEM_MANA


func pronta(indice: int) -> bool:
	return situacao(indice) == Situacao.PRONTA


func recarga(indice: int) -> float:
	return _recargas[indice] if existe(indice) else 0.0


func recarga_total(indice: int) -> float:
	return lista[indice].recarga * (1.0 - _reducao) * (1.0 - _dados.reducao_da_campanha)


func gastar(indice: int) -> void:
	usos[indice] += 1
	if lista[indice].ultimate:
		carga = 0.0
	else:
		mana -= lista[indice].mana
		_recargas[indice] = recarga_total(indice)


# Falso se a barra já estava cheia.
func recuperar_mana(quantia: float) -> bool:
	if mana >= mana_maxima:
		return false
	mana = min(mana_maxima, mana + quantia)
	return true


# Causou ou sofreu dano: a Ultimate carrega por alguns segundos.
func marcar_combate() -> void:
	_tempo_em_combate = REGRAS.duracao_do_combate


func em_combate() -> bool:
	return _tempo_em_combate > 0.0


func carregar_por(motivo: int, vezes := 1) -> void:
	if motivo == _dados.carga_por:
		_carregar(_dados.carga_extra * vezes)


# Sem a Ultimate liberada, a barra fica vazia.
func _carregar(quantia: float) -> void:
	for i in lista.size():
		if lista[i].ultimate and liberada(i):
			carga = min(CARGA_CHEIA, carga + quantia)
			return
