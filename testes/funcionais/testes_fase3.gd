extends "res://testes/funcionais/testes_batalha.gd"
# Testes da Fase 3: classes, habilidades, efeitos, projéteis, poções, heróis
# aliados e escolha de classe. Valores esperados vêm dos arquivos de dados.

const GUERREIRO := preload("res://dados/classes/guerreiro.tres")
const MAGO := preload("res://dados/classes/mago.tres")
const ARQUEIRO := preload("res://dados/classes/arqueiro.tres")
const SACERDOTE := preload("res://dados/classes/sacerdote.tres")
const CLASSES := [GUERREIRO, MAGO, ARQUEIRO, SACERDOTE]
const RESISTENTE := preload("res://dados/unidades/inimigo_resistente.tres")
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
		["23", "Habilidades do Sacerdote", "_sacerdote"],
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
		["36", "Atirador, inimigo resistente e ondas", "_unidades_novas"],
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
	unidade.dados = unidade.dados.duplicate()
	unidade.dados.velocidade = 0.0
	unidade.dados.dano = 0.0
	unidade.dados.alcance_deteccao = 0.0
	unidade.definir_vida(MUITA_VIDA)
	return unidade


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
		_conferir(abs(andou - classe.velocidade) < 1.0, "%s andou %.1f" % [classe.nome, andou])
		var alvo := _boneco(heroi.position.x + classe.alcance + 30.0)
		Input.action_press("heroi_atacar")
		_avancar(5.0)
		Input.action_release("heroi_atacar")
		_avancar(1.0)
		var golpes: float = _perdida(alvo) / classe.dano
		_conferir(abs(golpes - 5.0 / classe.intervalo_ataque) <= 1.0 and golpes == round(golpes), "%s: %.2f golpes em 5 s" % [classe.nome, golpes])
		var longe := _boneco(heroi.position.x + classe.alcance + 400.0)
		alvo.receber_dano(1e9, JOGADOR)
		Input.action_press("heroi_atacar")
		_avancar(2.0)
		Input.action_release("heroi_atacar")
		_conferir(_perdida(longe) == 0.0, classe.nome + " acertou fora do alcance")
		_anotar("%s: %.0f px/s, %.0f golpes de %.0f em 5 s" % [classe.nome, andou, golpes, classe.dano])
		yield(_fechar(), "completed")


func _guerreiro() -> void:
	var heroi := _arena(GUERREIRO)
	var frente := _boneco(1100.0)
	var costas := _boneco(900.0)
	var fora := _boneco(1200.0)
	_usar(0)
	_conferir(_perdida(frente) == 70.0 and _perdida(costas) == 70.0 and _perdida(fora) == 0.0,
		"giro: %.0f, %.0f e fora %.0f" % [_perdida(frente), _perdida(costas), _perdida(fora)])
	_anotar("giro tirou %.0f à frente, %.0f atrás e %.0f fora da área" % [_perdida(frente), _perdida(costas), _perdida(fora)])
	var perto := _imobilizar(_soldado(1100.0))
	var distante := _imobilizar(_soldado(1600.0))
	_usar(1)
	_conferir(heroi.efeitos.multiplicador_dano == 1.4 and perto.efeitos.multiplicador_dano == 1.4, "sem reforço")
	_conferir(distante.efeitos.multiplicador_dano == 1.0 and frente.efeitos.multiplicador_dano == 1.0, "reforçou quem não devia")
	var antes := _perdida(frente)
	Input.action_press("heroi_atacar")
	_avancar(0.3)
	Input.action_release("heroi_atacar")
	var golpe := _perdida(frente) - antes
	_conferir(abs(golpe - 34.0 * 1.4) < 0.1, "golpe reforçado: %.1f" % golpe)
	_avancar(6.0)
	_conferir(heroi.efeitos.multiplicador_dano == 1.0, "o reforço não acabou")
	_anotar("com o grito, golpe de 34 virou %.1f; acabou em 6 s" % golpe)


