extends CanvasLayer
# Escolha simples de classe antes da batalha de teste. Os cartões são criados
# a partir dos dados das classes.

signal classe_escolhida(classe)

const LARGURA := 310.0
const ESPACO := 20.0

var _classes := []


func abrir(classes: Array) -> void:
	_classes = classes
	_limpar()
	var total := classes.size() * (LARGURA + ESPACO) - ESPACO
	for i in classes.size():
		var cartao: Control = $Painel/Modelo.duplicate()
		cartao.name = "Classe%d" % (i + 1)
		cartao.rect_position = Vector2((1366.0 - total) / 2.0 + i * (LARGURA + ESPACO), 130.0)
		cartao.visible = true
		_preencher(cartao, classes[i], i)
		$Painel/Cartoes.add_child(cartao)
	self.visible = true


func fechar() -> void:
	self.visible = false
	_limpar()


func _limpar() -> void:
	for cartao in $Painel/Cartoes.get_children():
		$Painel/Cartoes.remove_child(cartao)
		cartao.queue_free()


func _preencher(cartao: Control, classe: Resource, indice: int) -> void:
	var figura: Sprite = cartao.get_node("Figura")
	figura.texture = classe.textura
	figura.hframes = 8
	figura.vframes = 18
	figura.frame = classe.linha_atlas * 8 + 12
	cartao.get_node("Nome").text = classe.nome
	cartao.get_node("Descricao").text = classe.descricao
	cartao.get_node("Atributos").text = "Vida: %d\nDano: %d a cada %.1f s\nAlcance: %s\nVelocidade: %d" % [
		classe.vida_maxima, classe.dano, classe.intervalo_ataque,
		"corpo a corpo" if classe.projetil == null else "%d" % classe.alcance, classe.velocidade]
	var linhas := PoolStringArray()
	for habilidade in classe.habilidades:
		linhas.append("%s (%d s)\n%s" % [habilidade.nome, habilidade.recarga, habilidade.descricao])
	cartao.get_node("Habilidades").text = linhas.join("\n\n")
	var botao: Button = cartao.get_node("Escolher")
	botao.text = "[%d] Jogar" % (indice + 1)
	botao.connect("pressed", self, "_escolher", [indice])


func _escolher(indice: int) -> void:
	emit_signal("classe_escolhida", _classes[indice])


func _unhandled_input(evento: InputEvent) -> void:
	if not self.visible or not evento is InputEventKey or not evento.pressed or evento.echo:
		return
	for i in _classes.size():
		if evento.scancode == KEY_1 + i or evento.scancode == KEY_KP_1 + i:
			get_tree().set_input_as_handled()
			_escolher(i)
			return
