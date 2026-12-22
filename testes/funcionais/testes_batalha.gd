extends SceneTree
# Testes funcionais da Fase 2, na tela real da batalha. Uso:
#   Godot --no-window --path <projeto> --script res://testes/funcionais/testes_batalha.gd
# A simulação avança com delta fixo, chamada direto pelos testes.
# Código de saída: quantidade de testes reprovados.

const TELA := preload("res://cenas/telas/tela_batalha.tscn")
const ESTAGIO := preload("res://dados/estagios/estagio_teste.tres")
const Resultado := preload("res://scripts/modelos/resultado_da_batalha.gd")
const Resposta := preload("res://scripts/batalha/recrutamento.gd").Resposta
const JogadorSimulado := preload("res://testes/funcionais/jogador_simulado.gd")
const DT := 1.0 / 60.0
const JOGADOR := 0
const INIMIGO := 1

const TESTES := [
	["01", "Movimentação do herói", "_movimentacao"],
	["02", "Ataque básico do herói", "_ataque_heroi"],
	["03", "Dano recebido pelo herói", "_dano_no_heroi"],
	["04", "IA do soldado aliado", "_ia_soldado"],
	["05", "IA do inimigo", "_ia_inimigo"],
	["06", "Combate entre unidades", "_combate"],
	["07", "Morte e remoção de unidades", "_morte"],
	["08", "Dano às fortalezas", "_dano_fortalezas"],
	["09", "Ouro inicial", "_ouro_inicial"],
	["10", "Recompensa por abate", "_recompensa"],
	["11", "Recrutamento", "_recrutamento"],
	["12", "Bloqueio sem ouro", "_sem_ouro"],
	["13", "Bloqueio no limite de unidades", "_no_limite"],
	["14", "Vitória", "_vitoria"],
	["15", "Derrota", "_derrota"],
	["16", "Morte do herói com condição habilitada", "_heroi_habilitada"],
	["17", "Morte do herói com condição desabilitada", "_heroi_desabilitada"],
	["18", "Reinício da batalha", "_reinicio"],
	["A", "Multidão: ninguém preso nem sobreposto", "_multidao"],
	["B", "Partida completa vencida pelo jogador simulado", "_partida_completa"],
	["C", "Derrota por inatividade", "_inatividade"],
]

# Outras suítes estendem este arquivo e trocam só a lista.
func _testes() -> Array:
	return TESTES


var tela: Node
var batalha: Node2D
var _falhas := []
var _valores := []


func _init() -> void:
	call_deferred("_executar")


func _executar() -> void:
	var reprovados = 0
	for teste in _testes():
		_falhas = []
		_valores = []
		var andamento = call(teste[2])
		if andamento is GDScriptFunctionState:
			yield(andamento, "completed")
		# Um erro de script interrompe o teste em silêncio, antes da anotação final.
		if _valores.empty():
			_falhas.append("o teste parou antes do fim")
		_soltar_tudo()
		yield(_fechar(), "completed")
		var ok = _falhas.empty()
		if not ok:
			reprovados += 1
		print("TESTE %s %s | %s | %s" % [teste[0], "APROVADO" if ok else "REPROVADO", teste[1], PoolStringArray(_valores).join("; ")])
		for falha in _falhas:
			print("    FALHA: " + falha)
	print("TOTAL: %d aprovados, %d reprovados" % [_testes().size() - reprovados, reprovados])
	quit(reprovados)


# --- apoio ---

func _abrir(mudancas := {}, classe = null) -> void:
	var estagio = ESTAGIO.duplicate()
	for campo in mudancas:
		estagio.set(campo, mudancas[campo])
	tela = TELA.instance()
	tela.estagio = estagio
	tela.classe = classe if classe != null else estagio.heroi
	root.add_child(tela)
	_adotar()


func _adotar() -> void:
	batalha = tela.batalha
	batalha.set_process(false)


func _fechar() -> void:
	if tela != null:
		tela.queue_free()
		tela = null
	yield(self, "idle_frame")
	yield(self, "idle_frame")


