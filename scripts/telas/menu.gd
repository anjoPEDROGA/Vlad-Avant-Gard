extends Control
# Menu principal: novo jogo, carregar, configurações e sair.

const QUADRO_PARADO := 12
const Textos := preload("res://scripts/telas/textos.gd")

var _espaco := 0

onready var _espacos := $Espacos
onready var _confirmacao := $Confirmacao


func _ready() -> void:
	$Opcoes/NovoJogo.connect("pressed", self, "_abrir_espacos", [true])
	$Opcoes/Carregar.connect("pressed", self, "_abrir_espacos", [false])
	$Opcoes/Configuracoes.connect("pressed", self, "_abrir_configuracoes")
	$Opcoes/Sair.connect("pressed", get_tree(), "quit")
	_espacos.connect("escolhido", self, "_ao_escolher_espaco")
	_espacos.connect("exclusao_pedida", self, "_ao_pedir_exclusao")
	_espacos.connect("fechado", self, "voltar")
	$Configuracoes.connect("fechado", self, "voltar")
	$EscolhaDeClasse.connect("classe_escolhida", self, "_ao_escolher_classe")
	$EscolhaDeClasse.connect("cancelada", self, "_abrir_espacos", [true])
	for i in Campanha.DADOS.classes.size():
		var classe: Resource = Campanha.DADOS.classes[i]
		var figura := Sprite.new()
		figura.texture = classe.textura
		figura.hframes = 8
		figura.vframes = Textos.LINHAS_DO_ATLAS
		figura.frame = classe.linha_atlas * 8 + QUADRO_PARADO
		figura.flip_h = i >= 2
		figura.position = Vector2([190, 350, 1016, 1176][i], 640)
		figura.scale = Vector2(1.4, 1.4)
		$Figuras.add_child(figura)
	voltar()


func voltar() -> void:
	_mostrar($Opcoes)
	$Opcoes/Carregar.disabled = not Salvamento.existe_algum()
	focar()


func focar() -> void:
	if _espacos.visible:
		_espacos.focar()
	elif $Opcoes.visible:
		$Opcoes/NovoJogo.grab_focus()


func _mostrar(painel: Control) -> void:
	for outro in [$Opcoes, _espacos, $Configuracoes]:
		outro.visible = outro == painel
	$Figuras.visible = painel != _espacos
	$EscolhaDeClasse.fechar()


func _abrir_espacos(novo: bool) -> void:
	_mostrar(_espacos)
	_espacos.abrir(novo)
	_espacos.set_meta("novo", novo)


func _abrir_configuracoes() -> void:
	_mostrar($Configuracoes)
	$Configuracoes.abrir()


func _ao_escolher_espaco(espaco: int) -> void:
	_espaco = espaco
	if not _espacos.get_meta("novo"):
		if Campanha.continuar(espaco) in [Salvamento.Estado.OK, Salvamento.Estado.RECUPERADO]:
			Navegacao.ir_para("campanha")
	elif Salvamento.ler(espaco).estado == Salvamento.Estado.VAZIO:
		_escolher_classe()
	else:
		_confirmacao.perguntar("O espaço %d já tem um jogo salvo.\nComeçar outro substitui o progresso dele." % espaco,
			"Substituir", self, "_escolher_classe")


func _escolher_classe() -> void:
	_espacos.visible = false
	var iniciais := []
	for heroi in Campanha.DADOS.herois:
		if heroi.inicial:
			iniciais.append(heroi.em_batalha(1))
	$EscolhaDeClasse.abrir(iniciais, "Voltar")


# Só aqui o espaço é gravado: desistir na escolha de classe não perde nada.
func _ao_escolher_classe(classe: Resource) -> void:
	Campanha.novo_jogo(_espaco, classe.heroi)
	Navegacao.ir_para("campanha")


func _ao_pedir_exclusao(espaco: int) -> void:
	_confirmacao.perguntar("Apagar o jogo salvo no espaço %d?\nNão dá para desfazer." % espaco, "Apagar", self, "_apagar", [espaco])


func _apagar(espaco: int) -> void:
	Salvamento.apagar(espaco)
	_espacos.atualizar()
	_espacos.focar()


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("ui_cancel") and not $Opcoes.visible:
		get_tree().set_input_as_handled()
		voltar()
