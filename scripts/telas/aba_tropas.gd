extends Control
# As quatro categorias: Tier, estrelas e atributos de hoje. Só mostra: estrelas
# vêm dos chefes, e os descontos ficam na Loja.

const Textos := preload("res://scripts/telas/textos.gd")
const REGRAS := preload("res://dados/regras.tres")


func _ready() -> void:
	$Loja.connect("pressed", self, "_ir_a_loja")


func atualizar() -> void:
	for i in Campanha.DADOS.tropas.size():
		_atualizar_cartao($Cartoes.get_child(i), Campanha.DADOS.tropas[i])
	var recebidas: int = Campanha.perfil.chefes.size()
	$Chefes.text = "Cada chefe de fim de área dá 1 estrela a todas as categorias, uma única vez. Chefes vencidos: %d." % recebidas


func focar() -> void:
	$Loja.grab_focus()


func _atualizar_cartao(cartao: Control, base: Resource) -> void:
	var total: int = Campanha.perfil.tropas[base.categoria].estrelas
	var dados: Resource = Campanha.tropa(base)
	Textos.mostrar_figura(cartao.get_node("Figura"), base)
	cartao.get_node("Nome").text = base.nome
	var no_tier: int = REGRAS.estrelas_no_tier(total)
	var cabem: int = REGRAS.estrelas_por_tier - 1
	cartao.get_node("Tier").text = "Tier %d, %d de %d estrelas" % [REGRAS.tier(total), no_tier, cabem]
	cartao.get_node("Estrelas").mostrar(no_tier, cabem)
	cartao.get_node("Atributos").text = Textos.tropa(base, dados, REGRAS.bonus_das_estrelas(total))
	cartao.get_node("Proxima").text = _proxima(total)


func _proxima(total: int) -> String:
	if total >= REGRAS.maximo_de_estrelas:
		return "Não há mais estrelas nesta região."
	var agora: Dictionary = REGRAS.bonus_das_estrelas(total)
	var depois: Dictionary = REGRAS.bonus_das_estrelas(total + 1)
	var texto := "Próxima estrela: %+d%% de vida e %+d%% de velocidade de ataque" % [
		round((depois.vida_e_ataque - agora.vida_e_ataque) * 100.0), round((depois.velocidade - agora.velocidade) * 100.0)]
	if depois.defesa > agora.defesa:
		texto = "Promoção! " + texto + ", %+d%% de DEF" % round((depois.defesa - agora.defesa) * 100.0)
	return texto + "."


func _ir_a_loja() -> void:
	owner.mostrar_loja_de_tropas()
