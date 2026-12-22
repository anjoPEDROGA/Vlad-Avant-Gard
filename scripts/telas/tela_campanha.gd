extends Control
# Campanha: abas Mapa, Herói, Tropas, Loja e Pronto. Só exibe o perfil e repassa pedidos.

const ABAS := ["Mapa", "Heroi", "Tropas", "Loja", "Pronto"]

var _atual := 0


func _ready() -> void:
	for i in ABAS.size():
		get_node("Abas/" + ABAS[i]).connect("pressed", self, "mostrar", [i])
	$Abas/Menu.connect("pressed", self, "_ir_ao_menu")
	$Paginas/Mapa.connect("preparar", self, "mostrar", [ABAS.find("Pronto")])
	Campanha.connect("alterada", self, "atualizar")
	mostrar(0)


func mostrar(aba: int) -> void:
	_atual = aba
	for i in ABAS.size():
		get_node("Abas/" + ABAS[i]).pressed = i == aba
		$Paginas.get_node(ABAS[i]).visible = i == aba
	atualizar()
	$Paginas.get_node(ABAS[aba]).focar()


func mostrar_loja_de_tropas() -> void:
	$Paginas/Loja.ver_tropas(true)
	mostrar(ABAS.find("Loja"))


func atualizar() -> void:
	var perfil: Reference = Campanha.perfil
	var heroi: Resource = Campanha.protagonista()
	$Perfil.text = "%s, %s de nível %d   |   %d de %d estágios vencidos   |   Espaço %d" % [
		heroi.nome, heroi.classe.nome, perfil.nivel(heroi.id), perfil.vencidos.size(), Campanha.DADOS.estagios.size(), Campanha.espaco]
	$Moedas.text = "Moedas: %d" % perfil.moedas
	$Aviso.text = ""
	$Aviso.self_modulate = Color.white
	if Campanha.falha_ao_gravar:
		$Aviso.text = "Não foi possível gravar o progresso. Verifique o espaço em disco."
	elif not perfil.conversao.empty():
		$Aviso.self_modulate = Color(0.75, 1.6, 1.3) # informa, não é erro
		$Aviso.text = _aviso_da_conversao(perfil)
	$Paginas.get_node(ABAS[_atual]).atualizar()


# Só no dia em que um salvamento antigo é aberto.
func _aviso_da_conversao(perfil: Reference) -> String:
	var texto := ""
	if perfil.conversao.has("heroi"):
		var heroi: Resource = Campanha.DADOS.buscar(Campanha.DADOS.herois, perfil.conversao.heroi)
		texto = "Agora os heróis sobem de nível. %s, seu %s, começa no nível %d. " % [heroi.nome, heroi.classe.nome, perfil.nivel(heroi.id)]
		if perfil.conversao.moedas > 0:
			texto += "O que você tinha comprado nas versões antigas virou %d moedas. " % perfil.conversao.moedas
	if perfil.conversao.has("chefe") and perfil.chefes.empty():
		texto += "Um chefe tomou o estágio 3: vencê-lo rende 240 moedas e 1 estrela para as tropas."
	return texto


func _ir_ao_menu() -> void:
	Campanha.disconnect("alterada", self, "atualizar")
	Campanha.sair()
	Navegacao.ir_para("menu")


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("ui_cancel"):
		get_tree().set_input_as_handled()
		_ir_ao_menu()
	elif evento is InputEventKey and evento.pressed and not evento.echo:
		for i in ABAS.size():
			if evento.scancode == KEY_1 + i or evento.scancode == KEY_KP_1 + i:
				mostrar(i)
