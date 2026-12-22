extends Control
# Atributos, habilidades e melhorias do herói.

const Compra := preload("res://scripts/telas/compra.gd")
const Melhoria := preload("res://scripts/modelos/dados_melhoria.gd")
const Efeito := preload("res://scripts/modelos/dados_efeito.gd")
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
	$Ficha/Atributos.text = "Vida: %d\nDano: %s a cada %s s\nAlcance: %s\nVelocidade: %d" % [
		classe.vida_maxima, _numero(classe.dano), _numero(classe.intervalo_ataque),
		"corpo a corpo" if classe.projetil == null else "%d" % classe.alcance, classe.velocidade]
	var linhas := PoolStringArray()
	for i in classe.habilidades.size():
		linhas.append(_descrever(classe.habilidades[i], Campanha.classe_original().habilidades[i]))
	$Ficha/Habilidades.text = linhas.join("\n\n")
	for i in Campanha.DADOS.melhorias.size():
		_atualizar_melhoria($Melhorias.get_child(i), Campanha.DADOS.melhorias[i], classe)


func focar() -> void:
	$Mensagem.text = ""
	$Melhorias.get_child(0).get_node("Comprar").grab_focus()


# A descrição traz o valor original; a linha de baixo, o valor com melhorias.
func _descrever(atual: Resource, original: Resource) -> String:
	var texto := "%s\n%s\nRecarga: %s s" % [atual.nome, atual.descricao, _numero(atual.recarga)]
	for i in atual.efeitos.size():
		if atual.efeitos[i].tipo == Efeito.Tipo.DANO and atual.efeitos[i].valor != original.efeitos[i].valor:
			texto += "   Dano com melhorias: %s" % _numero(atual.efeitos[i].valor)
	return texto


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
		Melhoria.Atributo.DANO:
			return "%s de dano" % _numero(classe.dano)
	var recargas := PoolStringArray()
	for habilidade in classe.habilidades:
		recargas.append(_numero(habilidade.recarga) + " s")
	return recargas.join(" e ")


func _numero(valor: float) -> String:
	return ("%.1f" % valor).trim_suffix(".0").replace(".", ",")


func _melhorar(indice: int) -> void:
	if _compra.liberada():
		$Mensagem.text = _compra.RESPOSTAS[Campanha.melhorar(Campanha.DADOS.melhorias[indice])]
