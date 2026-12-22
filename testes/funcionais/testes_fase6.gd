extends "res://testes/funcionais/testes_fase3.gd"
# Testes da Fase 6: fórmula de dano, Mana, Ultimate, controle, economia dos
# dois lados, escala e nível. Os valores esperados foram calculados à mão a
# partir das tabelas de docs/estrutura-do-jogo.md.

const LEVE := preload("res://dados/unidades/inimigo_leve.tres")


func _testes() -> Array:
	return [
		["67", "Dano = ATK x multiplicador x K / (K + DEF)", "_formula"],
		["68", "Mana: gasto, regeneração, falta e reserva", "_mana"],
		["69", "Ultimate: carga em combate e zerar ao usar", "_ultimate"],
		["70", "Carga extra de cada classe", "_carga_extra"],
		["71", "Provocação e empurrão, com resistência de chefe", "_controle"],
		["72", "Sem alvo, a habilidade não é gasta", "_sem_alvo"],
		["73", "Ouro dos dois lados", "_ouro"],
		["74", "Escala e nível dos cinco estágios", "_escala"],
		["75", "Redução de recarga respeita o teto", "_teto"],
		["76", "Ondas da Chuva param com o fim da batalha", "_ondas"],
		["77", "Tabelas de Ph conferidas nos dados", "_tabelas"],
		["91", "Investida para no primeiro inimigo", "_investida"],
	]


func _formula() -> void:
	var heroi := _arena(GUERREIRO)
	var pesada := _imobilizar(_colocar(RESISTENTE, INIMIGO, 1060.0))
	pesada.defesa = 50.0
	Input.action_press("heroi_atacar")
	_avancar(0.3)
	Input.action_release("heroi_atacar")
	# 60 x 100 / 150 = 40: a Pesada reduz 33,3%.
	_conferir(_perto(_perdida(pesada), 40.0, 0.01), "Guerreiro na Pesada: %.2f" % _perdida(pesada))
	_conferir(_perto(heroi.origem().dano(1.0, 0.0), 60.0, 0.001), "sem DEF")
	yield(_fechar(), "completed")
	var mago := _arena(MAGO)
	# Ignora 40%: DEF 50 vale 30. 96 x 100 / 130 = 73,846.
	_conferir(_perto(mago.origem().dano(1.0, 50.0), 73.846, 0.001), "Mago: %.3f" % mago.origem().dano(1.0, 50.0))
	# K cresce 5% por nível do atacante; a DEF das tropas, também.
	var regras: Resource = load("res://dados/regras.tres")
	_conferir(_perto(regras.k(1), 100.0, 0.001) and _perto(regras.k(4), 115.0, 0.001) and _perto(regras.k(30), 245.0, 0.001), "K")
	_conferir(_perto(regras.defesa(50.0, 4), 57.5, 0.001), "DEF no nível 4")
	_anotar("Pesada nível 1 reduz 33,3%: 60 viram 40; Mago tira 73,8 dela, e não 64; K 100, 115 e 245 nos níveis 1, 4 e 30")


func _mana() -> void:
	var heroi := _arena(GUERREIRO)
	var _alvo := _boneco(1080.0)
	_conferir(heroi.habilidades.mana == 100.0, "não começou cheia")
	_usar(2, 0.0)
	_avancar(1.0 / 60.0)
	_conferir(_perto(heroi.habilidades.mana, 75.0, 0.1), "Giro deixou %.1f" % heroi.habilidades.mana)
	_avancar(5.0)
	_conferir(_perto(heroi.habilidades.mana, 85.0, 0.2), "em 5 s: %.1f" % heroi.habilidades.mana)
	_avancar(60.0)
	_conferir(heroi.habilidades.mana == 100.0, "passou do máximo")
	heroi.habilidades.mana = 29.0
	_conferir(batalha.usar_habilidade(1) == Habilidade.SEM_MANA, "Muralha custa 30 e saiu com 29")
	tela.get_node("Hud")._atualizar_recargas()
	_conferir("Falta Mana" in _hud("Base/Acoes/Habilidade2").text and _hud("Base/Acoes/Habilidade2").disabled, "o botão não explica")
	# Dois pedidos no mesmo instante não gastam a mesma Mana.
	heroi.habilidades.mana = 40.0
	_conferir(batalha.usar_habilidade(1) == Habilidade.OK and batalha.usar_habilidade(2) == Habilidade.SEM_MANA, "prometeu Mana que não tinha")
	_avancar(1.0)
	_conferir(heroi.habilidades.mana >= 10.0, "ficou com %.1f" % heroi.habilidades.mana)
	_anotar("Giro: 100 para 75; +2 por segundo; com 29 a Muralha (30) é recusada e o botão diz 'Falta Mana'")