func _avancar(segundos: float) -> void:
	for _i in int(round(segundos / DT)):
		batalha.avancar(DT)


func _soltar_tudo() -> void:
	for acao in ["heroi_esquerda", "heroi_direita", "heroi_atacar"]:
		Input.action_release(acao)


func _conferir(condicao: bool, descricao: String) -> void:
	if not condicao:
		_falhas.append(descricao)


func _anotar(texto: String) -> void:
	_valores.append(texto)


func _inimigo(x: float) -> Node2D:
	return _colocar(ESTAGIO.inimigos[0], INIMIGO, x)


func _soldado(x: float) -> Node2D:
	return _colocar(ESTAGIO.recrutaveis[0], JOGADOR, x)


func _colocar(dados: Resource, lado: int, x: float) -> Node2D:
	batalha._criar_com_ia(dados, lado)
	var unidade: Node2D = batalha.registro.unidades[lado].back()
	unidade.position.x = x
	return unidade


func _sem_ondas() -> Dictionary:
	return {"inimigos": []}


# No jogo o HUD se atualiza uma vez por quadro; aqui, antes de cada leitura.
func _hud(caminho: String) -> Node:
	tela.get_node("Hud").atualizar_pendentes()
	return tela.get_node("Hud/" + caminho)


func _texto(caminho: String) -> String:
	return _hud(caminho).text


# --- os 18 testes obrigatórios ---

func _movimentacao() -> void:
	_abrir(_sem_ondas())
	var heroi: Node2D = batalha.heroi
	var x0 = heroi.position.x
	Input.action_press("heroi_direita")
	_avancar(1.0)
	var direita = heroi.position.x - x0
	_conferir(abs(direita - heroi.velocidade) < 1.0, "1 s à direita andou %.1f px" % direita)
	Input.action_release("heroi_direita")
	_avancar(0.5)
	_conferir(heroi.position.x == x0 + direita, "não parou ao soltar a tecla")
	Input.action_press("heroi_esquerda")
	_avancar(0.5)
	var esquerda = x0 + direita - heroi.position.x
	_conferir(abs(esquerda - heroi.velocidade / 2) < 1.0, "0,5 s à esquerda andou %.1f px" % esquerda)
	_avancar(20.0)
	var minimo = heroi.position.x
	Input.action_release("heroi_esquerda")
	Input.action_press("heroi_direita")
	_avancar(20.0)
	var maximo = heroi.position.x
	_conferir(minimo == heroi.limite_esquerdo and maximo == heroi.limite_direito, "saiu dos limites: %.0f a %.0f" % [minimo, maximo])
	_anotar("1 s = %.1f px; limites %.0f a %.0f" % [direita, minimo, maximo])
	Input.action_release("heroi_direita")
	# Teclado de verdade, passando pelo Input Map.
	_conferir(InputMap.get_action_list("heroi_esquerda").size() == 2 and InputMap.get_action_list("heroi_atacar").size() == 2, "teclas faltando")
	var tecla = InputEventKey.new()
	tecla.scancode = KEY_A
	tecla.pressed = true
	Input.parse_input_event(tecla)
	Input.flush_buffered_events()
	_conferir(Input.is_action_pressed("heroi_esquerda"), "a tecla A não aciona o movimento")
	tecla = InputEventKey.new()
	tecla.scancode = KEY_A
	Input.parse_input_event(tecla)
	Input.flush_buffered_events()


func _ataque_heroi() -> void:
	_abrir(_sem_ondas())
	var heroi: Node2D = batalha.heroi
	heroi.position.x = 1000.0
	var alvo = _inimigo(1070.0)
	Input.action_press("heroi_atacar")
	_avancar(0.3)
	var golpe: float = heroi.origem().dano(1.0, alvo.defesa_atual())
	_conferir(abs(alvo.vida_maxima - alvo.vida - golpe) < 0.01, "vida do alvo: %.1f" % alvo.vida)
	_anotar("1 golpe: %.0f para %.0f" % [alvo.vida_maxima, alvo.vida])
	alvo.definir_vida(10000.0)
	_avancar(6.0)
	var golpes = (10000.0 - alvo.vida) / golpe
	_conferir(abs(golpes - 6.0 / heroi.intervalo_ataque) <= 1.0, "golpes em 6 s: %.0f" % golpes)
	_anotar("%.0f golpes em 6 s com intervalo de %.1f s" % [golpes, heroi.intervalo_ataque])
	alvo.position.x = 1400.0
	alvo.definir_vida(10000.0)
	heroi.virar(1.0)
	_avancar(0.5)
	_conferir(alvo.vida == 10000.0, "acertou fora do alcance")


