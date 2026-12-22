extends "res://testes/benchmark/benchmark.gd"
# Benchmark com IA e combate de verdade. A medição e os argumentos são os do
# benchmark da Fase 1; aqui só muda o que está em cena: a batalha real e o HUD.
#
# O total fica constante: quem morre é reposto no quadro seguinte. O herói e as
# fortalezas não morrem, para a batalha não acabar no meio da medição.
#
#   --bench-vida=40        vida de soldados e inimigos; 0 mantém a dos dados
#   --bench-completo=sim   Fase 3: herói e três aliados usando habilidades,
#                          as quatro tropas dos dois lados e, desde a
#                          Fase 8, elites das quatro características e o chefe
#   --bench-som=sim        Fase 5: toca os sons da batalha, em volume baixo

const CENA_BATALHA := preload("res://cenas/batalha/batalha.tscn")
const CENA_HUD := preload("res://cenas/interface/hud_batalha.tscn")
const ESTAGIO := preload("res://dados/estagios/estagio_teste.tres")
const HARGO := preload("res://dados/unidades/chefe_hargo.tres")
const ControleChefe := preload("res://scripts/batalha/controle_chefe.gd")
const Pedido := preload("res://scripts/modelos/pedido_de_batalha.gd")

const VIDA_SEM_FIM := 100000000.0
const TROCA_DE_LADO := 2.0 # segundos que o herói anda para cada lado

var _batalha: Node2D
var _tempo_heroi := 0.0
var _repostos := 0
var _menor_total := 999999
var _sim_soma := 0
var _piores := [] # [total, avancar, repor, criados, habilidades], em microssegundos
var _sim_pior := 0
var _sim_quadros := 0
var _lutando_soma := 0
var _completo := false
var _proximo := 0
var _habilidades := 0
var _hud: CanvasLayer
var _projeteis_max := 0
var _pedidas := []
var _vozes_max := 0


func _init() -> void:
	_opcoes["vida"] = "0"
	_opcoes["completo"] = "nao"
	_opcoes["som"] = "nao"


func _criar_unidades() -> void:
	var estagio: Resource = ESTAGIO.duplicate()
	estagio.largura_campo = 1366.0 # todas as unidades visíveis, como na Fase 1
	estagio.vida_fortaleza_jogador = VIDA_SEM_FIM
	estagio.vida_fortaleza_inimiga = VIDA_SEM_FIM
	estagio.ouro_inicial = 100000000
	estagio.limite_unidades = _unidades
	estagio.maximo_inimigos = _unidades / 2
	_completo = _opcoes["completo"] == "sim"
	if _completo:
		estagio.heroi = estagio.herois[1] # Mago: projéteis e áreas
	var classe: Resource = estagio.heroi.duplicate()
	classe.vida_maxima = VIDA_SEM_FIM
	estagio.herois.erase(estagio.heroi)
	estagio.heroi = classe
	if float(_opcoes["vida"]) > 0.0:
		estagio.recrutaveis = _todos_com_vida(estagio.recrutaveis)
		estagio.inimigos = _todos_com_vida(estagio.inimigos)
	if _completo:
		for i in 4:
			estagio.inimigos.append(estagio.inimigos[i + 3].de_elite(i + 1)) # mais do que em qualquer estágio
	_batalha = CENA_BATALHA.instance()
	$Unidades.add_child(_batalha)
	_batalha.set_process(false) # avançada aqui, para medir quanto custa
	var pedido := Pedido.new(estagio)
	pedido.tudo_liberado = true # as quatro habilidades em uso
	_batalha.iniciar(pedido)
	_hud = CENA_HUD.instance()
	add_child(_hud)
	_hud.acompanhar(_batalha)
	if _completo:
		for i in 3:
			_batalha.recrutar_heroi(i)
			_batalha.registro.unidades[0].back().definir_vida(VIDA_SEM_FIM)
		_batalha._por_em_campo(HARGO, 1, 1, ControleChefe).definir_vida(VIDA_SEM_FIM)
	if _opcoes["som"] == "sim":
		var audio := get_node("/root/Audio")
		audio.acompanhar(_batalha)
		AudioServer.set_bus_volume_db(0, -30.0) # o custo é o mesmo em qualquer volume
	_repor()


func _todos_com_vida(lista: Array) -> Array:
	var copias := []
	for dados in lista:
		copias.append(_com_vida(dados))
	return copias


func _com_vida(dados: Resource) -> Resource:
	var copia := dados.duplicate()
	copia.vida_maxima = float(_opcoes["vida"])
	return copia


func _criar_projeteis() -> void:
	pass


