extends Control
# Atributos, habilidades e melhorias do herói.

const Compra := preload("res://scripts/telas/compra.gd")
const Melhoria := preload("res://scripts/modelos/dados_melhoria.gd")
const Textos := preload("res://scripts/telas/textos.gd")
const Habilidades := preload("res://scripts/batalha/habilidades.gd")
const ALTURA := 156

var _compra := Compra.new()


func _ready() -> void:
	for i in Campanha.DADOS.melhorias.size():
		var linha: Control = $Modelo.duplicate()
		linha.name = "Melhoria%d" % (i + 1)
		linha.rect_position = Vector2(0, i * ALTURA)
		linha.visible = true
		linha.get_node("Comprar").connect("pressed", self, "_melhorar", [i])
		$Melhorias.add_child(linha)


func atualizar() -> void:
	var classe: Resource = Campanha.classe_melhorada()
	$Ficha/Figura.texture = classe.textura
	$Ficha/Figura.hframes = 8
	$Ficha/Figura.vframes = 18
	$Ficha/Figura.frame = classe.linha_atlas * 8 + 12
	$Ficha/Nome.text = classe.nome
	$Ficha/Atributos.text = Textos.atributos(classe)
	var habilidades := Habilidades.new(classe)
	var linhas := PoolStringArray()
	for i in classe.habilidades.size():
		linhas.append("%s (%s)\n%s" % [classe.habilidades[i].nome,
			Textos.custo(classe.habilidades[i], habilidades.recarga_total(i)), classe.habilidades[i].descricao])
	$Ficha/Habilidades.text = linhas.join("\n\n")
	for i in Campanha.DADOS.melhorias.size():
		_atualizar_melhoria($Melhorias.get_child(i), Campanha.DADOS.melhorias[i], classe)


func focar() -> void:
	$Mensagem.text = ""
	$Melhorias.get_child(0).get_node("Comprar").grab_focus()


func _atualizar_melhoria(linha: Control, melhoria: Resource, classe: Resource) -> void:
	var nivel: int = Campanha.nivel(melhoria)
	var resposta: int = Campanha.verificar_melhoria(melhoria)
	var maximo: bool = nivel >= melhoria.custos.size()
	linha.get_node("Nome").text = "%s: nível %d de %d" % [melhoria.nome, nivel, melhoria.custos.size()]
	var valores := _valor(melhoria, classe)
	if not maximo:
		valores += "  >  " + _valor(melhoria, Campanha.classe_melhorada(melhoria))
	linha.get_node("Detalhes").text = melhoria.descricao + "\n" + valores
	var botao: Button = linha.get_node("Comprar")
	botao.text = "Nível máximo" if maximo else "Melhorar\n%d moedas" % melhoria.custos[nivel]
	botao.disabled = resposta != Campanha.Compra.OK


func _valor(melhoria: Resource, classe: Resource) -> String:
	match melhoria.atributo:
		Melhoria.Atributo.VIDA:
			return "%d de vida" % classe.vida_maxima
		Melhoria.Atributo.ATAQUE:
			return "%s de ATK" % Textos.numero(classe.ataque)
	return "%d%% menos recarga" % round(classe.reducao_recarga * 100.0)


func _melhorar(indice: int) -> void:
	if _compra.liberada():
		$Mensagem.text = _compra.RESPOSTAS[Campanha.melhorar(Campanha.DADOS.melhorias[indice])]