func _dano_no_heroi() -> void:
	_abrir(_sem_ondas())
	var heroi: Node2D = batalha.heroi
	heroi.position.x = 1000.0
	_inimigo(1070.0)
	_avancar(3.0)
	var perdida: float = heroi.vida_maxima - heroi.vida
	_conferir(perdida > 0.0, "o herói não perdeu vida")
	_conferir(_hud("Topo/Heroi").value == heroi.vida, "HUD diferente da vida do herói")
	_anotar("perdeu %.0f em 3 s; HUD mostra %s" % [perdida, _texto("Topo/Heroi/Valor")])


func _ia_soldado() -> void:
	_abrir(_sem_ondas())
	var soldado = _soldado(600.0)
	_avancar(2.0)
	var andou = soldado.position.x - 600.0
	_conferir(abs(andou - soldado.velocidade * 2) < 20.0, "avanço em 2 s: %.0f px" % andou)
	var inimigo = _inimigo(soldado.position.x + 200.0)
	inimigo.velocidade = 0.0
	inimigo.ataque = 0.0
	_avancar(5.0)
	_conferir(soldado.alcanca(inimigo) or not inimigo.vivo, "não chegou ao alvo")
	_conferir(inimigo.vida < inimigo.vida_maxima, "não atacou")
	var parado = soldado.position.x
	_avancar(1.0)
	_conferir(soldado.position.x == parado, "não interrompeu o avanço para lutar")
	_avancar(12.0)
	_conferir(not is_instance_valid(inimigo) or not inimigo.vivo, "não eliminou o alvo")
	_conferir(soldado.position.x > parado + 50.0, "não retomou o avanço")
	_anotar("avançou %.0f px em 2 s; parou em %.0f para lutar; depois seguiu até %.0f" % [andou, parado, soldado.position.x])


func _ia_inimigo() -> void:
	_abrir(_sem_ondas())
	var heroi: Node2D = batalha.heroi
	heroi.position.x = 1000.0
	var inimigo = _inimigo(1800.0)
	_avancar(2.0)
	var andou = 1800.0 - inimigo.position.x
	_conferir(abs(andou - inimigo.velocidade * 2) < 20.0, "avanço em 2 s: %.0f px" % andou)
	var soldado = _soldado(inimigo.position.x - 80.0)
	_avancar(3.0)
	_conferir(soldado.vida < soldado.vida_maxima, "não atacou o soldado")
	_anotar("avançou %.0f px em 2 s; tirou %.0f do soldado" % [andou, soldado.vida_maxima - soldado.vida])
	soldado.receber_dano(9999.0, INIMIGO)
	inimigo.definir_vida(9999.0)
	inimigo.position.x = 1200.0
	_avancar(6.0)
	_conferir(heroi.vida < heroi.vida_maxima, "não atacou o herói")
	_anotar("tirou %.0f do herói" % (heroi.vida_maxima - heroi.vida))


func _combate() -> void:
	_abrir(_sem_ondas())
	var soldado = _soldado(1000.0)
	var inimigo = _inimigo(1060.0)
	_avancar(2.5)
	_conferir(soldado.vida < soldado.vida_maxima and inimigo.vida < inimigo.vida_maxima, "os dois deveriam perder vida")
	_anotar("após 2,5 s: soldado %.0f, inimigo %.0f" % [soldado.vida, inimigo.vida])
	var antes = soldado.vida
	_conferir(not soldado.receber_dano(10.0, JOGADOR) and soldado.vida == antes, "aceitou dano do próprio lado")
	var fortaleza: Node2D = batalha.registro.fortalezas[JOGADOR]
	_conferir(not fortaleza.receber_dano(10.0, JOGADOR), "fortaleza aceitou dano do próprio lado")
	_anotar("dano do mesmo lado recusado")


