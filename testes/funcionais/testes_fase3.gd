extends "res://testes/funcionais/testes_batalha.gd"
# Testes da Fase 3: classes, habilidades, efeitos, projéteis, poções, heróis
# aliados e escolha de classe. Valores esperados vêm dos arquivos de dados.

const GUERREIRO := preload("res://dados/classes/guerreiro.tres")
const MAGO := preload("res://dados/classes/mago.tres")
const ARQUEIRO := preload("res://dados/classes/arqueiro.tres")
const CLERIGO := preload("res://dados/classes/clerigo.tres")
const CLASSES := [GUERREIRO, MAGO, ARQUEIRO, CLERIGO]
const RESISTENTE := preload("res://dados/unidades/inimigo_pesada.tres")
const Pocao := preload("res://scripts/batalha/pocoes.gd").Resposta
const Batalha := preload("res://scripts/batalha/batalha.gd")
const Habilidade := Batalha.RespostaHabilidade
const MUITA_VIDA := 100000.0


func _testes() -> Array:
	return [
		["19", "Cada classe se move e ataca", "_classes"],
		["20", "Habilidades do Guerreiro", "_guerreiro"],
		["21", "Habilidades do Mago", "_mago"],
		["22", "Habilidades do Arqueiro", "_arqueiro"],
		["23", "Habilidades do Clérigo", "_clerigo"],
		["24", "Recarga bloqueia o uso", "_recarga"],
		["25", "Classe com quatro habilidades", "_quatro_habilidades"],
		["26", "Projéteis: lados, limite e fim", "_projeteis"],
		["27", "Efeitos expiram e não se acumulam", "_efeitos"],
		["28", "Fortaleza só aceita dano", "_fortaleza"],
		["29", "Poções", "_pocoes"],
		["30", "Recrutar heróis aliados", "_herois_aliados"],
		["31", "IA dos heróis aliados usa habilidades", "_ia_herois"],
		["32", "Quem luta de longe recua", "_recuo"],
		["33", "Morte do aliado e morte do jogador", "_mortes"],
		["34", "Escolha e troca de classe", "_escolha"],
		["35", "Cinco reinícios com tudo em uso", "_reinicios"],
		["36", "Projéteis, infantaria pesada e compras do inimigo", "_unidades_novas"],
		["37", "Teclas", "_teclas"],
		["38", "Multidão mista: ninguém preso", "_multidao_mista"],
	]


# --- apoio ---

func _arena(classe: Resource, x := 1000.0) -> Node2D:
	_abrir(_sem_ondas(), classe)
	batalha.heroi.position.x = x
	batalha.heroi.virar(1.0)
	return batalha.heroi


# Alvo que não anda, não bate e quase não morre.
func _boneco(x: float) -> Node2D:
	return _imobilizar(_inimigo(x))


func _imobilizar(unidade: Node2D) -> Node2D:
	unidade.velocidade = 0.0
	unidade.ataque = 0.0
	unidade.deteccao = 0.0
	unidade.defesa = 0.0 # o golpe tira o ATK inteiro; a DEF tem testes próprios
	unidade.definir_vida(MUITA_VIDA)
	return unidade


# Mana e carga cheias, sem recargas: um teste por habilidade, sem esperar.
func _pronto(heroi: Node2D) -> void:
	heroi.habilidades.mana = heroi.habilidades.mana_maxima
	heroi.habilidades.carga = 100.0
	for i in heroi.habilidades._recargas.size():
		heroi.habilidades._recargas[i] = 0.0


func _perto(a: float, b: float, folga := 0.1) -> bool:
	return abs(a - b) <= folga


func _perdida(unidade: Node2D) -> float:
	return unidade.vida_maxima - unidade.vida


func _usar(indice: int, segundos := 0.6) -> void:
	_conferir(batalha.usar_habilidade(indice) == Habilidade.OK, "habilidade %d recusada" % indice)
	_avancar(segundos)


func _tecla(codigo: int) -> InputEventKey:
	var evento := InputEventKey.new()
	evento.scancode = codigo
	evento.pressed = true
	return evento


func _esperar_quadros() -> void:
	yield(self, "idle_frame")
	yield(self, "idle_frame")


# --- testes ---

func _classes() -> void:
	for classe in CLASSES:
		var heroi := _arena(classe)
		Input.action_press("heroi_direita")
		_avancar(1.0)
		Input.action_release("heroi_direita")
		var andou: float = heroi.position.x - 1000.0
		_conferir(abs(andou - classe.movimento_protagonista * 70.0) < 1.5, "%s andou %.1f" % [classe.nome, andou])
		var alvo := _boneco(heroi.position.x + classe.alcance * 60.0 + 30.0)
		Input.action_press("heroi_atacar")
		_avancar(5.0)
		Input.action_release("heroi_atacar")
		_avancar(1.0)
		var golpes: float = _perdida(alvo) / classe.ataque
		_conferir(abs(golpes - 5.0 * classe.ataques_por_segundo) <= 1.0 and _perto(golpes, round(golpes), 0.01), "%s: %.2f golpes em 5 s" % [classe.nome, golpes])
		var longe := _boneco(heroi.position.x + classe.alcance * 60.0 + 400.0)
		alvo.receber_dano(1e9, JOGADOR)
		Input.action_press("heroi_atacar")
		_avancar(2.0)
		Input.action_release("heroi_atacar")
		_conferir(_perdida(longe) == 0.0, classe.nome + " acertou fora do alcance")
		_anotar("%s: %.0f px/s, %.0f golpes de %.0f em 5 s" % [classe.nome, andou, golpes, classe.ataque])
		yield(_fechar(), "completed")