func _mago() -> void:
	var _heroi := _arena(MAGO)
	var a := _boneco(1250.0)
	var b := _boneco(1330.0)
	var fora := _boneco(1450.0)
	_usar(0, 1.5)
	_conferir(_perdida(a) == 90.0 and _perdida(b) == 90.0 and _perdida(fora) == 0.0,
		"bola: %.0f, %.0f, fora %.0f" % [_perdida(a), _perdida(b), _perdida(fora)])
	_anotar("bola de fogo tirou %.0f do alvo, %.0f do vizinho e %.0f fora da área" % [_perdida(a), _perdida(b), _perdida(fora)])
	var andante := _inimigo(1190.0)
	andante.definir_vida(MUITA_VIDA)
	andante.dados = andante.dados.duplicate()
	andante.dados.alcance_deteccao = 0.0
	_usar(1, 0.3)
	_conferir(_perdida(andante) == 20.0, "nova: %.0f" % _perdida(andante))
	andante.position.x = 1800.0
	var x: float = andante.position.x
	_avancar(1.0)
	var lento: float = x - andante.position.x
	_avancar(4.0)
	x = andante.position.x
	_avancar(1.0)
	var normal: float = x - andante.position.x
	_conferir(abs(lento - 30.0) < 1.0 and abs(normal - 60.0) < 1.0, "velocidade %.1f e %.1f" % [lento, normal])
	_anotar("nova gélida tirou 20; inimigo andou %.0f px/s lento e %.0f depois" % [lento, normal])


func _arqueiro() -> void:
	var _heroi := _arena(ARQUEIRO)
	var fila := [_boneco(1100.0), _boneco(1250.0), _boneco(1400.0)]
	var atras := _boneco(850.0)
	_usar(0, 1.2)
	for alvo in fila:
		_conferir(_perdida(alvo) == 75.0, "perfurante: %.0f" % _perdida(alvo))
	_conferir(_perdida(atras) == 0.0, "acertou atrás")
	_anotar("tiro perfurante: %.0f, %.0f, %.0f em linha e %.0f atrás" % [_perdida(fila[0]), _perdida(fila[1]), _perdida(fila[2]), _perdida(atras)])
	_usar(1)
	# Área de 130 em volta de x = 1260; 1100 fica a 160 menos o corpo de 22.
	_conferir(_perdida(fila[0]) == 75.0 and _perdida(fila[1]) == 135.0 and _perdida(fila[2]) == 135.0,
		"chuva: %.0f, %.0f, %.0f" % [_perdida(fila[0]), _perdida(fila[1]), _perdida(fila[2])])
	_anotar("chuva de flechas: +60 nos 2 da área e 0 no de fora")


func _sacerdote() -> void:
	var heroi := _arena(SACERDOTE)
	var ferido := _soldado(1100.0)
	var quase := _soldado(900.0)
	var inimigo := _boneco(1150.0)
	for u in [ferido, quase]:
		u.dados = u.dados.duplicate()
		u.dados.velocidade = 0.0
		u.dados.dano = 0.0
	ferido.definir_vida(500.0)
	ferido.vida = 100.0
	quase.vida = 100.0
	inimigo.vida = 50000.0
	var morto := _soldado(1000.0)
	morto.receber_dano(1e9, INIMIGO)
	_usar(0, 0.4)
	_conferir(ferido.vida == 280.0, "cura: %.0f" % ferido.vida)
	_conferir(quase.vida == quase.vida_maxima, "passou do máximo: %.0f" % quase.vida)
	_conferir(not morto.vivo and morto.vida == 0.0 and morto.curar(50.0) == 0.0, "reviveu")
	_conferir(inimigo.vida == 50000.0, "curou o inimigo")
	_anotar("cura: 100 para %.0f; soldado parou no máximo de %.0f; morto não reviveu" % [ferido.vida, quase.vida])
	_usar(1, 0.3)
	_conferir(heroi.efeitos.escudo == 120.0 and ferido.efeitos.escudo == 120.0, "sem escudo")
	ferido.receber_dano(100.0, INIMIGO)
	_conferir(ferido.vida == 280.0 and ferido.efeitos.escudo == 20.0, "o escudo não absorveu")
	ferido.receber_dano(50.0, INIMIGO)
	_conferir(ferido.vida == 250.0 and ferido.efeitos.escudo == 0.0, "sobra errada: %.0f" % ferido.vida)
	_avancar(8.2)
	_conferir(heroi.efeitos.escudo == 0.0, "o escudo não expirou")
	_anotar("escudo de 120: 150 de dano tiraram 30 de vida; expirou em 8 s")