func _morte() -> void:
	_abrir(_sem_ondas())
	var total: int = batalha.registro.total()
	var inimigo = _inimigo(1500.0)
	_conferir(batalha.registro.total() == total + 1, "não entrou no registro")
	inimigo.receber_dano(9999.0, JOGADOR)
	_conferir(not inimigo.vivo and batalha.registro.total() == total, "continuou no registro")
	_avancar(1.0)
	yield(self, "idle_frame")
	yield(self, "idle_frame")
	_conferir(not is_instance_valid(inimigo), "o nó não foi liberado")
	_conferir(batalha.get_node("Unidades").get_child_count() == total, "sobraram nós")
	_anotar("registro %d, %d, %d; nó liberado após a animação" % [total, total + 1, batalha.registro.total()])


func _dano_fortalezas() -> void:
	_abrir(_sem_ondas())
	batalha.heroi.position.x = 1200.0
	var f_inimiga: Node2D = batalha.registro.fortalezas[INIMIGO]
	var f_jogador: Node2D = batalha.registro.fortalezas[JOGADOR]
	_soldado(f_inimiga.position.x - 200.0)
	_inimigo(f_jogador.position.x + 200.0)
	_avancar(6.0)
	_conferir(f_inimiga.vida < f_inimiga.vida_maxima, "soldado não danificou a fortaleza inimiga")
	_conferir(f_jogador.vida < f_jogador.vida_maxima, "inimigo não danificou a fortaleza do jogador")
	_conferir(_hud("Topo/FortalezaInimiga").value == f_inimiga.vida, "HUD desatualizado")
	_anotar("inimiga %s; jogador %s" % [_texto("Topo/FortalezaInimiga/Valor"), _texto("Topo/FortalezaJogador/Valor")])
	var antes = f_inimiga.vida
	batalha.heroi.position.x = f_inimiga.position.x - 140.0
	batalha.heroi.virar(1.0)
	Input.action_press("heroi_atacar")
	_avancar(0.3)
	_conferir(antes - f_inimiga.vida >= batalha.heroi.ataque, "herói não danificou a fortaleza")


func _ouro_inicial() -> void:
	_abrir(_sem_ondas())
	_conferir(batalha.economia.ouro == ESTAGIO.ouro_inicial, "ouro: %d" % batalha.economia.ouro)
	_avancar(10.0)
	_conferir(abs(batalha.economia.ouro - ESTAGIO.ouro_inicial - 40) <= 1, "em 10 s, a renda deu %d" % (batalha.economia.ouro - ESTAGIO.ouro_inicial))
	_anotar("%d no início e mais %d em 10 s; HUD mostra '%s'" % [ESTAGIO.ouro_inicial, batalha.economia.ouro - ESTAGIO.ouro_inicial, _texto("Base/Ouro")])
	_conferir(_texto("Base/Ouro") == "Ouro: %d" % batalha.economia.ouro, "HUD errado")


func _recompensa() -> void:
	_abrir(_sem_ondas())
	var antes: int = batalha.economia.ouro
	var inimigo = _inimigo(1500.0)
	var recompensa := 12 # 40% dos 30 que ela custa
	inimigo.receber_dano(9999.0, JOGADOR)
	inimigo.receber_dano(9999.0, JOGADOR)
	_conferir(batalha.economia.ouro == antes + recompensa, "ouro: %d" % batalha.economia.ouro)
	_soldado(1500.0).receber_dano(9999.0, INIMIGO)
	_conferir(batalha.economia.ouro == antes + recompensa, "a morte de um soldado mudou o ouro")
	_anotar("%d para %d, uma só vez" % [antes, batalha.economia.ouro])


