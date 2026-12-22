extends Reference
# O lado inimigo: junta ouro e compra a próxima tropa da composição do estágio.
# Só pede unidades; quem as cria é a batalha. Sem vaga, guarda o ouro.

signal inimigo_pedido(dados)

const Economia := preload("res://scripts/batalha/economia.gd")

var economia := Economia.new()
var compradas := 0
var _composicao := []


func _init(composicao: Array, renda: float) -> void:
	_composicao = composicao
	economia.renda = renda


# `vagas`: quantas unidades ainda cabem em campo.
func avancar(delta: float, vagas: int) -> void:
	if _composicao.empty():
		return
	economia.avancar(delta)
	while vagas > 0 and economia.gastar(proxima().custo, "recrutamento"):
		var dados := proxima()
		compradas += 1
		vagas -= 1
		emit_signal("inimigo_pedido", dados)


func proxima() -> Resource:
	return _composicao[compradas % _composicao.size()]