func _repor() -> int:
	var criados := 0
	for _i in _unidades / 2 - _batalha.registro.unidades[1].size():
		_batalha._criar_com_ia(_batalha.estagio.inimigos[_tipo(_batalha.estagio.inimigos)], 1)
		criados += 1
	for _i in _unidades - _batalha.registro.total():
		_batalha.recrutar(_tipo(_batalha.estagio.recrutaveis))
		criados += 1
	return criados


# No cenário completo os tipos se alternam; no da Fase 2, só o primeiro.
func _tipo(lista: Array) -> int:
	_proximo += 1
	return _proximo % lista.size() if _completo else 0


func _atualizar_texto(agora: int) -> void:
	var delta := get_process_delta_time()
	_tempo_heroi += delta
	var para_direita: bool = fmod(_tempo_heroi, TROCA_DE_LADO * 2.0) < TROCA_DE_LADO
	_pressionar("heroi_direita", para_direita)
	_pressionar("heroi_esquerda", not para_direita)
	_pressionar("heroi_atacar", true)

	var inicio := OS.get_ticks_usec()
	if _completo:
		for i in _batalha.heroi.habilidades.lista.size():
			if _batalha.heroi.habilidades.pronta(i) and not i in _pedidas:
				if _batalha.usar_habilidade(i) == 0:
					_pedidas.append(i)
			elif i in _pedidas and not _batalha.heroi.habilidades.pronta(i):
				_pedidas.erase(i)
				_habilidades += int(_medindo)
	var habilidades_antes: int = _batalha.executor._ondas.size() + _soma_dos_usos()
	var antes_de_avancar := OS.get_ticks_usec()
	_batalha.avancar(min(delta, _batalha.DELTA_MAXIMO))
	var antes_de_repor := OS.get_ticks_usec()
	var criados := _repor()
	var custo := OS.get_ticks_usec() - inicio
	if _medindo:
		_guardar_pior([custo, antes_de_repor - antes_de_avancar, OS.get_ticks_usec() - antes_de_repor, criados,
			_batalha.executor._ondas.size() + _soma_dos_usos() - habilidades_antes])
		_repostos += criados
		_menor_total = int(min(_menor_total, _batalha.registro.total()))
		_vozes_max = int(max(_vozes_max, get_node("/root/Audio").vozes_ativas()))
		_projeteis_max = int(max(_projeteis_max, _batalha.projeteis.quantidade_ativa()))
		_sim_soma += custo
		_sim_pior = int(max(_sim_pior, custo))
		_sim_quadros += 1
		if _texto_quadros == 0: # cerca de uma vez por segundo
			for lado in _batalha.registro.unidades:
				for unidade in lado:
					if unidade.estado == unidade.Estado.ATACANDO:
						_lutando_soma += 1
	._atualizar_texto(agora)


# Os passos mais caros, com o motivo: simulação ou reposição de quem morreu.
func _guardar_pior(passo: Array) -> void:
	if _piores.size() < 12 or passo[0] > _piores.back()[0]:
		_piores.append(passo)
		_piores.sort_custom(self, "_mais_caro")
		if _piores.size() > 12:
			_piores.pop_back()


func _mais_caro(a: Array, b: Array) -> bool:
	return a[0] > b[0]


func _soma_dos_usos() -> int:
	var soma := 0
	for unidade in _batalha.registro.unidades[0]:
		for usos in unidade.habilidades.usos:
			soma += usos
	return soma


func _pressionar(acao: String, sim: bool) -> void:
	if sim and not Input.is_action_pressed(acao):
		Input.action_press(acao)
	elif not sim and Input.is_action_pressed(acao):
		Input.action_release(acao)


func _finalizar() -> void:
	for p in _piores:
		print("PIOR total=%.2f avancar=%.2f repor=%.2f criados=%d habilidades=%d" % [p[0] / 1000.0, p[1] / 1000.0, p[2] / 1000.0, p[3], p[4]])
	var campos := {
		"menor_total": _menor_total,
		"mortes_repostas": _repostos,
		"atacando_media": "%.1f" % (_lutando_soma / float(max(1, _draw_calls_amostras))),
		"completo": _opcoes["completo"],
		"som": _opcoes["som"],
		"vozes_max": _vozes_max,
		"habilidades_do_heroi": _habilidades,
		"projeteis_max": _projeteis_max,
		"simulacao_media_ms": "%.3f" % (_sim_soma / 1000.0 / max(1, _sim_quadros)),
		"simulacao_pior_ms": "%.2f" % (_sim_pior / 1000.0),
	}
	for nome in campos:
		print("BENCH %s=%s" % [nome, campos[nome]])
	if _opcoes["csv"] != "":
		var valores := PoolStringArray()
		for nome in campos:
			valores.append(str(campos[nome]))
		_gravar(_opcoes["csv"].get_basename() + "_combate.csv",
			PoolStringArray(campos.keys()).join(",") + "\n" + valores.join(","))
	._finalizar()
