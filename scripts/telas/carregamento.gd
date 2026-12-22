extends Control
# Carrega a batalha em etapas, sem travar, enquanto mostra uma mensagem.

const TEMPO_MINIMO := 2.0 # segundos
const TEMPO_MAXIMO := 7.0 # segue sozinha, se ninguém apertar nada
const CENA := "batalha"
# Carregadas antes da cena, uma por quadro. Sem isto, o script da tela traria
# a batalha inteira em um quadro só.
const PARTES := [
	"res://scripts/batalha/unidade.gd",
	"res://scripts/batalha/controle_ia.gd",
	"res://scripts/batalha/recrutamento.gd",
	"res://scripts/batalha/executor.gd",
	"res://scripts/batalha/batalha.gd",
	"res://scripts/telas/hud_batalha.gd",
	"res://imagens/cenarios/ceu_provisorio.png",
	"res://imagens/cenarios/morros_provisorio.png",
	"res://imagens/cenarios/chao_provisorio.png",
	"res://cenas/batalha/batalha.tscn",
]

var _carregador: ResourceInteractiveLoader
var _cena: PackedScene
var _partes := [] # guardadas até a troca de tela, para não saírem da memória
var _progresso := 0.0
var _tempo := 0.0
var _inicio := OS.get_ticks_msec()


func _ready() -> void:
	$Estagio.text = Campanha.estagio().nome
	$Mensagem.text = Campanha.sortear_mensagem()


func pronta() -> bool:
	return _cena != null and _tempo >= TEMPO_MINIMO


# Uma etapa por quadro.
func _process(_delta: float) -> void:
	# Relógio real: o delta do primeiro quadro inclui a troca de tela.
	_tempo = (OS.get_ticks_msec() - _inicio) / 1000.0
	if _partes.size() < PARTES.size():
		_partes.append(load(PARTES[_partes.size()]))
		_progresso = 0.5 * _partes.size() / PARTES.size()
		if _partes.size() == PARTES.size():
			_carregador = ResourceLoader.load_interactive(Navegacao.TELAS[CENA])
	elif _carregador != null:
		var estado := _carregador.poll()
		if estado == ERR_FILE_EOF:
			_cena = _carregador.get_resource()
			_carregador = null
			_progresso = 1.0
		elif estado == OK:
			_progresso = 0.5 + 0.5 * float(_carregador.get_stage()) / max(1, _carregador.get_stage_count())
		else:
			push_error("Falha ao carregar a batalha (erro %d)" % estado)
			_carregador = null
			Navegacao.ir_para("campanha")
			return
	$Barra.value = min(_progresso, _tempo / TEMPO_MINIMO)
	$Dica.text = "Espaço, Enter ou clique para começar" if pronta() else "Carregando"
	if _cena != null and _tempo >= TEMPO_MAXIMO:
		_seguir()


func _unhandled_input(evento: InputEvent) -> void:
	var clique: bool = evento is InputEventMouseButton and evento.pressed and evento.button_index == BUTTON_LEFT
	if pronta() and (clique or evento.is_action_pressed("ui_accept")) and not evento.is_echo():
		get_tree().set_input_as_handled()
		_seguir()


func _seguir() -> void:
	set_process(false)
	set_process_unhandled_input(false)
	Navegacao.mostrar(_cena)