func _recrutamento() -> void:
	_abrir(_sem_ondas())
	var custo: int = ESTAGIO.recrutaveis[0].custo
	var botao: Button = _hud("Tropas/Tropa1")
	_conferir(botao.focus_mode == Control.FOCUS_NONE, "o botão captura a barra de espaço")
	_conferir(str(custo) in botao.text, "custo ausente do botão")
	botao.emit_signal("pressed")
	_conferir(batalha.registro.unidades[JOGADOR].size() == 2 and batalha.economia.ouro == ESTAGIO.ouro_inicial - custo, "o botão não recrutou")
	var tecla = InputEventKey.new()
	tecla.scancode = KEY_1
	tecla.pressed = true
	tela._unhandled_input(tecla)
	_conferir(batalha.registro.unidades[JOGADOR].size() == 3 and batalha.economia.ouro == ESTAGIO.ouro_inicial - 2 * custo, "a tecla 1 não recrutou")
	_anotar("botão e tecla 1: 2 soldados, ouro %d para %d; '%s'" % [ESTAGIO.ouro_inicial, batalha.economia.ouro, _texto("Topo/Unidades")])


func _sem_ouro() -> void:
	var custo: int = ESTAGIO.recrutaveis[0].custo
	_abrir({"inimigos": [], "ouro_inicial": custo - 1})
	_conferir(batalha.recrutar(0) == Resposta.SEM_OURO, "resposta errada")
	_conferir(batalha.registro.total() == 1 and batalha.economia.ouro == custo - 1, "recrutou ou cobrou sem saldo")
	_conferir(_hud("Tropas/Tropa1").disabled, "botão habilitado sem saldo")
	batalha.economia.ganhar(1, "teste")
	_conferir(not _hud("Tropas/Tropa1").disabled and batalha.recrutar(0) == Resposta.OK, "não liberou com o saldo exato")
	_anotar("bloqueado com %d, liberado com %d" % [custo - 1, custo])


func _no_limite() -> void:
	_abrir({"inimigos": [], "ouro_inicial": 100000, "limite_unidades": 5})
	for _i in 4:
		_conferir(batalha.recrutar(0) == Resposta.OK, "recusou antes do limite")
	var ouro: int = batalha.economia.ouro
	_conferir(batalha.recrutar(0) == Resposta.LIMITE and batalha.economia.ouro == ouro, "passou do limite ou cobrou")
	_conferir(_hud("Tropas/Tropa1").disabled, "botão habilitado no limite")
	_anotar("com limite 5: %s" % _texto("Topo/Unidades"))
	batalha.registro.unidades[JOGADOR].back().receber_dano(9999.0, INIMIGO)
	_conferir(batalha.recrutar(0) == Resposta.OK, "não liberou a vaga após uma morte")
	yield(_fechar(), "completed")
	# Com o limite real e ouro inimigo de sobra, inimigos não tomam as vagas do jogador.
	_abrir({"vida_fortaleza_jogador": 1e9, "morte_do_heroi_derrota": false})
	batalha.comandante.economia.ganhar(100000, "teste")
	_avancar(15.0)
	var inimigos: int = batalha.registro.unidades[INIMIGO].size()
	_conferir(inimigos <= ESTAGIO.maximo_inimigos and ESTAGIO.maximo_inimigos < ESTAGIO.limite_unidades, "inimigos: %d" % inimigos)
	batalha.economia.ganhar(100000, "teste")
	for _i in ESTAGIO.limite_unidades * 2:
		batalha.recrutar(0)
	_conferir(batalha.registro.total() == ESTAGIO.limite_unidades, "total: %d" % batalha.registro.total())
	_anotar("limite real: %d inimigos no máximo, total %d" % [inimigos, batalha.registro.total()])


func _vitoria() -> void:
	_abrir()
	_avancar(5.0)
	_soldado(1200.0)
	_avancar(0.5)
	var fortaleza: Node2D = batalha.registro.fortalezas[INIMIGO]
	batalha.heroi.position.x = fortaleza.position.x - 140.0
	for inimigo in batalha.registro.unidades[INIMIGO].duplicate():
		inimigo.position.x = 700.0
	fortaleza.vida = 20.0
	batalha.heroi.virar(1.0)
	Input.action_press("heroi_atacar")
	_avancar(0.5)
	_conferir_fim(true, Resultado.FORTALEZA_INIMIGA_DESTRUIDA, "VITÓRIA")


