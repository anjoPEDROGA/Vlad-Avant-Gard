extends Control
# Preferências. Os valores pertencem ao serviço Configuracoes.

signal fechado

const PASSO := 10 # por cento


func _ready() -> void:
	$TelaCheia.connect("pressed", self, "_alternar", ["tela_cheia"])
	$Vsync.connect("pressed", self, "_alternar", ["vsync"])
	$Som.connect("pressed", self, "_alternar", ["mudo"])
	for volume in [["Geral", "volume_geral"], ["Efeitos", "volume_efeitos"]]:
		get_node(volume[0] + "/Menos").connect("pressed", self, "_mudar_volume", [volume[1], -PASSO])
		get_node(volume[0] + "/Mais").connect("pressed", self, "_mudar_volume", [volume[1], PASSO])
	$Restaurar.connect("pressed", Configuracoes, "restaurar_padrao")
	$Voltar.connect("pressed", self, "emit_signal", ["fechado"])
	Configuracoes.connect("alteradas", self, "_atualizar")
	_atualizar()


func abrir() -> void:
	visible = true
	$TelaCheia.grab_focus()


func _alternar(chave: String) -> void:
	Configuracoes.definir(chave, not Configuracoes.valores[chave])


func _mudar_volume(chave: String, passo: int) -> void:
	Configuracoes.definir(chave, Configuracoes.valores[chave] + passo)


func _atualizar() -> void:
	$TelaCheia.text = "Tela cheia: %s" % _texto(Configuracoes.valores.tela_cheia)
	$Vsync.text = "Vsync: %s" % _texto(Configuracoes.valores.vsync)
	$Som.text = "Som: %s" % ("desligado" if Configuracoes.valores.mudo else "ligado")
	$Geral/Valor.text = "Volume geral: %d%%" % Configuracoes.valores.volume_geral
	$Efeitos/Valor.text = "Efeitos: %d%%" % Configuracoes.valores.volume_efeitos


func _texto(ligado: bool) -> String:
	return "ligada" if ligado else "desligada"
