extends Control
# Vende os níveis 2 e 3 das habilidades, por herói.

const Compra := preload("res://scripts/telas/compra.gd")
const Textos := preload("res://scripts/telas/textos.gd")
const REGRAS := preload("res://dados/regras.tres")
const CARTAO := preload("res://cenas/interface/cartao_de_habilidade.tscn")
const ALTURA := 106

var _id := ""
var _compra := Compra.new()


func _ready() -> void:
	$Seletor.connect("escolhido", self, "_ver")


func atualizar() -> void:
	if not Campanha.perfil.herois.has(_id):
		_id = Campanha.perfil.protagonista
	$Seletor.atualizar(_id)
	var dados: Resource = Campanha.ficha(_id)
	while $Itens.get_child_count() < dados.habilidades.size():
		var indice := $Itens.get_child_count()
		var novo: Control = CARTAO.instance()
		novo.name = "Item%d" % (indice + 1)
		novo.rect_position.y = indice * ALTURA
		novo.rect_size.x = $Itens.rect_size.x
		novo.get_node("Comprar").connect("pressed", self, "_comprar", [indice])
		$Itens.add_child(novo)
	for i in $Itens.get_child_count():
		$Itens.get_child(i).visible = i < dados.habilidades.size()
		if i < dados.habilidades.size():
			_atualizar_item($Itens.get_child(i), dados, i)


func focar() -> void:
	$Mensagem.text = ""
	for item in $Itens.get_children():
		if item.visible and not item.get_node("Comprar").disabled:
			item.get_node("Comprar").grab_focus()
			return
	$Seletor.focar(_id)


func _atualizar_item(item: Control, dados: Resource, indice: int) -> void:
	var nivel: int = Campanha.perfil.herois[_id].habilidades[indice]
	var original: Resource = dados.heroi.classe.habilidades[indice]
	var resposta: int = Campanha.verificar_aprimoramento(_id, indice)
	item.get_node("Nome").text = Textos.nome_e_estado(original, dados.nivel, nivel)
	var texto: String = ("Nível 1: " if resposta == Campanha.Compra.BLOQUEADA else "Agora: ") + original.aprimorada(nivel).texto()
	if nivel < REGRAS.nivel_maximo_da_habilidade():
		texto += "\nNível %d: %s" % [nivel + 1, original.aprimorada(nivel + 1).texto()]
	item.get_node("Detalhes").text = texto
	var botao: Button = item.get_node("Comprar")
	botao.disabled = resposta != Campanha.Compra.OK
	match resposta:
		Campanha.Compra.NO_LIMITE:
			botao.text = "Nível máximo"
		Campanha.Compra.BLOQUEADA:
			botao.text = "Libera no\nnível %d" % original.nivel_desbloqueio
		_:
			botao.text = "Aprimorar\n%d moedas" % Campanha.preco_do_aprimoramento(_id, indice)


func _ver(id: String) -> void:
	_id = id
	$Mensagem.text = ""
	atualizar()


func _comprar(indice: int) -> void:
	if _compra.liberada():
		$Mensagem.text = _compra.RESPOSTAS[Campanha.aprimorar(_id, indice)]