func _guerreiro() -> void:
	var heroi := _arena(GUERREIRO)
	var caminho := _boneco(1120.0)
	var costas := _boneco(900.0)
	var fora := _boneco(1300.0)
	_usar(0)
	_conferir(_perto(_perdida(caminho), 90.0) and _perdida(costas) == 0.0 and _perdida(fora) == 0.0, "investida: %.1f, %.1f, %.1f" % [_perdida(caminho), _perdida(costas), _perdida(fora)])
	_conferir(_perto(heroi.position.x, 1120.0 - heroi.meia_largura - caminho.meia_largura, 1.0) and _perto(caminho.position.x, 1180.0, 1.0), "avançou até %.0f, empurrou até %.0f" % [heroi.position.x, caminho.position.x])
	_anotar("Investida: parou ao encostar, tirou 90 (150%% de 60) e empurrou 60 px" % [])
	_pronto(heroi)
	heroi.position.x = 1000.0
	caminho.position.x = 1150.0
	fora.position.x = 1260.0
	_usar(1)
	_conferir(caminho.efeitos.provocador == heroi and costas.efeitos.provocador == heroi and fora.efeitos.provocador == null, "provocação errada")
	heroi.defesa = 0.0
	heroi.vida = 1000.0
	heroi.receber_dano(100.0, INIMIGO)
	_conferir(_perto(heroi.vida, 940.0), "com a Muralha, 100 de dano tiraram %.1f" % (1000.0 - heroi.vida))
	_avancar(4.8)
	_conferir(heroi.efeitos.protecao == 0.0 and caminho.efeitos.provocador == null, "a Muralha passou de 5 s")
	_anotar("Muralha: 100 de dano viraram 60; provocou os 2 a até 180 px por 5 s")
	_pronto(heroi)
	var antes := _perdida(caminho)
	caminho.position.x = 1120.0
	fora.position.x = 1160.0
	_usar(2)
	_conferir(_perto(_perdida(caminho) - antes, 72.0) and _perto(_perdida(costas), 72.0) and _perdida(fora) == 0.0, "giro: %.1f, %.1f, %.1f" % [_perdida(caminho) - antes, _perdida(costas), _perdida(fora)])
	_anotar("Giro: 72 (120%%) nos dois lados, 0 a 160 px" % [])
	_pronto(heroi)
	var perto := _soldado(1250.0)
	var distante := _soldado(1700.0)
	_usar(3)
	_conferir(_perto(perto.defesa_atual(), 12.5, 0.01) and _perto(distante.defesa_atual(), 10.0, 0.01), "DEF com o Grito: %.2f e %.2f" % [perto.defesa_atual(), distante.defesa_atual()])
	_avancar(7.8)
	_conferir(_perto(perto.defesa_atual(), 10.0, 0.01), "o Grito não acabou em 8 s")
	_anotar("Grito: DEF do soldado de 10 para 12,5 por 8 s; longe, nada")


func _mago() -> void:
	var heroi := _arena(MAGO)
	var a := _boneco(1250.0)
	var b := _boneco(1330.0)
	var fora := _boneco(1450.0)
	_usar(0, 1.5)
	_conferir(_perto(_perdida(a), 172.8) and _perto(_perdida(b), 172.8) and _perdida(fora) == 0.0,
		"bola: %.1f, %.1f, fora %.1f" % [_perdida(a), _perdida(b), _perdida(fora)])
	_anotar("Bola de Fogo: %.1f no alvo e no vizinho, %.0f fora" % [_perdida(a), _perdida(fora)])
	_pronto(heroi)
	for alvo in [a, b, fora]:
		alvo.position.x += 600.0
	var andante := _inimigo(1300.0)
	andante.definir_vida(MUITA_VIDA)
	andante.defesa = 0.0
	andante.deteccao = 0.0
	_usar(1, 0.3)
	_conferir(_perto(_perdida(andante), 76.8), "nevasca: %.1f" % _perdida(andante))
	var x: float = andante.position.x
	_avancar(1.0)
	var lento: float = x - andante.position.x
	andante.position.x = 1800.0
	_avancar(3.0)
	x = andante.position.x
	_avancar(1.0)
	var normal: float = x - andante.position.x
	_conferir(_perto(lento, 58.8, 1.0) and _perto(normal, 98.0, 1.7), "velocidade %.1f e %.1f" % [lento, normal])
	_anotar("Nevasca: 76,8 e inimigo de %.0f para %.0f px/s por 4 s" % [normal, lento])
	_pronto(heroi)
	_usar(2, 0.3)
	_conferir(_perto(heroi.efeitos.escudo, 192.0), "barreira: %.1f" % heroi.efeitos.escudo)
	_avancar(5.6)
	_conferir(heroi.efeitos.escudo > 0.0, "a barreira acabou antes de 6 s")
	_avancar(0.4)
	_conferir(heroi.efeitos.escudo == 0.0, "a barreira passou de 6 s")
	_pronto(heroi)
	andante.position.x = 5000.0
	a.position.x = 1300.0
	b.position.x = 1530.0
	fora.position.x = 1580.0
	var antes := [_perdida(a), _perdida(b), _perdida(fora)]
	_usar(3, 0.8)
	_conferir(_perto(_perdida(a) - antes[0], 384.0) and _perto(_perdida(b) - antes[1], 384.0) and _perdida(fora) == antes[2], "meteoro: %.1f, %.1f, %.1f" % [_perdida(a) - antes[0], _perdida(b) - antes[1], _perdida(fora) - antes[2]])
	_anotar("Barreira: 192 por 6 s; Meteoro: 384 em raio de 240 px")


