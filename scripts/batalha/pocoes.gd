extends Reference
# Poções da batalha: quantidade em vez de recarga. O efeito vai para o herói
# do jogador, pelo mesmo caminho das habilidades.

signal quantidade_alterada(indice, quantidade)

enum Resposta { OK, ENCERRADA, INDISPONIVEL, SEM_POCAO, HEROI_MORTO, SEM_EFEITO }

const Efeito := preload("res://scripts/modelos/dados_efeito.gd")

var aberto := true
var lista := [] # DadosItem
var quantidades := []
var usadas := {} # id do item: quantidade


func _init(itens: Array, levadas: Array) -> void:
	lista = itens
	for i in lista.size():
		quantidades.append(levadas[i] if i < levadas.size() else 0)


func verificar(indice: int, heroi: Node2D) -> int:
	if not aberto:
		return Resposta.ENCERRADA
	if indice < 0 or indice >= lista.size():
		return Resposta.INDISPONIVEL
	if quantidades[indice] <= 0:
		return Resposta.SEM_POCAO
	if not heroi.vivo:
		return Resposta.HEROI_MORTO
	# Só cura e a vida está cheia: não desperdiça.
	for efeito in lista[indice].efeitos:
		if efeito.tipo != Efeito.Tipo.CURA or heroi.vida < heroi.vida_maxima:
			return Resposta.OK
	return Resposta.SEM_EFEITO


func usar(indice: int, heroi: Node2D) -> int:
	var resposta := verificar(indice, heroi)
	if resposta == Resposta.OK:
		quantidades[indice] -= 1
		usadas[lista[indice].id] = usadas.get(lista[indice].id, 0) + 1
		for efeito in lista[indice].efeitos:
			heroi.aplicar_efeito(efeito, heroi.lado)
		emit_signal("quantidade_alterada", indice, quantidades[indice])
	return resposta