func _ultimate() -> void:
	var heroi := _arena(GUERREIRO)
	heroi.dados = heroi.dados.duplicate()
	heroi.dados.carga_extra = 0.0
	heroi.habilidades._dados = heroi.dados
	_avancar(5.0)
	_conferir(heroi.habilidades.carga == 0.0, "carregou fora de combate")
	_conferir(batalha.usar_habilidade(3) == Habilidade.SEM_CARGA, "usou sem carga")
	heroi.receber_golpe(_inimigo(1900.0).origem(), 1.0)
	_avancar(2.0)
	_conferir(_perto(heroi.habilidades.carga, 4.0), "2 s de combate: %.2f" % heroi.habilidades.carga)
	batalha.registro.unidades[INIMIGO][0].receber_dano(1e9, JOGADOR)
	_avancar(5.0)
	_conferir(_perto(heroi.habilidades.carga, 6.0), "3 s após o último golpe devia parar: %.2f" % heroi.habilidades.carga)
	heroi.habilidades.carga = 100.0
	heroi.habilidades.mana = 0.0
	_usar(3, 0.4)
	_conferir(heroi.habilidades.usos[3] == 1 and heroi.habilidades.carga == 0.0 and heroi.habilidades.mana < 1.0, "carga %.1f, mana %.1f" % [heroi.habilidades.carga, heroi.habilidades.mana])
	_anotar("começa em 0; +2% por segundo até 3 s depois do último golpe; sai com 0 de Mana e zera a barra")


func _carga_extra() -> void:
	# Guerreiro: 0,5 por golpe recebido.
	var heroi := _arena(GUERREIRO)
	var golpe: Reference = _boneco(1900.0).origem()
	golpe.ataque = 1.0
	for _i in 10:
		heroi.receber_golpe(golpe, 1.0)
	_conferir(_perto(heroi.habilidades.carga, 5.0, 0.001), "Guerreiro: %.2f" % heroi.habilidades.carga)
	yield(_fechar(), "completed")
	# Mago: 1 por inimigo além do primeiro. O Meteoro não carrega a si mesmo.
	heroi = _arena(MAGO)
	for i in 4:
		_boneco(1300.0 + i * 10.0)
	_usar(1, 0.3)
	var tempo_em_combate: float = heroi.habilidades.carga - 3.0
	_conferir(tempo_em_combate >= 0.0 and tempo_em_combate < 0.5, "Mago com 4 na área: %.2f" % heroi.habilidades.carga)
	heroi.habilidades.carga = 100.0
	heroi.habilidades._tempo_em_combate = 0.0
	_usar(3, 0.36)
	_conferir(heroi.habilidades.usos[3] == 1 and heroi.habilidades.carga < 0.5, "o Meteoro carregou a si mesmo: %.2f" % heroi.habilidades.carga)
	yield(_fechar(), "completed")
	# Arqueiro: 3 por abate, também com o projétil já no ar.
	heroi = _arena(ARQUEIRO)
	for i in 2:
		_inimigo(1200.0 + i * 60.0).vida = 1.0
	_usar(0, 0.6)
	_conferir(batalha.registro.unidades[INIMIGO].empty(), "não abateu")
	_conferir(heroi.habilidades.carga >= 6.0 and heroi.habilidades.carga < 7.5, "Arqueiro com 2 abates: %.2f" % heroi.habilidades.carga)
	yield(_fechar(), "completed")
	# Clérigo: 5 por cura usada; o Escudo não conta.
	heroi = _arena(CLERIGO)
	heroi.vida = 100.0
	_usar(0)
	_usar(1)
	_conferir(_perto(heroi.habilidades.carga, 5.0, 0.001), "Clérigo: %.2f" % heroi.habilidades.carga)
	_anotar("10 golpes = 5%; 4 na Nevasca = 3%; 2 abates = 6%; 1 cura = 5%; a Ultimate não carrega a si mesma")