func _arqueiro() -> void:
	var heroi := _arena(ARQUEIRO)
	var fila := [_boneco(1100.0), _boneco(1210.0), _boneco(1400.0)]
	var atras := _boneco(700.0)
	_usar(0, 1.2)
	for alvo in fila:
		_conferir(_perto(_perdida(alvo), 102.4), "perfurante: %.1f" % _perdida(alvo))
	_conferir(_perdida(atras) == 0.0, "acertou atrás")
	_anotar("Perfurante: 102,4 em cada um dos 3 da linha, 0 atrás")
	_pronto(heroi)
	_usar(1, 0.4)
	_conferir(_perto(_perdida(fila[0]), 102.4 + 38.4), "1ª onda: %.1f" % _perdida(fila[0]))
	_avancar(1.5)
	_conferir(_perto(_perdida(fila[0]), 102.4 + 115.2) and _perto(_perdida(fila[1]), 102.4 + 115.2) and _perto(_perdida(fila[2]), 102.4),
		"chuva: %.1f, %.1f, %.1f" % [_perdida(fila[0]), _perdida(fila[1]), _perdida(fila[2])])
	_anotar("Chuva: 3 ondas de 38,4 em 1,5 s nos 2 da área, 0 no de fora")
	_pronto(heroi)
	var antes := [_perdida(fila[0]), _perdida(fila[1])]
	_usar(2)
	_conferir(_perto(heroi.position.x, 880.0, 1.0) and heroi.direcao == 1.0, "recuou até %.0f" % heroi.position.x)
	_conferir(_perto(_perdida(fila[0]) - antes[0], 64.0) and _perdida(fila[1]) == antes[1], "recuo: %.1f, %.1f" % [_perdida(fila[0]) - antes[0], _perdida(fila[1]) - antes[1]])
	_conferir(fila[0].efeitos.lentidao == 0.3, "sem lentidão")
	_avancar(1.7)
	_conferir(fila[0].efeitos.lentidao == 0.0, "a lentidão passou de 2 s")
	_pronto(heroi)
	antes = [_perdida(fila[0]), _perdida(fila[1])]
	_usar(3, 1.0)
	_conferir(_perto(_perdida(fila[0]) - antes[0], 384.0) and _perdida(fila[1]) == antes[1], "certeiro: %.1f, %.1f" % [_perdida(fila[0]) - antes[0], _perdida(fila[1]) - antes[1]])
	_anotar("Recuo: 120 px para trás, 64 de dano e 30%% de lentidão por 2 s; Tiro Certeiro: 384 só no primeiro" % [])


func _clerigo() -> void:
	var heroi := _arena(CLERIGO)
	var ferido := _imobilizar(_soldado(1100.0))
	var quase := _imobilizar(_soldado(900.0))
	var inimigo := _boneco(1150.0)
	ferido.definir_vida(1000.0)
	quase.definir_vida(1000.0)
	ferido.vida = 100.0
	quase.vida = 950.0
	inimigo.vida = 50000.0
	var morto := _soldado(1000.0)
	morto.receber_dano(1e9, INIMIGO)
	_usar(0, 0.4)
	_conferir(_perto(ferido.vida, 268.0) and quase.vida == 950.0, "cura: %.1f e %.1f" % [ferido.vida, quase.vida])
	heroi.vida = 10.0
	_pronto(heroi)
	_usar(0, 0.4)
	_conferir(_perto(heroi.vida, 178.0), "não se curou, sendo o mais ferido: %.1f" % heroi.vida)
	_conferir(not morto.vivo and morto.vida == 0.0 and morto.curar(50.0) == 0.0, "reviveu")
	_anotar("Cura: 168 (350%% de 48) no mais ferido, ele incluído; morto não reviveu" % [])
	_pronto(heroi)
	_usar(1, 0.3)
	_conferir(_perto(heroi.efeitos.escudo, 96.0) and _perto(ferido.efeitos.escudo, 96.0), "sem escudo")
	ferido.receber_dano(80.0, INIMIGO)
	_conferir(_perto(ferido.vida, 268.0) and _perto(ferido.efeitos.escudo, 16.0), "o escudo não absorveu")
	ferido.receber_dano(50.0, INIMIGO)
	_conferir(_perto(ferido.vida, 234.0) and ferido.efeitos.escudo == 0.0, "sobra errada: %.1f" % ferido.vida)
	_avancar(6.0)
	_conferir(heroi.efeitos.escudo == 0.0, "o escudo não expirou")
	_anotar("Escudo: 96; 130 de dano tiraram 34 de vida; expirou em 6 s")
	_pronto(heroi)
	_usar(2, 0.4)
	_conferir(_perto(50000.0 - inimigo.vida, 81.6), "julgamento: %.1f" % (50000.0 - inimigo.vida))
	_pronto(heroi)
	quase.vida = 950.0
	_usar(3, 0.4)
	_conferir(_perto(ferido.vida, 378.0) and quase.vida == 1000.0, "bênção: %.1f e %.1f" % [ferido.vida, quase.vida])
	_conferir(inimigo.vida < 50000.0, "curou o inimigo")
	_anotar("Julgamento: 81,6; Bênção: 144 em todos, sem passar do máximo")


