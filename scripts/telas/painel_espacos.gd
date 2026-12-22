extends Control
# Lista dos espaços de salvamento, para começar ou para carregar.

signal escolhido(espaco)
signal exclusao_pedida(espaco)
signal fechado

const Servico := preload("res://scripts/servicos/salvamento.gd")
const AVISOS := {
	Servico.Estado.ILEGIVEL: "O arquivo está danificado e não há cópia legível.\nEle não foi apagado.",
	Servico.Estado.VERSAO_DESCONHECIDA: "O arquivo é de outra versão do jogo.\nEle não foi apagado.",
}

var _novo := false


func _ready() -> void:
	for espaco in range(1, Salvamento.ESPACOS + 1):
		_no(espaco, "Usar").connect("pressed", self, "emit_signal", ["escolhido", espaco])
		_no(espaco, "Apagar").connect("pressed", self, "emit_signal", ["exclusao_pedida", espaco])
	$Voltar.connect("pressed", self, "emit_signal", ["fechado"])


func abrir(novo: bool) -> void:
	_novo = novo
	$Titulo.text = "Novo Jogo" if novo else "Carregar Jogo"
	visible = true
	atualizar()
	focar()


func atualizar() -> void:
	for espaco in range(1, Salvamento.ESPACOS + 1):
		var leitura: Dictionary = Salvamento.ler(espaco)
		_no(espaco, "Texto").text = "Espaço %d\n%s" % [espaco, _resumo(leitura)]
		_no(espaco, "Usar").text = ("Começar aqui" if leitura.estado == Salvamento.Estado.VAZIO else "Substituir") if _novo else "Carregar"
		_no(espaco, "Usar").disabled = not _novo and leitura.perfil == null
		_no(espaco, "Apagar").disabled = leitura.estado == Salvamento.Estado.VAZIO


func focar() -> void:
	for espaco in range(1, Salvamento.ESPACOS + 1):
		if not _no(espaco, "Usar").disabled:
			_no(espaco, "Usar").grab_focus()
			return
	$Voltar.grab_focus()


func _no(espaco: int, nome: String) -> Control:
	return get_node("Espaco%d/%s" % [espaco, nome]) as Control


func _resumo(leitura: Dictionary) -> String:
	if leitura.perfil == null:
		return AVISOS.get(leitura.estado, "Vazio")
	var perfil: Reference = leitura.perfil
	var heroi: Resource = Campanha.DADOS.buscar(Campanha.DADOS.herois, perfil.protagonista)
	var texto := "%s, %s de nível %d, %d de %d estágios vencidos, %d moedas\nTempo de jogo: %d h %02d min" % [
		heroi.nome, heroi.classe.nome, perfil.nivel(heroi.id), perfil.vencidos.size(),
		Campanha.DADOS.estagios.size(), perfil.moedas, int(perfil.tempo) / 3600, int(perfil.tempo) / 60 % 60]
	if leitura.estado == Salvamento.Estado.RECUPERADO:
		texto += "\nRecuperado da cópia de segurança."
	return texto