func _controle() -> void:
	var heroi := _arena(GUERREIRO)
	var perto := _soldado(1190.0)
	perto.definir_vida(MUITA_VIDA)
	perto.velocidade = 0.0
	var inimigo := _inimigo(1100.0)
	inimigo.definir_vida(MUITA_VIDA)
	inimigo.position.x = 1130.0
	_avancar(0.6)
	_conferir(inimigo.controle.alvo == perto, "devia preferir o soldado mais próximo")
	_usar(1, 0.6)
	_conferir(inimigo.controle.alvo == heroi, "a provocação não trocou o alvo")
	var antes: float = heroi.vida
	_avancar(3.0)
	_conferir(heroi.vida < antes, "o provocado não atacou o Guerreiro")
	_avancar(3.0)
	_conferir(inimigo.controle.alvo == perto, "a provocação não acabou")
	# Chefe: não é empurrado; lentidão e provocação pela metade.
	var chefe := _boneco(1500.0)
	chefe.dados = chefe.dados.duplicate()
	chefe.dados.imune_a_empurrao = true
	chefe.dados.resistencia_a_controle = 0.5
	var origem: Reference = heroi.origem()
	_conferir(not chefe.aplicar_efeito(GUERREIRO.habilidades[0].efeitos[1], origem) and chefe.position.x == 1500.0, "empurrou o chefe")
	chefe.aplicar_efeito(MAGO.habilidades[1].efeitos[1], origem)
	chefe.aplicar_efeito(GUERREIRO.habilidades[1].efeitos[0], origem)
	_conferir(_perto(chefe.efeitos.lentidao, 0.2, 0.001), "lentidão no chefe: %.2f" % chefe.efeitos.lentidao)
	_avancar(2.4)
	_conferir(chefe.efeitos.provocador == heroi, "provocação do chefe acabou cedo")
	_avancar(0.2)
	_conferir(chefe.efeitos.provocador == null, "provocação do chefe passou de 2,5 s")
	# O empurrão não tira ninguém do campo.
	var borda := _boneco(1600.0)
	borda.position.x = borda.limite_direito - 10.0
	borda.aplicar_efeito(GUERREIRO.habilidades[0].efeitos[1], origem)
	_conferir(borda.position.x == borda.limite_direito, "saiu do campo")
	_anotar("provocado trocou o soldado pelo Guerreiro por 5 s; no chefe: sem empurrão, lentidão de 20% e provocação de 2,5 s")


func _sem_alvo() -> void:
	var recusadas := 0
	for classe in CLASSES:
		var heroi := _arena(classe)
		for i in 4:
			_pronto(heroi)
			var resposta: int = batalha.usar_habilidade(i)
			_conferir((resposta == Habilidade.SEM_ALVO) == classe.habilidades[i].exige_alvo, "%s: resposta %d" % [classe.habilidades[i].nome, resposta])
			if resposta == Habilidade.SEM_ALVO:
				recusadas += 1
				_conferir(heroi.habilidades.mana == 100.0 and heroi.habilidades.carga == 100.0, "gastou sem alvo")
			_avancar(0.6)
		yield(_fechar(), "completed")
	_anotar("%d habilidades recusadas sem gastar nada; as de proteção e movimento saem sempre" % recusadas)