func _recarga() -> void:
	var heroi := _arena(GUERREIRO)
	var alvo := _boneco(1080.0)
	alvo.dados = alvo.dados.duplicate()
	alvo.dados.imune_a_empurrao = true
	_usar(2)
	_conferir(batalha.usar_habilidade(2) == Habilidade.RECARGA, "aceitou em recarga")
	_conferir(batalha.usar_habilidade(1) == Habilidade.OK, "a recarga de uma bloqueou a outra")
	_conferir(batalha.usar_habilidade(4) == Habilidade.INDISPONIVEL, "aceitou habilidade inexistente")
	_avancar(8.0)
	tela.get_node("Hud")._atualizar_recargas()
	var texto: String = _hud("Base/Acoes/Habilidade3").text
	_conferir(_hud("Base/Acoes/Habilidade3").disabled and "1.4 s" in texto, "HUD: " + texto)
	_conferir(batalha.usar_habilidade(2) == Habilidade.RECARGA and _perto(_perdida(alvo), 72.0), "usou antes da hora")
	_avancar(1.5)
	_conferir(heroi.habilidades.pronta(2), "não recarregou em 10 s")
	_usar(2)
	_anotar("recarga de 10 s: bloqueada aos 8,6 s, liberada aos 10,1 s; as outras seguem livres")
	# Pedido feito no meio de um ataque comum não se perde.
	_pronto(heroi)
	var antes := _perdida(alvo)
	Input.action_press("heroi_atacar")
	_avancar(0.05)
	Input.action_release("heroi_atacar")
	_usar(2, 1.0)
	_conferir(_perdida(alvo) > antes + 72.0, "o pedido durante o ataque se perdeu")
	# Duas teclas no mesmo instante: as duas saem, uma após a outra.
	_pronto(heroi)
	batalha.usar_habilidade(1)
	batalha.usar_habilidade(2)
	_avancar(1.0)
	_conferir(not heroi.habilidades.pronta(1) and not heroi.habilidades.pronta(2), "um dos dois pedidos se perdeu")


func _quatro_habilidades() -> void:
	var maior_fim := 0.0
	for classe in CLASSES:
		var heroi := _arena(classe)
		_conferir(heroi.habilidades.lista.size() == 4 and heroi.habilidades.lista[3].ultimate, classe.nome + ": lista errada")
		var acoes: Node = _hud("Base/Acoes")
		var teclas := [KEY_Q, KEY_E, KEY_X, KEY_C]
		for i in 4:
			_pronto(heroi)
			heroi.position.x = 1000.0
			heroi.vida = heroi.vida_maxima * 0.5
			var _alvo := _boneco(1100.0)
			_conferir(classe.habilidades[i].nome in acoes.get_node("Habilidade%d" % (i + 1)).text, "botão %d" % (i + 1))
			tela._unhandled_input(_tecla(teclas[i]))
			_avancar(1.0)
			_conferir(heroi.habilidades.usos[i] == 1, "%s: a tecla %d não usou %s" % [classe.nome, i + 1, classe.habilidades[i].nome])
		yield(self, "idle_frame")
		yield(self, "idle_frame")
		maior_fim = max(maior_fim, acoes.rect_position.x + acoes.rect_size.x)
		_conferir(acoes.rect_position.x + acoes.rect_size.x <= 1366.0, classe.nome + ": botões passam da tela")
		yield(_fechar(), "completed")
	_anotar("Q, E, X e C usaram as 16 habilidades; botões terminam em x=%.0f" % maior_fim)


func _projeteis() -> void:
	var heroi := _arena(ARQUEIRO)
	var aliado := _imobilizar(_soldado(1080.0))
	var alvo := _boneco(1250.0)
	var heroi_vida: float = heroi.vida
	Input.action_press("heroi_atacar")
	_avancar(3.0)
	Input.action_release("heroi_atacar")
	_usar(0, 1.0)
	_conferir(_perdida(aliado) == 0.0 and heroi.vida == heroi_vida, "feriu aliado")
	_conferir(_perdida(alvo) > 200.0, "não acertou o alvo atrás do aliado")
	_conferir(batalha.projeteis.quantidade_ativa() == 0, "sobrou projétil")
	_anotar("tiros passaram pelo aliado (perdeu 0) e tiraram %.0f do inimigo" % _perdida(alvo))
	# Fora do campo.
	heroi.position.x = heroi.limite_direito
	batalha.registro.fortalezas[INIMIGO].position.x = 200.0
	alvo.position.x = heroi.limite_direito + 300.0 # fora do campo, só para haver quem mirar
	_pronto(heroi)
	_usar(0, 0.25)
	_conferir(batalha.projeteis.quantidade_ativa() == 1, "não disparou")
	_avancar(0.3)
	_conferir(batalha.projeteis.quantidade_ativa() == 0, "não sumiu ao sair do campo")
	yield(_fechar(), "completed")
	# Limite: com 1 projétil, o segundo tiro espera em vez de se perder.
	_abrir({"inimigos": [], "limite_projeteis": 1}, ARQUEIRO)
	batalha.heroi.position.x = 1000.0
	batalha.heroi.virar(1.0)
	alvo = _boneco(1300.0)
	var nos: int = batalha.projeteis.get_child_count()
	Input.action_press("heroi_atacar")
	_avancar(3.0)
	Input.action_release("heroi_atacar")
	_avancar(1.0)
	_conferir(nos == 1 and batalha.projeteis.get_child_count() == 1 and _perdida(alvo) >= 64.0 * 3, "limite: %d nós, dano %.0f" % [nos, _perdida(alvo)])
	# Fim da batalha com projétil no ar.
	Input.action_press("heroi_atacar")
	_avancar(0.25)
	_conferir(batalha.projeteis.quantidade_ativa() == 1, "sem projétil no ar")
	batalha.registro.fortalezas[INIMIGO].receber_dano(1e9, JOGADOR)
	var antes := _perdida(alvo)
	_avancar(2.0)
	_conferir(batalha.projeteis.quantidade_ativa() == 0 and _perdida(alvo) == antes, "projétil agiu após o fim")
	_anotar("somem ao sair do campo e no fim; com limite 1, só 1 nó e nenhum tiro perdido")