func _derrota() -> void:
	_abrir()
	_avancar(5.0)
	var fortaleza: Node2D = batalha.registro.fortalezas[JOGADOR]
	batalha.heroi.position.x = 1500.0
	fortaleza.vida = 10.0
	_inimigo(fortaleza.position.x + 140.0)
	_avancar(1.0)
	_conferir_fim(false, Resultado.FORTALEZA_JOGADOR_DESTRUIDA, "DERROTA")


# Usada por vitória, derrota e morte do herói.
func _conferir_fim(vitoria: bool, motivo: String, titulo: String) -> void:
	var resultado: Reference = batalha.resultado
	if resultado == null:
		_conferir(false, "a batalha não terminou")
		return
	_conferir(resultado.vitoria == vitoria and resultado.motivo == motivo, "resultado: %s" % resultado.motivo)
	var posicoes = []
	for lado in batalha.registro.unidades:
		for unidade in lado:
			posicoes.append([unidade, unidade.position, unidade.vida])
	var total: int = batalha.registro.total()
	Input.action_press("heroi_direita")
	_avancar(10.0)
	for p in posicoes:
		_conferir(p[0].position == p[1] and p[0].vida == p[2], "uma unidade agiu após o fim")
	batalha.economia.ganhar(1000, "teste")
	_conferir(batalha.recrutar(0) == Resposta.ENCERRADA and batalha.registro.total() == total, "recrutou após o fim")
	_conferir(_hud("Fim").visible and _texto("Fim/Titulo") == titulo, "tela de fim errada")
	_anotar("'%s', %s; %d unidades congeladas; recrutamento bloqueado" % [_texto("Fim/Titulo"), resultado.motivo, total])


func _heroi_habilitada() -> void:
	_abrir({"inimigos": [], "morte_do_heroi_derrota": true})
	_soldado(900.0)
	batalha.heroi.position.x = 1000.0
	batalha.heroi.vida = 5.0
	_inimigo(1070.0)
	_avancar(2.0)
	_conferir_fim(false, Resultado.HEROI_MORTO, "DERROTA")


func _heroi_desabilitada() -> void:
	_abrir({"inimigos": [], "morte_do_heroi_derrota": false})
	batalha.heroi.position.x = 1000.0
	batalha.heroi.vida = 5.0
	var inimigo = _inimigo(1070.0)
	_avancar(2.0)
	_conferir(not batalha.heroi.vivo, "o herói não morreu")
	_conferir(batalha.resultado == null, "a batalha terminou")
	var x = inimigo.position.x
	_avancar(2.0)
	_conferir(inimigo.position.x < x - 50.0, "o inimigo parou de agir")
	_conferir(batalha.recrutar(0) == Resposta.OK, "o recrutamento parou")
	yield(self, "idle_frame")
	yield(self, "idle_frame")
	var camera: Node2D = batalha.get_node("Camera")
	var camera_x = camera.position.x
	Input.action_press("heroi_direita")
	_avancar(0.5)
	_conferir(camera.position.x > camera_x, "a câmera não ficou livre")
	Input.action_release("heroi_direita")
	batalha.registro.fortalezas[INIMIGO].receber_dano(1e9, JOGADOR)
	_conferir(batalha.resultado != null and batalha.resultado.vitoria, "não dá mais para vencer")
	_anotar("batalha seguiu sem o herói: inimigo avançou, recrutamento e vitória possíveis")


