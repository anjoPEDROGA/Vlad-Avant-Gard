extends Reference
# Poções do protagonista: pagas com o ouro da batalha, com recarga e limite de
# usos por estágio. O efeito segue o mesmo caminho das habilidades.

signal quantidade_alterada(indice, restantes)

enum Resposta { OK, ENCERRADA, INDISPONIVEL, HEROI_MORTO, ESGOTADA, RECARGA, SEM_EFEITO, SEM_OURO }

const Efeito := preload("res://scripts/modelos/dados_efeito.gd")

var aberto := true
var lista := [] # DadosItem
var quantidades := [] # usos restantes
var usadas := {} # id do item: quantidade

var _economia: Reference
var _recargas := []


func _init(itens: Array, economia: Reference) -> void:
	lista = itens
	_economia = economia
	for item in lista:
		quantidades.append(item.maximo_por_batalha)
		_recargas.append(0.0)


func avancar(delta: float) -> void:
	for i in _recargas.size():
		_recargas[i] = max(0.0, _recargas[i] - delta)


func recarga(indice: int) -> float:
	return _recargas[indice]


func verificar(indice: int, heroi: Node2D) -> int:
	if not aberto:
		return Resposta.ENCERRADA
	if indice < 0 or indice >= lista.size():
		return Resposta.INDISPONIVEL
	if not heroi.vivo:
		return Resposta.HEROI_MORTO
	if quantidades[indice] <= 0:
		return Resposta.ESGOTADA
	if _recargas[indice] > 0.0:
		return Resposta.RECARGA
	if not _tem_efeito(lista[indice], heroi):
		return Resposta.SEM_EFEITO
	return Resposta.OK if _economia.pode_pagar(lista[indice].ouro) else Resposta.SEM_OURO


# Com a vida ou a Mana cheia, a poção não é desperdiçada.
func _tem_efeito(item: Resource, heroi: Node2D) -> bool:
	for efeito in item.efeitos:
		match efeito.tipo:
			Efeito.Tipo.CURA, Efeito.Tipo.CURA_DO_MAXIMO:
				if heroi.vida < heroi.vida_maxima:
					return true
			Efeito.Tipo.MANA:
				if heroi.habilidades.mana < heroi.habilidades.mana_maxima:
					return true
			_:
				return true
	return false


func usar(indice: int, heroi: Node2D) -> int:
	var resposta := verificar(indice, heroi)
	if resposta == Resposta.OK:
		var item: Resource = lista[indice]
		_economia.gastar(item.ouro, "pocao")
		quantidades[indice] -= 1
		_recargas[indice] = item.recarga
		usadas[item.id] = usadas.get(item.id, 0) + 1
		for efeito in item.efeitos:
			heroi.aplicar_efeito(efeito, heroi.origem())
		emit_signal("quantidade_alterada", indice, quantidades[indice])
	return resposta