func _efeitos() -> void:
	var heroi := _arena(GUERREIRO)
	var minha: Reference = heroi.origem()
	var inimiga: Reference = _boneco(1500.0).origem()
	var grito: Resource = GUERREIRO.habilidades[3].efeitos[0]
	for _i in 10:
		heroi.aplicar_efeito(grito, minha)
	_conferir(_perto(heroi.defesa_atual(), 75.0, 0.01), "acumulou: DEF %.2f" % heroi.defesa_atual())
	_avancar(5.0)
	heroi.aplicar_efeito(grito, minha)
	_avancar(5.0)
	_conferir(heroi.efeitos.bonus_defesa == 0.25, "usar de novo não renovou a duração")
	_avancar(3.1)
	_conferir(heroi.efeitos.bonus_defesa == 0.0, "não expirou")
	# Lentidões diferentes: vale a mais forte; quando ela acaba, sobra a outra.
	var forte: Resource = MAGO.habilidades[1].efeitos[1]
	var fraca: Resource = ARQUEIRO.habilidades[2].efeitos[1].duplicate()
	fraca.duracao = 6.0
	heroi.aplicar_efeito(fraca, inimiga)
	heroi.aplicar_efeito(forte, inimiga)
	heroi.aplicar_efeito(fraca, inimiga)
	_conferir(heroi.efeitos.lentidao == 0.4, "lentidão: %.2f" % heroi.efeitos.lentidao)
	_avancar(4.1)
	_conferir(heroi.efeitos.lentidao == 0.3, "a fraca não ficou: %.2f" % heroi.efeitos.lentidao)
	_avancar(2.1)
	_conferir(heroi.efeitos.lentidao == 0.0, "a lentidão não acabou")
	_anotar("10 Gritos seguidos = +25%, renovado ao repetir; 40% e 30% juntos = 40%, depois 30%")
	_conferir(not heroi.aplicar_efeito(forte, minha) and not heroi.aplicar_efeito(grito, inimiga), "efeito do lado errado")
	var escudo: Resource = CLERIGO.habilidades[1].efeitos[0]
	heroi.aplicar_efeito(escudo, minha)
	heroi.aplicar_efeito(escudo, minha)
	_conferir(_perto(heroi.efeitos.escudo, 120.0), "escudo acumulou: %.1f" % heroi.efeitos.escudo)
	heroi.aplicar_efeito(grito, minha)
	var efeitos: Reference = heroi.efeitos
	heroi.receber_dano(1e9, INIMIGO)
	_conferir(efeitos.escudo == 0.0 and efeitos.bonus_defesa == 0.0 and efeitos.lentidao == 0.0, "sobraram após a morte")
	_conferir(not heroi.aplicar_efeito(grito, minha), "morto recebeu efeito")
	tela.reiniciar()
	_adotar()
	_conferir(batalha.heroi.efeitos.bonus_defesa == 0.0 and batalha.heroi.habilidades.mana == 100.0 and batalha.heroi.habilidades.carga == 0.0, "sobreviveu ao reinício")
	_anotar("limpos na morte e no reinício")


func _fortaleza() -> void:
	var heroi := _arena(CLERIGO)
	var minha: Node2D = batalha.registro.fortalezas[JOGADOR]
	var inimiga: Node2D = batalha.registro.fortalezas[INIMIGO]
	minha.receber_dano(500.0, INIMIGO)
	heroi.position.x = minha.position.x + 60.0
	heroi.vida = 100.0
	_usar(0)
	_usar(1)
	for classe in CLASSES:
		for habilidade in classe.habilidades:
			for efeito in habilidade.efeitos + habilidade.efeitos_proprios:
				if efeito.tipo != 0:
					_conferir(not minha.aplicar_efeito(efeito, heroi.origem()) and not inimiga.aplicar_efeito(efeito, heroi.origem()), "aceitou " + habilidade.nome)
	_conferir(minha.vida == 2500.0 and inimiga.vida == 2000.0, "vida mudou: %.0f e %.0f" % [minha.vida, inimiga.vida])
	_anotar("cura, escudo, DEF, lentidão, provocação e empurrão recusados; vida ficou em %.0f" % minha.vida)
	yield(_fechar(), "completed")
	heroi = _arena(MAGO, 1900.0)
	_usar(0, 1.5)
	_conferir(_perto(batalha.registro.fortalezas[INIMIGO].vida, 2000.0 - 172.8), "bola de fogo não feriu a fortaleza")
	_conferir(heroi.vivo, "herói")
	_anotar("bola de fogo tirou 172,8 da fortaleza inimiga, que não tem DEF")


