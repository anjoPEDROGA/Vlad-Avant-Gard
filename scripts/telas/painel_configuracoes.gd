extends Control
# Preferências. Os valores pertencem ao serviço Configuracoes.

signal fechado


func _ready() -> void:
	$TelaCheia.connect("pressed", self, "_alternar", ["tela_cheia"])
	$Vsync.connect("pressed", self, "_alternar", ["vsync"])
	$Restaurar.connect("pressed", Configuracoes, "restaurar_padrao")
	$Voltar.connect("pressed", self, "emit_signal", ["fechado"])
	Configuracoes.connect("alteradas", self, "_atualizar")
	_atualizar()


func abrir() -> void:
	visible = true
	$TelaCheia.grab_focus()


func _alternar(chave: String) -> void:
	Configuracoes.definir(chave, not Configuracoes.valores[chave])


func _atualizar() -> void:
	$TelaCheia.text = "Tela cheia: %s" % _texto(Configuracoes.valores.tela_cheia)
	$Vsync.text = "Vsync: %s" % _texto(Configuracoes.valores.vsync)


func _texto(ligado: bool) -> String:
	return "ligada" if ligado else "desligada"
