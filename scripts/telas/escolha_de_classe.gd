extends CanvasLayer
# Escolha do primeiro herói, no novo jogo, ou da classe, na batalha de teste.
# Os cartões são criados a partir dos dados.

signal classe_escolhida(classe)
signal cancelada

const Textos := preload("res://scripts/telas/textos.gd")
const LARGURA := 310.0
const ESPACO := 20.0

var _classes := []


func _ready() -> void:
	$Painel/Voltar.connect("pressed", self, "emit_signal", ["cancelada"])


# Sem texto de voltar, a escolha é obrigatória.
func abrir(classes: Array, voltar := "") -> void:
	$Painel/Voltar.visible = voltar != ""
	$Painel/Voltar.text = "[Esc] " + voltar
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
	Textos.mostrar_figura(figura, classe)
	cartao.get_node("Nome").text = classe.nome if classe.heroi == null else classe.heroi.titulo()
	cartao.get_node("Descricao").text = classe.descricao
	cartao.get_node("Atributos").text = Textos.atributos(classe)
	var linhas := PoolStringArray()
	for i in classe.habilidades.size():
		var habilidade: Resource = classe.habilidades[i]
		linhas.append("Nível %d: %s (%s)\n%s" % [habilidade.nivel_desbloqueio, habilidade.nome, Textos.custo(classe, i), habilidade.texto()])
	cartao.get_node("Habilidades").text = linhas.join("\n")
	var botao: Button = cartao.get_node("Escolher")
	botao.text = "[%d] Jogar" % (indice + 1)
	botao.connect("pressed", self, "_escolher", [indice])


func _escolher(indice: int) -> void:
	emit_signal("classe_escolhida", _classes[indice])


func _unhandled_input(evento: InputEvent) -> void:
	if self.visible and $Painel/Voltar.visible and evento.is_action_pressed("ui_cancel"):
		get_tree().set_input_as_handled()
		emit_signal("cancelada")
		return
	if not self.visible or not evento is InputEventKey or not evento.pressed or evento.echo:
		return
	for i in _classes.size():
		if evento.scancode == KEY_1 + i or evento.scancode == KEY_KP_1 + i:
			get_tree().set_input_as_handled()
			_escolher(i)
			return
