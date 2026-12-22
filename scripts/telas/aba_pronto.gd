extends Control
# Conferência antes da batalha: estágio, herói, aliados e poções a levar.

const ALTURA := 80


func _ready() -> void:
	for i in Campanha.DADOS.itens.size():
		var linha: Control = $Modelo.duplicate()
		linha.name = "Pocao%d" % (i + 1)
		linha.rect_position = Vector2(0, i * ALTURA)
		linha.visible = true
		linha.get_node("Menos").connect("pressed", self, "_mudar", [i, -1])
		linha.get_node("Mais").connect("pressed", self, "_mudar", [i, 1])
		$Pocoes/Lista.add_child(linha)
	$Iniciar.connect("pressed", Navegacao, "ir_para", ["carregamento"])


func atualizar() -> void:
	var estagio: Resource = Campanha.estagio()
	var classe: Resource = Campanha.classe_melhorada()
	$Resumo/Estagio.text = "Estágio %d: %s" % [Campanha.estagio_escolhido + 1, estagio.nome]
	var aliados := PoolStringArray()
	for outra in estagio.herois:
		if outra.id != classe.id:
			aliados.append("%s (%d de ouro)" % [outra.nome, outra.custo])
	var tropas := PoolStringArray()
	for tropa in estagio.recrutaveis:
		tropas.append("%s (%d de ouro)" % [tropa.nome, tropa.custo])
	$Resumo/Dados.text = "%s\n\nSeu herói: %s, %d de vida\n\nHeróis aliados que você pode recrutar:\n%s\n\nTropas:\n%s\n\nOuro no início: %d\n\nSe o seu herói morrer, a batalha termina." % [
		estagio.descricao, classe.nome, classe.vida_maxima, aliados.join("\n"), tropas.join("\n"), estagio.ouro_inicial]
	for i in Campanha.DADOS.itens.size():
		var item: Resource = Campanha.DADOS.itens[i]
		var linha: Control = $Pocoes/Lista.get_child(i)
		var quantidade: int = Campanha.quantidade_a_levar(item)
		linha.get_node("Nome").text = "%s\nVocê tem %d, leva até %d" % [item.nome, Campanha.estoque(item), item.maximo_por_batalha]
		linha.get_node("Quantidade").text = str(quantidade)
		linha.get_node("Menos").disabled = quantidade <= 0
		linha.get_node("Mais").disabled = quantidade >= Campanha.maximo_a_levar(item)


func focar() -> void:
	$Iniciar.grab_focus()


func _mudar(indice: int, variacao: int) -> void:
	var item: Resource = Campanha.DADOS.itens[indice]
	Campanha.levar(item, Campanha.quantidade_a_levar(item) + variacao)