func _recarga() -> void:
	var heroi := _arena(GUERREIRO)
	var alvo := _boneco(1080.0)
	_usar(0)
	_conferir(batalha.usar_habilidade(0) == Habilidade.RECARGA, "aceitou em recarga")
	_conferir(batalha.usar_habilidade(1) == Habilidade.OK, "a recarga de uma bloqueou a outra")
	_conferir(batalha.usar_habilidade(2) == Habilidade.INDISPONIVEL, "aceitou habilidade inexistente")
	_avancar(6.0)
	tela.get_node("Hud")._atualizar_recargas()
	var texto: String = _hud("Base/Acoes/Habilidade1").text
	_conferir(_hud("Base/Acoes/Habilidade1").disabled and "1.4 s" in texto, "HUD: " + texto)
	_conferir(batalha.usar_habilidade(0) == Habilidade.RECARGA and _perdida(alvo) == 70.0, "usou antes da hora")
	_avancar(1.5)
	_conferir(heroi.habilidades.pronta(0), "não recarregou em 8 s")
	_usar(0)
	_anotar("recarga de 8 s: bloqueada aos 6,6 s, liberada aos 8,1 s; as outras seguem livres")
	# Pedido feito no meio de um ataque comum não se perde.
	_avancar(9.0)
	var antes := _perdida(alvo)
	Input.action_press("heroi_atacar")
	_avancar(0.05)
	Input.action_release("heroi_atacar")
	_usar(0, 1.0)
	_conferir(_perdida(alvo) > antes + 70.0, "o pedido durante o ataque se perdeu")
	# Duas teclas no mesmo instante: as duas habilidades saem, uma após a outra.
	_avancar(17.0)
	batalha.usar_habilidade(0)
	batalha.usar_habilidade(1)
	_avancar(1.0)
	_conferir(not heroi.habilidades.pronta(0) and not heroi.habilidades.pronta(1), "um dos dois pedidos se perdeu")


func _quatro_habilidades() -> void:
	var classe: Resource = GUERREIRO.duplicate()
	classe.habilidades = GUERREIRO.habilidades + SACERDOTE.habilidades
	var heroi := _arena(classe)
	_conferir(heroi.habilidades.lista.size() == 4, "lista incompleta")
	var acoes: Node = _hud("Base/Acoes")
	_conferir(acoes.has_node("Habilidade4") and "[C]" in acoes.get_node("Habilidade4").text, "HUD sem a quarta")
	heroi.vida = 500.0
	tela._unhandled_input(_tecla(KEY_X))
	_avancar(0.6)
	_conferir(heroi.vida == 680.0, "a tecla X não curou: %.0f" % heroi.vida)
	tela._unhandled_input(_tecla(KEY_C))
	_avancar(0.6)
	_conferir(heroi.efeitos.escudo == 120.0, "a tecla C não protegeu")
	yield(self, "idle_frame")
	yield(self, "idle_frame")
	var fim: float = acoes.rect_position.x + acoes.rect_size.x
	_conferir(fim <= _hud("Base/Mensagem").rect_position.x, "botões passam do espaço: %.0f" % fim)
	_anotar("4 botões; X curou 180 e C deu escudo de 120; botões terminam em x=%.0f" % fim)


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
	_conferir(_perdida(alvo) > 100.0, "não acertou o alvo atrás do aliado")
	_conferir(batalha.projeteis.quantidade_ativa() == 0, "sobrou projétil")
	_anotar("tiros passaram pelo aliado (perdeu 0) e tiraram %.0f do inimigo" % _perdida(alvo))
	# Fora do campo.
	heroi.position.x = heroi.limite_direito
	batalha.registro.fortalezas[INIMIGO].position.x = 200.0
	heroi.habilidades._recargas[0] = 0.0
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
	_conferir(nos == 1 and batalha.projeteis.get_child_count() == 1 and _perdida(alvo) >= 24.0 * 5, "limite: %d nós, dano %.0f" % [nos, _perdida(alvo)])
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
	var grito: Resource = GUERREIRO.habilidades[1].efeitos[0]
	var furia: Resource = ESTAGIO.pocoes[1].efeitos[0]
	for _i in 10:
		heroi.aplicar_efeito(grito, JOGADOR)
	_conferir(heroi.efeitos.multiplicador_dano == 1.4, "acumulou: %.2f" % heroi.efeitos.multiplicador_dano)
	heroi.aplicar_efeito(furia, JOGADOR)
	_conferir(heroi.efeitos.multiplicador_dano == 1.6, "não ficou o mais forte")
	_avancar(9.9)
	_conferir(heroi.efeitos.multiplicador_dano == 1.6, "acabou cedo")
	_avancar(0.2)
	_conferir(heroi.efeitos.multiplicador_dano == 1.0, "não expirou")
	_anotar("10 gritos seguidos = 1,4; grito com fúria = 1,6; tudo voltou a 1,0 após 10 s")
	var gelo: Resource = MAGO.habilidades[1].efeitos[1]
	_conferir(not heroi.aplicar_efeito(gelo, JOGADOR) and heroi.aplicar_efeito(gelo, INIMIGO), "lentidão do lado errado")
	heroi.aplicar_efeito(furia, JOGADOR)
	heroi.aplicar_efeito(SACERDOTE.habilidades[1].efeitos[0], JOGADOR)
	var efeitos: Reference = heroi.efeitos
	heroi.receber_dano(1e9, INIMIGO)
	_conferir(efeitos.escudo == 0.0 and efeitos.multiplicador_dano == 1.0 and efeitos.multiplicador_velocidade == 1.0, "sobraram após a morte")
	_conferir(not heroi.aplicar_efeito(furia, JOGADOR), "morto recebeu efeito")
	tela.reiniciar()
	_adotar()
	_conferir(batalha.heroi.efeitos.multiplicador_dano == 1.0 and batalha.heroi.efeitos.escudo == 0.0 and batalha.heroi.habilidades.pronta(0), "sobreviveu ao reinício")
	_anotar("limpos na morte e no reinício")


