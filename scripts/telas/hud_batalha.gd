extends CanvasLayer
# HUD provisório. Só lê a batalha por sinais e emite pedidos: não altera nada.

signal recrutamento_pedido(indice)
signal reinicio_pedido

const Resultado := preload("res://scripts/modelos/resultado_da_batalha.gd")
const Recrutamento := preload("res://scripts/batalha/recrutamento.gd")
const MOTIVOS := {
	Resultado.FORTALEZA_INIMIGA_DESTRUIDA: "A fortaleza inimiga foi destruída.",
	Resultado.FORTALEZA_JOGADOR_DESTRUIDA: "A sua fortaleza foi destruída.",
	Resultado.HEROI_MORTO: "O herói morreu.",
}
const RESPOSTAS := {
	Recrutamento.Resposta.OK: "",
	Recrutamento.Resposta.ENCERRADA: "A batalha terminou.",
	Recrutamento.Resposta.LIMITE: "Limite de unidades atingido.",
	Recrutamento.Resposta.SEM_OURO: "Ouro insuficiente.",
	Recrutamento.Resposta.INDISPONIVEL: "Unidade indisponível.",
}

var _batalha: Node2D

onready var _recrutar := $Base/Recrutar
onready var _fim := $Fim


func _ready() -> void:
	_recrutar.connect("pressed", self, "emit_signal", ["recrutamento_pedido", 0])
	$Fim/Reiniciar.connect("pressed", self, "emit_signal", ["reinicio_pedido"])


# Os sinais da batalha anterior somem junto com ela.
func acompanhar(batalha: Node2D) -> void:
	_batalha = batalha
	_fim.visible = false
	$Base/Mensagem.text = ""
	_acompanhar_vida(batalha.registro.fortalezas[0], $Topo/FortalezaJogador)
	_acompanhar_vida(batalha.registro.fortalezas[1], $Topo/FortalezaInimiga)
	_acompanhar_vida(batalha.heroi, $Topo/Heroi)
	batalha.economia.connect("ouro_alterado", self, "_ao_alterar_ouro")
	batalha.registro.connect("quantidade_alterada", self, "_ao_alterar_quantidade")
	batalha.connect("encerrada", self, "_ao_encerrar")
	$Topo/Estado.text = "Batalha em andamento"
	_atualizar_recrutamento()


func mostrar_resposta(resposta: int) -> void:
	$Base/Mensagem.text = RESPOSTAS[resposta]


func _acompanhar_vida(combatente: Node2D, barra: ProgressBar) -> void:
	combatente.connect("vida_alterada", self, "_ao_alterar_vida", [barra])
	_ao_alterar_vida(combatente.vida, combatente.vida_maxima, barra)


func _ao_alterar_vida(vida: float, vida_maxima: float, barra: ProgressBar) -> void:
	barra.max_value = vida_maxima
	barra.value = vida
	barra.get_node("Valor").text = "%d / %d" % [ceil(vida), vida_maxima]


func _ao_alterar_ouro(_ouro: int, _variacao: int, _motivo: String) -> void:
	_atualizar_recrutamento()


func _ao_alterar_quantidade(_total: int) -> void:
	_atualizar_recrutamento()


func _atualizar_recrutamento() -> void:
	$Base/Ouro.text = "Ouro: %d" % _batalha.economia.ouro
	$Topo/Unidades.text = "Unidades: %d / %d" % [_batalha.registro.total(), _batalha.estagio.limite_unidades]
	if _batalha.estagio.recrutaveis.empty():
		_recrutar.visible = false
		return
	var dados: Resource = _batalha.estagio.recrutaveis[0]
	_recrutar.text = "[1] Recrutar %s - %d de ouro" % [dados.nome, dados.custo]
	_recrutar.disabled = _batalha.recrutamento.verificar(0) != Recrutamento.Resposta.OK
	if not _recrutar.disabled:
		$Base/Mensagem.text = ""


func _ao_encerrar(resultado: Reference) -> void:
	_atualizar_recrutamento()
	var titulo := "VITÓRIA" if resultado.vitoria else "DERROTA"
	$Topo/Estado.text = "Vitória" if resultado.vitoria else "Derrota"
	$Fim/Titulo.text = titulo
	$Fim/Titulo.modulate = Color(1.0, 0.85, 0.35) if resultado.vitoria else Color(1.0, 0.45, 0.4)
	$Fim/Detalhes.text = "%s\nTempo: %d:%02d   Inimigos eliminados: %d" % [
		MOTIVOS[resultado.motivo], int(resultado.duracao) / 60, int(resultado.duracao) % 60, resultado.inimigos_eliminados]
	_fim.visible = true