func _reinicio() -> void:
	_abrir({"ouro_inicial": 200})
	yield(self, "idle_frame")
	var nos_iniciais = _contar(tela)
	var globais = Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
	for i in 5:
		_avancar(12.0)
		batalha.recrutar(0)
		batalha.recrutar(0)
		batalha.registro.fortalezas[i % 2].receber_dano(1e9, 1 - i % 2)
		_conferir(_hud("Fim").visible, "não terminou na rodada %d" % i)
		var anterior = batalha
		if i % 2 == 0:
			_hud("Fim/Reiniciar").emit_signal("pressed")
		else:
			var tecla = InputEventKey.new()
			tecla.scancode = KEY_R
			tecla.pressed = true
			tela._unhandled_input(tecla)
		_adotar()
		_conferir(batalha != anterior, "a batalha não foi trocada")
		yield(self, "idle_frame")
		yield(self, "idle_frame")
		_conferir(not is_instance_valid(anterior), "a batalha anterior continua na memória")
		_conferir(batalha.economia.ouro == 200 and _texto("Base/Ouro") == "Ouro: 200", "ouro: %d" % batalha.economia.ouro)
		_conferir(batalha.registro.total() == 1 and batalha.resultado == null and not _hud("Fim").visible, "estado antigo")
		_conferir(batalha.heroi.vida == batalha.heroi.vida_maxima, "vida do herói")
		# O HUD e o serviço de áudio, uma vez cada.
		var ouvintes := _ouvintes(batalha, "encerrada")
		_conferir(ouvintes.size() == 2 and tela.get_node("Hud") in ouvintes and root.get_node("Audio") in ouvintes, "ouvintes do fim da batalha: %s" % [ouvintes])
		_conferir(_ouvintes(batalha.economia, "ouro_alterado").size() == 1, "sinais duplicados")
	_conferir(_contar(tela) == nos_iniciais, "nós: %d para %d" % [nos_iniciais, _contar(tela)])
	_conferir(Performance.get_monitor(Performance.OBJECT_NODE_COUNT) == globais, "nós globais: %d para %d" % [globais, Performance.get_monitor(Performance.OBJECT_NODE_COUNT)])
	_anotar("5 reinícios (botão e tecla R): %d nós antes e depois; ouro sempre 200" % nos_iniciais)


func _ouvintes(objeto: Object, sinal: String) -> Array:
	var lista := []
	for conexao in objeto.get_signal_connection_list(sinal):
		lista.append(conexao.target)
	return lista


func _contar(no: Node) -> int:
	var total = 1
	for filho in no.get_children():
		total += _contar(filho)
	return total


# --- testes adicionais ---

func _multidao(mista := false) -> void:
	_abrir({"inimigos": [], "ouro_inicial": 100000, "vida_fortaleza_jogador": 1000.0, "vida_fortaleza_inimiga": 1000.0, "morte_do_heroi_derrota": false})
	batalha.heroi.receber_dano(1e9, INIMIGO)
	if mista:
		for i in 3:
			batalha.recrutar_heroi(i)
	for i in 27 if mista else 30:
		batalha.recrutar(i % 4 if mista else 0)
	for i in 30:
		batalha._criar_com_ia(ESTAGIO.inimigos[i % ESTAGIO.inimigos.size() if mista else 0], INIMIGO)
	var espera = {} # segundos seguidos parada, sem alvo no alcance
	var presa = {} # idem, sem ninguém lutando ou andando no começo da fila
	var maior_espera = 0.0
	var maior_presa = 0.0
	var tempo = 0.0
	var pares = 0
	var amostras = 0
	for passo in 60 * 180:
		if batalha.resultado != null:
			break
		batalha.avancar(DT)
		tempo += DT
		for lado in batalha.registro.unidades:
			for u in lado:
				var id: int = u.get_instance_id()
				if u.estado != u.Estado.PARADO or _luta(u):
					espera[id] = 0.0
					presa[id] = 0.0
					continue
				espera[id] = espera.get(id, 0.0) + DT
				presa[id] = 0.0 if _fila_ativa(u) else presa.get(id, 0.0) + DT
				maior_espera = max(maior_espera, espera[id])
				if presa[id] > maior_presa:
					maior_presa = presa[id]
					if maior_presa > 2.0 and int(maior_presa * 60) % 60 == 0:
						print("    presa: t=%.1f lado=%d x=%.1f fileira=%d dir=%d bloq=%s alvo=%s" % [tempo, u.lado, u.position.x, u.fileira, u.direcao, u.controle._bloqueada, u.controle.alvo])
		if passo % 60 == 0 and tempo > 15.0:
			amostras += 1
			for lado in batalha.registro.unidades:
				for i in lado.size():
					for j in range(i + 1, lado.size()):
						if lado[i].fileira == lado[j].fileira and abs(lado[i].position.x - lado[j].position.x) < 12.0:
							pares += 1
		if passo % 300 == 0:
			yield(self, "idle_frame")
	var vivos: Array = batalha.registro.unidades
	# Um curandeiro sozinho recua até a própria fortaleza, que cai antes dele.
	_conferir(_que_lutam(vivos[0]) == 0 or _que_lutam(vivos[1]) == 0, "60 unidades não resolveram a luta: %d x %d" % [vivos[0].size(), vivos[1].size()])
	_conferir(batalha.resultado != null, "a batalha não terminou em 180 s")
	_conferir(maior_presa < 2.0, "uma unidade ficou presa por %.1f s" % maior_presa)
	_conferir(pares <= amostras, "sobreposições frequentes: %d em %d amostras" % [pares, amostras])
	_anotar("30 x 30 terminou em %d x %d, fortaleza destruída aos %.0f s; ninguém preso (máx. %.1f s); maior espera atrás de quem luta %.1f s; %d sobreposições em %d amostras" % [vivos[0].size(), vivos[1].size(), tempo, maior_presa, maior_espera, pares, amostras])