func _fortaleza() -> void:
	var _heroi := _arena(SACERDOTE)
	var minha: Node2D = batalha.registro.fortalezas[JOGADOR]
	var inimiga: Node2D = batalha.registro.fortalezas[INIMIGO]
	minha.receber_dano(500.0, INIMIGO)
	batalha.heroi.position.x = minha.position.x + 60.0
	_usar(0)
	_usar(1)
	for efeito in [GUERREIRO.habilidades[1].efeitos[0], SACERDOTE.habilidades[0].efeitos[0], SACERDOTE.habilidades[1].efeitos[0]]:
		_conferir(not minha.aplicar_efeito(efeito, JOGADOR), "aceitou efeito %d" % efeito.tipo)
	_conferir(not inimiga.aplicar_efeito(MAGO.habilidades[1].efeitos[1], JOGADOR), "aceitou lentidão")
	_conferir(minha.vida == 1000.0, "vida mudou: %.0f" % minha.vida)
	_anotar("cura, escudo, reforço e lentidão recusados; vida ficou em %.0f" % minha.vida)
	yield(_fechar(), "completed")
	var heroi := _arena(MAGO, 1900.0)
	_usar(0, 1.5)
	_conferir(batalha.registro.fortalezas[INIMIGO].vida == ESTAGIO.vida_fortaleza_inimiga - 90.0, "bola de fogo não feriu a fortaleza")
	_conferir(heroi.vivo, "herói")
	_anotar("bola de fogo tirou 90 da fortaleza inimiga")


func _pocoes() -> void:
	var heroi := _arena(GUERREIRO)
	_conferir(batalha.usar_pocao(0) == Pocao.SEM_EFEITO and batalha.pocoes.quantidades[0] == 3, "gastou com vida cheia")
	heroi.vida = 100.0
	tela._unhandled_input(_tecla(KEY_F))
	_conferir(heroi.vida == 500.0 and batalha.pocoes.quantidades[0] == 2, "F: vida %.0f" % heroi.vida)
	heroi.vida = 1100.0
	batalha.usar_pocao(0)
	_conferir(heroi.vida == 1200.0, "passou do máximo")
	heroi.vida = 100.0
	batalha.usar_pocao(0)
	heroi.vida = 100.0
	_conferir(batalha.usar_pocao(0) == Pocao.SEM_POCAO and heroi.vida == 100.0, "usou sem ter")
	_conferir(_hud("Base/Acoes/Pocao1").disabled, "botão habilitado com zero")
	_hud("Base/Acoes/Pocao2").emit_signal("pressed")
	var alvo := _boneco(1080.0)
	Input.action_press("heroi_atacar")
	_avancar(0.3)
	Input.action_release("heroi_atacar")
	_conferir(abs(_perdida(alvo) - 34.0 * 1.6) < 0.1, "fúria: %.1f" % _perdida(alvo))
	_anotar("vida: 100 para 500, 3 usos e bloqueio com zero; fúria: golpe de 34 virou %.1f" % _perdida(alvo))
	_avancar(10.0)
	_conferir(heroi.efeitos.multiplicador_dano == 1.0, "a fúria não acabou")
	batalha.registro.fortalezas[INIMIGO].receber_dano(1e9, JOGADOR)
	_conferir(batalha.usar_pocao(1) == Pocao.ENCERRADA and batalha.usar_habilidade(0) == Habilidade.ENCERRADA, "usou após o fim")