func _ouro() -> void:
	_abrir({"vida_fortaleza_jogador": 1e9, "morte_do_heroi_derrota": false})
	var gasto_inicial: int = batalha.economia.ouro
	_conferir(gasto_inicial == 150 and batalha.comandante.economia.ouro == 0, "início")
	_avancar(5.9)
	_conferir(batalha.registro.unidades[INIMIGO].empty(), "o inimigo comprou antes de ter 30")
	_avancar(0.3)
	_conferir(batalha.registro.unidades[INIMIGO].size() == 1 and batalha.comandante.economia.ouro < 5, "não comprou aos 6 s")
	_conferir(batalha.economia.ouro == 150 + 24, "jogador com %d" % batalha.economia.ouro)
	yield(_fechar(), "completed")
	# Estágio 5: 5 x 1,2 = 6 por segundo.
	_abrir({"inimigos": [RESISTENTE], "numero": 5, "vida_fortaleza_jogador": 1e9, "morte_do_heroi_derrota": false})
	_avancar(13.2)
	_conferir(batalha.registro.unidades[INIMIGO].empty(), "comprou cedo")
	_avancar(0.3)
	_conferir(batalha.registro.unidades[INIMIGO].size() == 1, "80 de ouro a 6 por segundo: não comprou aos 13,4 s")
	yield(_fechar(), "completed")
	# Sem vaga, guarda o ouro e compra quando alguém morre.
	_abrir({"inimigos": [LEVE], "maximo_inimigos": 2, "vida_fortaleza_jogador": 1e9, "morte_do_heroi_derrota": false})
	batalha.comandante.economia.ganhar(120, "teste")
	_avancar(0.1)
	_conferir(batalha.registro.unidades[INIMIGO].size() == 2 and batalha.comandante.economia.ouro == 60, "passou do limite ou perdeu o ouro")
	batalha.registro.unidades[INIMIGO][0].receber_dano(1e9, JOGADOR)
	_avancar(0.1)
	_conferir(batalha.registro.unidades[INIMIGO].size() == 2 and batalha.comandante.economia.ouro in [30, 31], "não usou o ouro guardado: %d" % batalha.comandante.economia.ouro)
	_anotar("jogador: 150 + 4/s + 40% do abate; inimigo: 0 + 5/s x escala, compra a Leve aos 6 s; sem vaga, guarda")


func _escala() -> void:
	var campanha := load("res://dados/campanha.tres")
	var niveis := [1, 2, 3, 3, 4]
	for i in 5:
		var escala: float = 1.0 + 0.05 * i
		tela = TELA.instance()
		tela.estagio = campanha.estagios[i].duplicate()
		tela.classe = GUERREIRO
		root.add_child(tela)
		_adotar()
		var estagio: Resource = batalha.estagio
		_conferir(_perto(estagio.escala(), escala, 0.0001) and estagio.nivel() == niveis[i], "estágio %d: %.2f, nível %d" % [i + 1, estagio.escala(), estagio.nivel()])
		_conferir(_perto(batalha.registro.fortalezas[0].vida, 3000.0 * escala) and _perto(batalha.registro.fortalezas[1].vida, 2000.0 * escala * [1.5, 1.75, 2.0, 2.25, 2.5][i]), "fortalezas")
		_conferir(estagio.ouro_inicial == 150, "ouro inicial")
		var inimigo: Node2D = batalha._criar_com_ia(RESISTENTE, INIMIGO)
		var soldado: Node2D = batalha._criar_com_ia(estagio.recrutaveis[0], JOGADOR)
		var crescimento: float = 1.0 + 0.05 * (niveis[i] - 1)
		_conferir(_perto(inimigo.vida, 380.0 * escala, 0.01) and _perto(inimigo.ataque, 20.0 * escala, 0.01), "vida ou ATK do inimigo")
		_conferir(_perto(inimigo.defesa, 50.0 * crescimento, 0.01) and _perto(inimigo.k, 100.0 * crescimento, 0.01), "DEF ou K do inimigo")
		_conferir(soldado.vida == 140.0 and soldado.ataque == 14.0 and _perto(soldado.defesa, 10.0 * crescimento, 0.01) and _perto(soldado.k, inimigo.k, 0.01), "soldado")
		_conferir(batalha.heroi.vida == 1200.0 and batalha.heroi.defesa == 60.0 and batalha.heroi.k == 100.0, "o herói não está no nível 1")
		yield(_fechar(), "completed")
	_conferir(load("res://dados/regras.tres").nivel(36) == 30, "o estágio 36 devia ter nível 30")
	_anotar("escalas 1,00 a 1,20; níveis 1, 2, 3, 3, 4; fortalezas 3000/2000 a 3600/2400; tropas aliadas só sobem DEF e K; estágio 36 = nível 30")


func _teto() -> void:
	for classe in CLASSES:
		var copia: Resource = classe.duplicate()
		copia.reducao_recarga = 0.9
		var heroi := _arena(copia)
		var teto: float = 0.25 if classe == CLERIGO else 0.3
		_conferir(_perto(heroi.habilidades.recarga_total(0), classe.habilidades[0].recarga * (1.0 - teto), 0.001), "%s: %.2f s" % [classe.nome, heroi.habilidades.recarga_total(0)])
		yield(_fechar(), "completed")
	_anotar("90% pedidos viram 30%; no Clérigo, 25%")


