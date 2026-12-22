extends Node
# Serviço global de áudio. Ouve sinais das telas, da campanha e da batalha;
# ninguém precisa chamá-lo. Sem dispositivo de áudio, o Godot usa um driver
# mudo e tudo aqui continua igual.
#
# Três limites impedem que uma batalha cheia vire barulho: vozes no total,
# vozes por som e intervalo entre repetições. Um limitador segura o pico.

const SONS := preload("res://dados/sons/sons.tres")
const BARRAMENTO := "Efeitos"
const VOZES := 16
const FORA_DA_TELA_DB := -10.0
const MARGEM_DA_TELA := 100.0

var tocados := {} # id: vezes; para testes e diagnóstico
var recusados := 0

var _sons := {} # id: DadosSom
var _vozes := []
var _som_da_voz := [] # DadosSom de cada voz
var _inicio_da_voz := []
var _ultimo := {} # id: milissegundos
var _batalha: Node2D


func _init() -> void:
	pause_mode = PAUSE_MODE_PROCESS # os menus da pausa também têm som


func _ready() -> void:
	for som in SONS.lista:
		_sons[som.id] = som
	_montar_barramentos()
	for _i in VOZES:
		var voz := AudioStreamPlayer.new()
		voz.bus = BARRAMENTO
		add_child(voz)
		_vozes.append(voz)
		_som_da_voz.append(null)
		_inicio_da_voz.append(0)
	Configuracoes.connect("alteradas", self, "_aplicar_volumes")
	_aplicar_volumes()
	Campanha.connect("comprado", self, "tocar", ["moeda"])
	get_tree().connect("node_added", self, "_ao_entrar_na_cena")


func _montar_barramentos() -> void:
	AudioServer.add_bus()
	AudioServer.set_bus_name(1, BARRAMENTO)
	AudioServer.set_bus_send(1, "Master")
	var limitador := AudioEffectLimiter.new()
	limitador.ceiling_db = -1.0
	limitador.threshold_db = -6.0
	AudioServer.add_bus_effect(1, limitador)


func _aplicar_volumes() -> void:
	var valores: Dictionary = Configuracoes.valores
	_definir_volume(0, valores.volume_geral)
	_definir_volume(1, valores.volume_efeitos)
	AudioServer.set_bus_mute(0, valores.mudo or valores.volume_geral <= 0)


func _definir_volume(barramento: int, por_cento: int) -> void:
	AudioServer.set_bus_volume_db(barramento, linear2db(max(0.0001, por_cento / 100.0)))


# Devolve falso quando um dos limites descarta o som.
func tocar(id: String, ajuste_db := 0.0) -> bool:
	var som: Resource = _sons.get(id)
	if som == null:
		push_warning("Som desconhecido: " + id)
		return false
	var agora := OS.get_ticks_msec()
	if agora - _ultimo.get(id, -100000) < som.intervalo * 1000.0:
		recusados += 1
		return false
	var voz := _escolher_voz(som)
	if voz < 0:
		recusados += 1
		return false
	_ultimo[id] = agora
	_som_da_voz[voz] = som
	_inicio_da_voz[voz] = agora
	_vozes[voz].stream = som.arquivo
	_vozes[voz].volume_db = som.volume_db + ajuste_db
	_vozes[voz].play()
	tocados[id] = tocados.get(id, 0) + 1
	return true


func vozes_ativas(id := "") -> int:
	var total := 0
	for i in VOZES:
		if _vozes[i].playing and (id == "" or _som_da_voz[i].id == id):
			total += 1
	return total


# Uma voz livre ou, sem nenhuma, a menos importante e mais antiga.
func _escolher_voz(som: Resource) -> int:
	var livre := -1
	var substituivel := -1
	var iguais := 0
	for i in VOZES:
		if not _vozes[i].playing:
			livre = i
			continue
		if _som_da_voz[i] == som:
			iguais += 1
		if _som_da_voz[i].prioridade < som.prioridade and (substituivel < 0 \
				or _som_da_voz[i].prioridade < _som_da_voz[substituivel].prioridade \
				or (_som_da_voz[i].prioridade == _som_da_voz[substituivel].prioridade \
				and _inicio_da_voz[i] < _inicio_da_voz[substituivel])):
			substituivel = i
	if iguais >= som.maximo_de_vozes:
		return -1
	return livre if livre >= 0 else substituivel


# --- o que o jogo avisa ---

func _ao_entrar_na_cena(no: Node) -> void:
	if no is BaseButton:
		if not no.is_connected("pressed", self, "tocar"):
			no.connect("pressed", self, "tocar", ["clique"])
			no.connect("gui_input", self, "_ao_tocar_botao", [no])
	elif no.has_signal("batalha_aberta"):
		if not no.is_connected("batalha_aberta", self, "acompanhar"):
			no.connect("batalha_aberta", self, "acompanhar")
			no.connect("comando_recusado", self, "tocar", ["bloqueio"])


func _ao_tocar_botao(evento: InputEvent, botao: BaseButton) -> void:
	if botao.disabled and evento is InputEventMouseButton and evento.pressed and evento.button_index == BUTTON_LEFT:
		tocar("bloqueio")


func acompanhar(batalha: Node2D) -> void:
	_batalha = batalha
	batalha.registro.connect("acontecimento", self, "_ao_acontecer")
	batalha.pocoes.connect("quantidade_alterada", self, "_ao_usar_pocao")
	batalha.recrutamento.connect("soldado_recrutado", self, "_ao_recrutar")
	batalha.recrutamento.connect("heroi_recrutado", self, "_ao_recrutar")
	batalha.connect("encerrada", self, "_ao_encerrar")


func _ao_acontecer(id: String, x: float) -> void:
	if is_instance_valid(_batalha):
		tocar(id, 0.0 if _batalha.na_tela(x, MARGEM_DA_TELA) else FORA_DA_TELA_DB)


func _ao_usar_pocao(_indice: int, _quantidade: int) -> void:
	tocar("pocao")


func _ao_recrutar(_dados: Resource) -> void:
	tocar("recrutar")


func _ao_encerrar(resultado: Reference) -> void:
	tocar("vitoria" if resultado.vitoria else "derrota")
