extends Control
# Itens à venda. A lista vem de dados/campanha.tres.

const Compra := preload("res://scripts/telas/compra.gd")
const ALTURA := 126

var _compra := Compra.new()


func _ready() -> void:
	for i in Campanha.DADOS.itens.size():
		var linha: Control = $Modelo.duplicate()
		linha.name = "Item%d" % (i + 1)
		linha.rect_position = Vector2(0, i * ALTURA)
		linha.visible = true
		linha.get_node("Comprar").connect("pressed", self, "_comprar", [i])
		$Itens.add_child(linha)


func atualizar() -> void:
	for i in Campanha.DADOS.itens.size():
		var item: Resource = Campanha.DADOS.itens[i]
		var linha: Control = $Itens.get_child(i)
		var resposta: int = Campanha.verificar_compra(item)
		linha.get_node("Cor").color = item.cor
		linha.get_node("Nome").text = item.nome
		linha.get_node("Detalhes").text = "%s\nVocê tem %d de %d. Leva até %d por batalha." % [
			item.descricao, Campanha.estoque(item), item.maximo_no_estoque, item.maximo_por_batalha]
		linha.get_node("Comprar").text = "Estoque cheio" if resposta == Campanha.Compra.NO_LIMITE else "Comprar\n%d moedas" % item.preco
		linha.get_node("Comprar").disabled = resposta != Campanha.Compra.OK


func focar() -> void:
	$Mensagem.text = ""
	$Itens.get_child(0).get_node("Comprar").grab_focus()


func _comprar(indice: int) -> void:
	if _compra.liberada():
		$Mensagem.text = _compra.RESPOSTAS[Campanha.comprar(Campanha.DADOS.itens[indice])]