func _pocoes() -> void:
	var heroi := _arena(GUERREIRO)
	batalha.economia.renda = 0.0
	_conferir(batalha.usar_pocao(0) == Pocao.SEM_EFEITO and batalha.usar_pocao(1) == Pocao.SEM_EFEITO and batalha.economia.ouro == 150, "gastou com as barras cheias")
	heroi.vida = 100.0
	tela._unhandled_input(_tecla(KEY_F))
	_conferir(_perto(heroi.vida, 520.0) and batalha.economia.ouro == 90, "F: vida %.0f, ouro %d" % [heroi.vida, batalha.economia.ouro])
	_conferir(batalha.usar_pocao(0) == Pocao.RECARGA and _hud("Base/Acoes/Pocao1").disabled, "sem recarga")
	heroi.habilidades.mana = 30.0
	_hud("Base/Acoes/Pocao2").emit_signal("pressed")
	_conferir(_perto(heroi.habilidades.mana, 70.0) and batalha.economia.ouro == 50, "Mana %.0f, ouro %d" % [heroi.habilidades.mana, batalha.economia.ouro])
	_avancar(29.8)
	_conferir(batalha.usar_pocao(0) == Pocao.RECARGA, "a recarga acabou antes de 30 s")
	_avancar(0.3)
	_conferir(batalha.usar_pocao(0) == Pocao.SEM_OURO and batalha.economia.ouro == 50, "usou sem ouro")
	batalha.economia.ganhar(1000, "teste")
	heroi.vida = 1100.0
	_conferir(batalha.usar_pocao(0) == Pocao.OK and heroi.vida == 1200.0, "passou do máximo")
	_avancar(31.0)
	heroi.vida = 100.0
	_conferir(batalha.usar_pocao(0) == Pocao.ESGOTADA and heroi.vida == 100.0, "terceiro uso")
	tela.get_node("Hud")._atualizar_recargas()
	_conferir("Esgotada" in _hud("Base/Acoes/Pocao1").text, _hud("Base/Acoes/Pocao1").text)
	_anotar("Vida: 100 para 520 (35%) por 60; Mana: 30 para 70 por 40; recarga de 30 s, 2 usos, sem ouro bloqueia")
	batalha.registro.fortalezas[INIMIGO].receber_dano(1e9, JOGADOR)
	_conferir(batalha.usar_pocao(1) == Pocao.ENCERRADA and batalha.usar_habilidade(0) == Habilidade.ENCERRADA, "usou após o fim")


func _herois_aliados() -> void:
	_abrir({"inimigos": [], "ouro_inicial": 1000, "maximo_herois_aliados": 2}, MAGO)
	batalha.economia.renda = 0.0
	var recrutamento: Reference = batalha.recrutamento
	_conferir(recrutamento.herois == [GUERREIRO, ARQUEIRO, CLERIGO], "lista de aliados errada")
	_conferir(batalha.recrutar_heroi(0) == Resposta.OK and batalha.economia.ouro == 750, "ouro: %d" % batalha.economia.ouro)
	var aliado: Node2D = batalha.registro.unidades[JOGADOR].back()
	_conferir(aliado.dados == GUERREIRO and aliado.vida == 1200.0 and _perto(aliado.velocidade, 84.0), "aliado com %.0f de vida, %.0f px/s" % [aliado.vida, aliado.velocidade])
	_conferir(batalha.recrutar_heroi(0) == Resposta.EM_CAMPO, "dois iguais em campo")
	tela._unhandled_input(_tecla(KEY_6))
	_conferir(batalha.registro.total() == 3 and batalha.economia.ouro == 500, "a tecla 6 não recrutou")
	_conferir(batalha.recrutar_heroi(2) == Resposta.LIMITE_HEROIS and batalha.economia.ouro == 500, "passou do limite de heróis")
	aliado.receber_dano(1e9, INIMIGO)
	_conferir(batalha.recrutar_heroi(0) == Resposta.ESPERA, "voltou sem espera")
	tela.get_node("Hud")._atualizar_recargas()
	_conferir("Volta em 30 s" in _hud("Tropas/Heroi1").text, _hud("Tropas/Heroi1").text)
	_avancar(29.0)
	_conferir(batalha.recrutar_heroi(0) == Resposta.ESPERA, "voltou cedo")
	_avancar(1.2)
	_conferir(batalha.recrutar_heroi(0) == Resposta.OK and batalha.economia.ouro == 250, "não voltou pagando: %d" % batalha.economia.ouro)
	_conferir(batalha.registro.unidades[JOGADOR].back().vida == 1200.0, "não voltou com a vida cheia")
	_anotar("250 de ouro cada; espera de 30 s; volta com vida cheia e cobra outra vez (1000 para %d em 3 compras)" % batalha.economia.ouro)
	yield(_fechar(), "completed")
	_abrir({"inimigos": [], "ouro_inicial": 249, "limite_unidades": 2}, MAGO)
	_conferir(batalha.recrutar_heroi(0) == Resposta.SEM_OURO, "recrutou sem ouro")
	batalha.economia.ganhar(1000, "teste")
	batalha.recrutar(0)
	_conferir(batalha.recrutar_heroi(0) == Resposta.LIMITE, "passou do limite de unidades")
	_anotar("bloqueado com 249 de ouro e no limite de unidades")