func _ondas() -> void:
	var heroi := _arena(ARQUEIRO)
	var alvo := _boneco(1200.0)
	_usar(1, 0.3)
	_conferir(_perto(_perdida(alvo), 38.4), "1ª onda: %.1f" % _perdida(alvo))
	batalha.registro.fortalezas[INIMIGO].receber_dano(1e9, JOGADOR)
	_avancar(3.0)
	_conferir(_perto(_perdida(alvo), 38.4) and heroi.vivo, "caiu flecha depois do fim: %.1f" % _perdida(alvo))
	_anotar("2 ondas pendentes canceladas")
	yield(self, "idle_frame")


# nome: vida, ATK, DEF, Mana/s, ataques/s, alcance, movimento, protagonista
const HEROIS := {"Guerreiro": [1200, 60, 60, 2, 1.0, 1, 1.2, 2.4], "Mago": [640, 96, 15, 4, 0.7, 5, 1.0, 2.0],
	"Arqueiro": [760, 64, 20, 3.5, 1.2, 7, 1.3, 2.6], "Clérigo": [920, 48, 35, 5, 0.9, 4, 1.0, 2.0]}
# arquivo: custo, vida, ATK, DEF, ataques/s, alcance, movimento
const TROPAS := {"leve": [30, 140, 14, 10, 1.1, 1, 1.4], "pesada": [80, 380, 20, 50, 0.7, 1, 0.8],
	"projeteis": [50, 110, 18, 5, 0.9, 5, 1.0], "curandeiro": [70, 130, 22, 10, 0.6, 4, 1.0]}
# nome: Mana, recarga, nível que libera
const HABILIDADES := {"Investida": [20, 8, 1], "Muralha": [30, 15, 3], "Giro": [25, 10, 7], "Grito de Guerra": [0, 0, 10],
	"Bola de Fogo": [40, 6, 1], "Nevasca": [60, 14, 3], "Barreira Arcana": [30, 15, 7], "Meteoro": [0, 0, 10],
	"Perfurante": [25, 7, 1], "Chuva de Flechas": [40, 12, 3], "Recuo": [20, 10, 7], "Tiro Certeiro": [0, 0, 10],
	"Cura": [30, 5, 1], "Escudo": [45, 12, 3], "Julgamento": [35, 10, 7], "Bênção": [0, 0, 10]}


func _tabelas() -> void:
	var vistas := 0
	for c in CLASSES:
		_iguais_a(c.nome, HEROIS[c.nome], [c.vida_maxima, c.ataque, c.defesa, c.regeneracao_mana, c.ataques_por_segundo, c.alcance, c.movimento, c.movimento_protagonista])
		_conferir(c.custo == 250 and c.espera_recrutamento == 30.0, c.nome + ": custo ou espera")
		for h in c.habilidades:
			vistas += 1
			_iguais_a(h.nome, HABILIDADES[h.nome], [h.mana, h.recarga, h.nivel_desbloqueio])
	for nome in TROPAS:
		for lado in ["aliado_", "inimigo_"]:
			var t: Resource = load("res://dados/unidades/%s%s.tres" % [lado, nome])
			_iguais_a(lado + nome, TROPAS[nome], [t.custo, t.vida_maxima, t.ataque, t.defesa, t.ataques_por_segundo, t.alcance, t.movimento])
			_conferir(t.categoria == nome and t.curandeiro == (nome == "curandeiro"), lado + nome + ": categoria")
	_conferir(vistas == 16, "habilidades: %d" % vistas)
	_anotar("4 heróis, 16 habilidades e 4 tropas dos dois lados iguais às tabelas")
	yield(self, "idle_frame")


func _iguais_a(nome: String, esperados: Array, atuais: Array) -> void:
	for i in esperados.size():
		_conferir(_perto(esperados[i], atuais[i], 0.0001), "%s, coluna %d: %s em vez de %s" % [nome, i + 1, atuais[i], esperados[i]])


