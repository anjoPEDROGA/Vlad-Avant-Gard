extends Control
# Vende os níveis 2 e 3 das habilidades, por herói, e os descontos das tropas.

const Compra := preload("res://scripts/telas/compra.gd")
const Textos := preload("res://scripts/telas/textos.gd")
const REGRAS := preload("res://dados/regras.tres")
const CARTAO := preload("res://cenas/interface/cartao_de_habilidade.tscn")
const ALTURA := 106
const TITULO_HEROI := "Aprimoramentos: valem para sempre e só para este herói. Cada nível aumenta o efeito em 10%, sem mudar a duração, a Mana nem a recarga."
const TITULO_TROPAS := "Descontos: valem para sempre, em todas as batalhas, e só para aquela categoria. O preço cai no ouro da batalha."

var _id := ""
var _tropas := false # verdadeiro: a seção dos descontos
var _compra := Compra.new()


func _ready() -> void:
	$Seletor.connect("escolhido", self, "_ver")
	$Tropas.connect("pressed", self, "ver_tropas", [true])


func ver_tropas(sim: bool) -> void:
	_tropas = sim
	$Mensagem.text = ""
	atualizar()


func atualizar() -> void:
	if not Campanha.perfil.herois.has(_id):
		_id = Campanha.perfil.protagonista
	$Seletor.atualizar("" if _tropas else _id)
	$Tropas.pressed = _tropas
	$Titulo.text = TITULO_TROPAS if _tropas else TITULO_HEROI
	var dados: Resource = Campanha.ficha(_id)
	var quantos: int = Campanha.DADOS.tropas.size() if _tropas else dados.habilidades.size()
	while $Itens.get_child_count() < quantos:
		var indice := $Itens.get_child_count()
		var novo: Control = CARTAO.instance()
		novo.name = "Item%d" % (indice + 1)
		novo.rect_position.y = indice * ALTURA
		novo.rect_size.x = $Itens.rect_size.x
		novo.get_node("Comprar").connect("pressed", self, "_comprar", [indice])
		$Itens.add_child(novo)
	for i in $Itens.get_child_count():
		$Itens.get_child(i).visible = i < quantos
		if i < quantos:
			if _tropas:
				_atualizar_desconto($Itens.get_child(i), Campanha.DADOS.tropas[i])
			else:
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


func _atualizar_desconto(item: Control, base: Resource) -> void:
	var atual: int = Campanha.desconto(base.categoria)
	var comprados: int = Campanha.perfil.tropas[base.categoria].descontos
	var resposta: int = Campanha.verificar_desconto(base.categoria)
	item.get_node("Nome").text = "%s: %s" % [base.nome, "sem desconto" if atual == 0 else "%d%% de desconto" % atual]
	var texto: String = "Agora: %d de ouro por unidade." % base.evoluida(0, atual).custo
	if resposta != Campanha.Compra.NO_LIMITE:
		var seguinte: int = REGRAS.descontos_de_tropa[comprados]
		texto += "\nCom %d%% de desconto: %d de ouro por unidade." % [seguinte, base.evoluida(0, seguinte).custo]
	item.get_node("Detalhes").text = texto
	var botao: Button = item.get_node("Comprar")
	botao.disabled = resposta != Campanha.Compra.OK
	botao.text = "Desconto máximo" if resposta == Campanha.Compra.NO_LIMITE else "Comprar\n%d moedas" % Campanha.preco_do_desconto(base.categoria)


func _ver(id: String) -> void:
	_id = id
	_tropas = false
	$Mensagem.text = ""
	atualizar()


func _comprar(indice: int) -> void:
	if _compra.liberada():
		$Mensagem.text = _compra.RESPOSTAS[Campanha.comprar_desconto(Campanha.DADOS.tropas[indice].categoria) if _tropas else Campanha.aprimorar(_id, indice)]