func _ia_herois() -> void:
	for classe in CLASSES:
		_abrir({"inimigos": [], "ouro_inicial": 1000}, MAGO if classe != MAGO else GUERREIRO)
		batalha.heroi.position.x = 200.0
		batalha.recrutar_heroi(batalha.recrutamento.herois.find(classe))
		var aliado: Node2D = batalha.registro.unidades[JOGADOR].back()
		aliado.position.x = 1000.0
		aliado.definir_vida(MUITA_VIDA)
		aliado.habilidades.carga = 100.0
		var amigos := [_imobilizar(_soldado(960.0)), _imobilizar(_soldado(940.0))]
		_avancar(1.0)
		_conferir(aliado.habilidades.usos == [0, 0, 0, 0], "%s gastou habilidade à toa: %s" % [classe.nome, aliado.habilidades.usos])
		_conferir(aliado.position.x > 1050.0, classe.nome + " não avançou")
		aliado.vida *= 0.5
		for amigo in amigos:
			amigo.position.x = aliado.position.x - 40.0
			amigo.vida = amigo.vida_maxima * 0.3
		for i in 4:
			_boneco(aliado.position.x + 100.0 + i * 20.0).ataque = 1.0
		_avancar(25.0)
		for i in 4:
			_conferir(aliado.habilidades.usos[i] > 0, "%s não usou %s" % [classe.nome, classe.habilidades[i].nome])
		_anotar("%s: %s" % [classe.nome, aliado.habilidades.usos])
		yield(_fechar(), "completed")


func _recuo() -> void:
	for classe in [MAGO, ARQUEIRO, CLERIGO]:
		_abrir({"inimigos": [], "ouro_inicial": 1000}, GUERREIRO)
		batalha.heroi.position.x = 200.0
		batalha.recrutar_heroi(batalha.recrutamento.herois.find(classe))
		var aliado: Node2D = batalha.registro.unidades[JOGADOR].back()
		aliado.position.x = 1200.0
		aliado.habilidades.mana = 0.0 # sem o Recuo, que afastaria mais
		aliado.dados = aliado.dados.duplicate()
		aliado.dados.regeneracao_mana = 0.0
		aliado.habilidades._dados = aliado.dados
		var alvo := _boneco(1260.0)
		_avancar(4.0)
		var distancia: float = aliado.distancia_ate(alvo)
		_conferir(distancia >= aliado.distancia_segura - 5.0 and distancia <= aliado.alcance, "%s ficou a %.0f" % [classe.nome, distancia])
		_conferir(_perdida(alvo) > 0.0, classe.nome + " não atacou")
		_anotar("%s: de 12 para %.0f px" % [classe.nome, distancia])
		yield(_fechar(), "completed")


func _mortes() -> void:
	_abrir({"inimigos": [], "ouro_inicial": 1000}, GUERREIRO)
	for i in 3:
		batalha.recrutar_heroi(i)
	for aliado in batalha.registro.unidades[JOGADOR].duplicate():
		if aliado != batalha.heroi:
			aliado.receber_dano(1e9, INIMIGO)
	_avancar(2.0)
	_conferir(batalha.resultado == null and batalha.registro.total() == 1, "a morte dos aliados encerrou")
	batalha.heroi.receber_dano(1e9, INIMIGO)
	_conferir(batalha.resultado != null and batalha.resultado.motivo == Resultado.HEROI_MORTO, "a morte do jogador não encerrou")
	_anotar("3 aliados mortos: batalha continuou; herói do jogador morto: derrota")
	yield(self, "idle_frame")


func _escolha() -> void:
	tela = TELA.instance()
	tela.estagio = ESTAGIO.duplicate()
	root.add_child(tela)
	var escolha: Node = tela.get_node("EscolhaDeClasse")
	_conferir(escolha.visible and tela.batalha == null and not tela.get_node("Hud").visible, "não abriu na escolha")
	var cartoes: Node = escolha.get_node("Painel/Cartoes")
	_conferir(cartoes.get_child_count() == 4, "cartões: %d" % cartoes.get_child_count())
	for i in 4:
		_conferir(cartoes.get_child(i).get_node("Nome").text == CLASSES[i].nome \
			and CLASSES[i].habilidades[1].nome in cartoes.get_child(i).get_node("Habilidades").text, "cartão %d" % i)
	cartoes.get_child(1).get_node("Escolher").emit_signal("pressed")
	_conferir(tela.batalha != null and tela.batalha.heroi.dados == MAGO and not escolha.visible, "o botão não escolheu o Mago")
	_adotar()
	batalha.heroi.receber_dano(1e9, INIMIGO)
	tela._unhandled_input(_tecla(KEY_R))
	_adotar()
	_conferir(batalha.heroi.dados == MAGO, "reiniciar mudou a classe")
	batalha.heroi.receber_dano(1e9, INIMIGO)
	_hud("Fim/TrocarClasse").emit_signal("pressed")
	_conferir(escolha.visible and tela.batalha == null, "não voltou à escolha")
	escolha._unhandled_input(_tecla(KEY_4))
	_adotar()
	_conferir(batalha.heroi.dados == CLERIGO and batalha.registro.total() == 1, "a tecla 4 não escolheu o Clérigo")
	_anotar("4 cartões; Mago pelo botão, mantido ao reiniciar; Clérigo pela tecla 4 após trocar")
	yield(self, "idle_frame")


