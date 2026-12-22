extends Reference
# O lado inimigo: junta ouro e compra a próxima tropa da composição do estágio.
# De tantas em tantas compras, a vez é de um elite, que custa mais. Só pede
# unidades; quem as cria é a batalha. Sem vaga, guarda o ouro.

signal inimigo_pedido(dados)

const Economia := preload("res://scripts/batalha/economia.gd")

var economia := Economia.new()
var compradas := 0
var _composicao := []
var _elites := []
var _elite_a_cada := 0


func _init(composicao: Array, renda: float, elites := [], elite_a_cada := 0) -> void:
	_composicao = composicao
	economia.renda = renda
	_elites = elites
	_elite_a_cada = elite_a_cada if not elites.empty() else 0


# `vagas`: quantas unidades ainda cabem em campo. `ritmo`: parte da renda que recebe.
func avancar(delta: float, vagas: int, ritmo := 1.0) -> void:
	if _composicao.empty():
		return
	economia.avancar(delta * ritmo)
	while vagas > 0 and economia.gastar(proxima().custo, "recrutamento"):
		var dados := proxima()
		compradas += 1
		vagas -= 1
		emit_signal("inimigo_pedido", dados)


func proxima() -> Resource:
	if _elite_a_cada <= 0:
		return _composicao[compradas % _composicao.size()]
	var de_elite := compradas / _elite_a_cada # quantos já vieram
	if compradas % _elite_a_cada == _elite_a_cada - 1:
		return _elites[de_elite % _elites.size()]
	return _composicao[(compradas - de_elite) % _composicao.size()]