func _que_lutam(lado: Array) -> int:
	var quantos := 0
	for u in lado:
		if not u.dados.curandeiro:
			quantos += 1
	return quantos


func _luta(u: Node2D) -> bool:
	# Curandeiro no lugar dele, sem ninguém para curar, não está à espera.
	if u.dados.curandeiro and abs(u.controle._posto - u.position.x) <= 24.0:
		return true
	return u.controle.alvo != null and is_instance_valid(u.controle.alvo) and u.alcanca(u.controle.alvo)


func _fila_ativa(u: Node2D) -> bool:
	var atual := u
	for _i in 64:
		var seguinte: Node2D = null
		for outro in batalha.registro.unidades[u.lado]:
			var a_frente: float = (outro.position.x - atual.position.x) * atual.direcao
			if outro != atual and outro.fileira == atual.fileira and outro.direcao == atual.direcao \
					and (a_frente > 0.0 or (a_frente == 0.0 and outro.get_instance_id() < atual.get_instance_id())) and a_frente < 50.0:
				if seguinte == null or abs(outro.position.x - atual.position.x) < abs(seguinte.position.x - atual.position.x):
					seguinte = outro
		if seguinte == null:
			return false
		if _luta(seguinte) or seguinte.estado != seguinte.Estado.PARADO:
			return true
		atual = seguinte
	return false


func _partida_completa(classe = null) -> void:
	_abrir({}, classe)
	var jogador = JogadorSimulado.new()
	var tempo = 0.0
	var passos = 0
	while batalha.resultado == null and tempo < 900.0:
		jogador.jogar(batalha, DT)
		batalha.avancar(DT)
		tempo += DT
		passos += 1
		if passos % 300 == 0:
			yield(self, "idle_frame")
	var r: Reference = batalha.resultado
	_conferir(r != null and r.vitoria, "não venceu: %s" % ("sem fim em 900 s" if r == null else r.motivo))
	if r != null:
		_anotar("%s em %.0f s; %d abates; %d soldados e %d heróis recrutados; %d habilidades; %d poções; herói com %.0f de vida; fortaleza com %.0f" % [
			"venceu" if r.vitoria else "perdeu", r.duracao, r.inimigos_eliminados, jogador.recrutados, jogador.herois, jogador.habilidades, jogador.pocoes, batalha.heroi.vida, batalha.registro.fortalezas[JOGADOR].vida])


func _inatividade(classe = null) -> void:
	_abrir({}, classe)
	var tempo = 0.0
	while batalha.resultado == null and tempo < 900.0:
		_avancar(1.0)
		tempo += 1.0
		yield(self, "idle_frame")
	var r: Reference = batalha.resultado
	_conferir(r != null and not r.vitoria, "ficar parado não levou à derrota")
	if r != null:
		_anotar("derrota em %.0f s: %s" % [r.duracao, r.motivo])