func _reinicios() -> void:
	_abrir({"ouro_inicial": 2000}, ARQUEIRO)
	yield(_esperar_quadros(), "completed")
	var nos := _contar(tela)
	var globais = Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
	for i in 5:
		for h in 3:
			batalha.recrutar_heroi(h)
		batalha.recrutar(1)
		batalha.usar_pocao(1)
		_avancar(14.0)
		batalha.usar_habilidade(0)
		Input.action_press("heroi_atacar")
		_avancar(0.3)
		Input.action_release("heroi_atacar")
		batalha.registro.fortalezas[INIMIGO].receber_dano(1e9, JOGADOR)
		tela.reiniciar()
		_adotar()
		yield(_esperar_quadros(), "completed")
		_conferir(batalha.economia.ouro == 2000 and batalha.registro.total() == 1, "estado antigo na rodada %d" % i)
		_conferir(batalha.pocoes.quantidades == [2, 2] and batalha.projeteis.quantidade_ativa() == 0, "poções ou projéteis antigos")
		_conferir(batalha.recrutamento.verificar_heroi(0) == Resposta.OK, "herói aliado preso")
		_conferir(tela.get_node("Hud").get_signal_connection_list("habilidade_pedida").size() == 1, "sinais duplicados")
	_conferir(_contar(tela) == nos and Performance.get_monitor(Performance.OBJECT_NODE_COUNT) == globais, "nós: %d para %d" % [nos, _contar(tela)])
	_anotar("%d nós antes e %d depois; ouro, poções, heróis e projéteis zerados" % [nos, _contar(tela)])


func _unidades_novas() -> void:
	var _heroi := _arena(GUERREIRO, 200.0)
	batalha.economia.renda = 0.0
	batalha.economia.ganhar(1000, "teste")
	tela._unhandled_input(_tecla(KEY_3))
	var atirador: Node2D = batalha.registro.unidades[JOGADOR].back()
	_conferir(atirador.dados.nome == "Projéteis" and batalha.economia.ouro == 1100, "a tecla 3 não recrutou projéteis")
	atirador.position.x = 1000.0
	var alvo := _boneco(1400.0)
	_avancar(6.0)
	var distancia: float = atirador.distancia_ate(alvo)
	_conferir(distancia > 100.0 and distancia <= atirador.alcance and _perdida(alvo) > 0.0, "atirador a %.0f, dano %.0f" % [distancia, _perdida(alvo)])
	_anotar("atirador lutou a %.0f px e tirou %.0f" % [distancia, _perdida(alvo)])
	var bruto := _colocar(RESISTENTE, INIMIGO, 1900.0)
	var x: float = bruto.position.x
	_avancar(1.0)
	_conferir(bruto.vida == 380.0 and abs(x - bruto.position.x - 56.0) < 1.0, "resistente: %.0f de vida, %.0f px/s" % [bruto.vida, x - bruto.position.x])
	var ouro: int = batalha.economia.ouro
	bruto.receber_dano(1e9, JOGADOR)
	_conferir(batalha.economia.ouro == ouro + 32, "recompensa")
	_anotar("infantaria pesada: 380 de vida, %.0f px/s, rende 32 (40%% de 80)" % (x - bruto.position.x))
	yield(_fechar(), "completed")
	_abrir({"vida_fortaleza_jogador": 1e9, "morte_do_heroi_derrota": false}, GUERREIRO)
	var tipos := {}
	var compradas := 0
	while compradas < 7:
		var seguinte: String = batalha.comandante.proxima().nome
		_avancar(0.5)
		if batalha.comandante.compradas > compradas:
			compradas += 1
			tipos[seguinte] = tipos.get(seguinte, 0) + 1
	_conferir(tipos.size() == 4, "compras sem mistura: %s" % tipos)
	_anotar("sete compras com 5 de ouro por segundo: %s" % tipos)


func _teclas() -> void:
	var esperadas := {"recrutar_tropa_1": KEY_1, "recrutar_tropa_2": KEY_2, "recrutar_tropa_3": KEY_3, "recrutar_tropa_4": KEY_4,
		"recrutar_heroi_1": KEY_5, "recrutar_heroi_2": KEY_6, "recrutar_heroi_3": KEY_7, "recrutar_heroi_4": KEY_8, "habilidade_1": KEY_Q, "habilidade_2": KEY_E,
		"habilidade_3": KEY_X, "habilidade_4": KEY_C, "pocao_1": KEY_F, "pocao_2": KEY_G, "trocar_classe": KEY_T,
		"reiniciar_batalha": KEY_R, "heroi_atacar": KEY_SPACE, "tela_cheia": KEY_F11}
	for acao in esperadas:
		_conferir(InputMap.has_action(acao) and _tecla(esperadas[acao]).is_action_pressed(acao), acao)
	_arena(GUERREIRO)
	for botao in _hud("Tropas").get_children() + _hud("Base/Acoes").get_children():
		_conferir(botao.focus_mode == Control.FOCUS_NONE, botao.name + " captura a barra de espaço")
	_anotar("%d ações conferidas; nenhum botão captura a barra de espaço" % esperadas.size())
	yield(self, "idle_frame")


func _multidao_mista():
	return _multidao(true)