func _herois_aliados() -> void:
	_abrir({"inimigos": [], "ouro_inicial": 1000, "maximo_herois_aliados": 2}, MAGO)
	var recrutamento: Reference = batalha.recrutamento
	_conferir(recrutamento.herois == [GUERREIRO, ARQUEIRO, SACERDOTE], "lista de aliados errada")
	_conferir(batalha.recrutar_heroi(0) == Resposta.OK and batalha.economia.ouro == 820, "ouro: %d" % batalha.economia.ouro)
	var aliado: Node2D = batalha.registro.unidades[JOGADOR].back()
	_conferir(aliado.dados == GUERREIRO and aliado.vida == 600.0, "aliado com %.0f de vida" % aliado.vida)
	_conferir(batalha.recrutar_heroi(0) == Resposta.EM_CAMPO, "dois iguais em campo")
	tela._unhandled_input(_tecla(KEY_4))
	_conferir(batalha.registro.total() == 3 and batalha.economia.ouro == 620, "a tecla 4 não recrutou")
	_conferir(batalha.recrutar_heroi(2) == Resposta.LIMITE_HEROIS and batalha.economia.ouro == 620, "passou do limite de heróis")
	aliado.receber_dano(1e9, INIMIGO)
	_conferir(batalha.recrutar_heroi(0) == Resposta.ESPERA, "voltou sem espera")
	tela.get_node("Hud")._atualizar_recargas()
	_conferir("Volta em 20 s" in _hud("Tropas/Heroi1").text, _hud("Tropas/Heroi1").text)
	_avancar(19.0)
	_conferir(batalha.recrutar_heroi(0) == Resposta.ESPERA, "voltou cedo")
	_avancar(1.2)
	_conferir(batalha.recrutar_heroi(0) == Resposta.OK and batalha.economia.ouro == 440, "não voltou pagando: %d" % batalha.economia.ouro)
	_anotar("1000 para 820 de ouro; repetido, limite e espera de 20 s bloqueiam; volta cobrando outra vez (%d)" % batalha.economia.ouro)
	yield(_fechar(), "completed")
	_abrir({"inimigos": [], "ouro_inicial": 179, "limite_unidades": 2}, MAGO)
	_conferir(batalha.recrutar_heroi(0) == Resposta.SEM_OURO, "recrutou sem ouro")
	batalha.economia.ganhar(1000, "teste")
	batalha.recrutar(0)
	_conferir(batalha.recrutar_heroi(0) == Resposta.LIMITE, "passou do limite de unidades")
	_anotar("bloqueado com 179 de ouro e no limite de unidades")


func _ia_herois() -> void:
	for classe in CLASSES:
		_abrir({"inimigos": [], "ouro_inicial": 1000}, MAGO if classe != MAGO else GUERREIRO)
		batalha.heroi.position.x = 200.0
		batalha.recrutar_heroi(batalha.recrutamento.herois.find(classe))
		var aliado: Node2D = batalha.registro.unidades[JOGADOR].back()
		aliado.position.x = 1000.0
		aliado.definir_vida(MUITA_VIDA)
		var amigo := _imobilizar(_soldado(960.0))
		_avancar(1.0)
		_conferir(aliado.habilidades.pronta(0) and aliado.habilidades.pronta(1), classe.nome + " gastou habilidade à toa")
		_conferir(aliado.position.x > 1050.0, classe.nome + " não avançou")
		amigo.position.x = aliado.position.x - 60.0
		amigo.vida = amigo.vida_maxima * 0.3
		for i in 3:
			_boneco(aliado.position.x + 150.0 + i * 40.0)
		_avancar(5.0)
		var usadas := 0
		for i in 2:
			if not aliado.habilidades.pronta(i):
				usadas += 1
		_conferir(usadas == 2, "%s usou %d de 2" % [classe.nome, usadas])
		_anotar("%s: %d de 2" % [classe.nome, usadas])
		yield(_fechar(), "completed")