# Regra de Ph (22/12/2026): avança até 3, para no primeiro que atingir, com 150%
# de dano e empurrão de 1 só nele, e nunca termina atrás.
func _investida() -> void:
	for sentido in [1.0, -1.0]:
		for distancia in [0.0, 40.0, 110.0, 200.0]:
			var heroi := _arena(GUERREIRO, 1500.0)
			heroi.virar(sentido)
			var primeiro := _boneco(1500.0 + sentido * distancia)
			var segundo := _boneco(1500.0 + sentido * (distancia + 5.0))
			var contato: float = max(0.0, distancia - heroi.meia_largura - primeiro.meia_largura)
			_usar(0)
			var andou: float = (heroi.position.x - 1500.0) * sentido
			var caso := "sentido %d, a %.0f px" % [sentido, distancia]
			_conferir(_perto(_perdida(primeiro), 90.0) and _perdida(segundo) == 0.0, "%s: tirou %.1f e %.1f" % [caso, _perdida(primeiro), _perdida(segundo)])
			_conferir(_perto(andou, contato, 1.0), "%s: andou %.1f, contato em %.1f" % [caso, andou, contato])
			_conferir(_perto((primeiro.position.x - 1500.0) * sentido, distancia + 60.0, 1.0) \
				and _perto((segundo.position.x - 1500.0) * sentido, distancia + 5.0, 1.0), caso + ": empurrão")
			_conferir((primeiro.position.x - heroi.position.x) * sentido > 0.0, caso + ": terminou atrás")
			yield(_fechar(), "completed")
	# Quem não é empurrado, ou morre no golpe, também segura o avanço.
	for morre in [false, true]:
		var heroi := _arena(GUERREIRO)
		var alvo := _boneco(1110.0)
		alvo.dados = alvo.dados.duplicate()
		alvo.dados.imune_a_empurrao = true
		if morre:
			alvo.definir_vida(1.0)
		var contato: float = 1110.0 - heroi.meia_largura - alvo.meia_largura
		_usar(0)
		_conferir(alvo.vivo != morre and _perto(heroi.position.x, contato, 1.0), "morre=%s: parou em %.1f" % [morre, heroi.position.x])
		yield(_fechar(), "completed")
	# Encostado, mas já atrás: não conta. Atinge quem está à frente.
	var meio := _arena(GUERREIRO)
	var atras := _boneco(990.0)
	var adiante := _boneco(1110.0)
	_usar(0)
	_conferir(_perdida(atras) == 0.0 and _perto(_perdida(adiante), 90.0) and _perto(meio.position.x, 1110.0 - meio.meia_largura - adiante.meia_largura, 1.0), "contou quem estava atrás")
	yield(_fechar(), "completed")
	# Ninguém à frente: recusada, sem gastar nada nem sair do lugar.
	var sozinho := _arena(GUERREIRO)
	_pronto(sozinho)
	_boneco(900.0)
	var mana: float = sozinho.habilidades.mana
	_conferir(batalha.usar_habilidade(0) == Habilidade.SEM_ALVO, "aceitou sem alvo à frente")
	_avancar(0.5)
	_conferir(sozinho.position.x == 1000.0 and sozinho.habilidades.recarga(0) == 0.0 and sozinho.habilidades.mana == mana, "gastou ou andou sem alvo")
	yield(_fechar(), "completed")
	# O aliado com IA segue a mesma regra.
	_arena(MAGO, 300.0)
	var aliado := _colocar(GUERREIRO, JOGADOR, 1000.0)
	var perto := _boneco(1150.0)
	var longe := _boneco(1155.0)
	var menor := INF
	var usou := false
	for passo in 90:
		batalha.avancar(DT)
		menor = min(menor, perto.position.x - aliado.position.x)
		if aliado.habilidades.usos[0] == 1 and _perdida(perto) + _perdida(longe) > 0.0:
			usou = true
			break
	var tirou := [_perdida(perto), _perdida(longe)] # antes do próximo ataque comum
	_avancar(0.4)
	menor = min(menor, perto.position.x - aliado.position.x)
	_conferir(usou and _perto(tirou[0], 90.0) and tirou[1] == 0.0, "aliado: usou=%s, tirou %.1f e %.1f" % [usou, tirou[0], tirou[1]])
	_conferir(menor > 0.0, "aliado terminou atrás de quem atingiu")
	_anotar("8 distâncias e sentidos: só o primeiro perde 90 e recua 60 px; para no contato; imune ou morto também seguram; sem alvo, recusada; aliado com IA igual")