func _recuo() -> void:
	for classe in [MAGO, ARQUEIRO, SACERDOTE]:
		_abrir({"inimigos": [], "ouro_inicial": 1000}, GUERREIRO)
		batalha.heroi.position.x = 200.0
		batalha.recrutar_heroi(batalha.recrutamento.herois.find(classe))
		var aliado: Node2D = batalha.registro.unidades[JOGADOR].back()
		aliado.position.x = 1200.0
		var alvo := _boneco(1260.0)
		_avancar(4.0)
		var distancia: float = aliado.distancia_ate(alvo)
		_conferir(distancia >= classe.distancia_segura - 5.0 and distancia <= classe.alcance, "%s ficou a %.0f" % [classe.nome, distancia])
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
	_conferir(batalha.heroi.dados == SACERDOTE and batalha.registro.total() == 1, "a tecla 4 não escolheu o Sacerdote")
	_anotar("4 cartões; Mago pelo botão, mantido ao reiniciar; Sacerdote pela tecla 4 após trocar")
	yield(self, "idle_frame")


func _reinicios() -> void:
	_abrir({"ouro_inicial": 1000}, ARQUEIRO)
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
		_conferir(batalha.economia.ouro == 1000 and batalha.registro.total() == 1, "estado antigo na rodada %d" % i)
		_conferir(batalha.pocoes.quantidades == [3, 2] and batalha.projeteis.quantidade_ativa() == 0, "poções ou projéteis antigos")
		_conferir(batalha.recrutamento.verificar_heroi(0) == Resposta.OK, "herói aliado preso")
		_conferir(tela.get_node("Hud").get_signal_connection_list("habilidade_pedida").size() == 1, "sinais duplicados")
	_conferir(_contar(tela) == nos and Performance.get_monitor(Performance.OBJECT_NODE_COUNT) == globais, "nós: %d para %d" % [nos, _contar(tela)])
	_anotar("%d nós antes e %d depois; ouro, poções, heróis e projéteis zerados" % [nos, _contar(tela)])


func _unidades_novas() -> void:
	var _heroi := _arena(GUERREIRO, 200.0)
	batalha.economia.ganhar(1000, "teste")
	tela._unhandled_input(_tecla(KEY_2))
	var atirador: Node2D = batalha.registro.unidades[JOGADOR].back()
	_conferir(atirador.dados.nome == "Atirador" and batalha.economia.ouro == 1080, "a tecla 2 não recrutou o atirador")
	atirador.position.x = 1000.0
	var alvo := _boneco(1400.0)
	_avancar(6.0)
	var distancia: float = atirador.distancia_ate(alvo)
	_conferir(distancia > 100.0 and distancia <= atirador.dados.alcance and _perdida(alvo) > 0.0, "atirador a %.0f, dano %.0f" % [distancia, _perdida(alvo)])
	_anotar("atirador lutou a %.0f px e tirou %.0f" % [distancia, _perdida(alvo)])
	var bruto := _colocar(RESISTENTE, INIMIGO, 1900.0)
	var x: float = bruto.position.x
	_avancar(1.0)
	_conferir(bruto.vida == 320.0 and abs(x - bruto.position.x - 36.0) < 1.0, "resistente: %.0f de vida, %.0f px/s" % [bruto.vida, x - bruto.position.x])
	var ouro: int = batalha.economia.ouro
	bruto.receber_dano(1e9, JOGADOR)
	_conferir(batalha.economia.ouro == ouro + 45, "recompensa")
	_anotar("resistente: 320 de vida, %.0f px/s, rende 45" % (x - bruto.position.x))
	yield(_fechar(), "completed")
	_abrir({"vida_fortaleza_jogador": 1e9, "morte_do_heroi_derrota": false}, GUERREIRO)
	_avancar(40.0)
	var tipos := {}
	for inimigo in batalha.registro.unidades[INIMIGO]:
		tipos[inimigo.dados.nome] = tipos.get(inimigo.dados.nome, 0) + 1
	_conferir(tipos.size() == 2, "ondas sem mistura: %s" % tipos)
	_anotar("ondas em 40 s: %s" % tipos)


func _teclas() -> void:
	var esperadas := {"recrutar_soldado": KEY_1, "recrutar_soldado_2": KEY_2, "recrutar_heroi_1": KEY_3,
		"recrutar_heroi_2": KEY_4, "recrutar_heroi_3": KEY_5, "habilidade_1": KEY_Q, "habilidade_2": KEY_E,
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
