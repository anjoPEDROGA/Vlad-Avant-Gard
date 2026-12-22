extends "res://testes/funcionais/testes_campanha.gd"
# Testes da Fase 8: quatro tropas, estrelas, elites e o primeiro chefe. Os
# valores esperados foram calculados à mão a partir das tabelas de Ph.

const REGRAS := preload("res://dados/regras.tres")
const Tropa := preload("res://scripts/modelos/dados_tropa.gd")
const Migracao := preload("res://scripts/modelos/migracao.gd")
const LEVE := preload("res://dados/unidades/inimigo_leve.tres")
const PESADA := preload("res://dados/unidades/inimigo_pesada.tres")
const ALIADO_LEVE := preload("res://dados/unidades/aliado_leve.tres")
const CURANDEIRO := preload("res://dados/unidades/aliado_curandeiro.tres")
const CURANDEIRO_INIMIGO := preload("res://dados/unidades/inimigo_curandeiro.tres")
const HARGO := preload("res://dados/unidades/chefe_hargo.tres")
const MINAS := "minas_de_sal_negro"


func _testes() -> Array:
	return [
		["92", "Quatro tropas: botões, teclas, preços e compras do inimigo", "_quatro_tropas"],
		["93", "Curandeiro: quanto, quando e quem cura primeiro", "_cura"],
		["94", "Curandeiro fica atrás da linha e não ataca", "_retaguarda"],
		["95", "Tabela de estrelas e Tiers, na batalha", "_tabela_de_estrelas"],
		["96", "A 5ª estrela promove; as dos inimigos ficam em zero", "_promocao"],
		["97", "Uma estrela por chefe, uma única vez por salvamento", "_estrela_unica"],
		["98", "Descontos de tropa por categoria", "_descontos"],
		["99", "Elites: vida, ataque, preço, ouro e frequência", "_elites"],
		["100", "Elites: as quatro características", "_caracteristicas"],
		["101", "Chefe: atributos, resistências e ouro", "_chefe"],
		["102", "Fortaleza protegida e entrada do chefe", "_fortaleza_protegida"],
		["103", "Investida: aviso, trajeto, dano e intervalo", "_investida_do_chefe"],
		["104", "Os quatro heróis escapam recuando; proteções reduzem", "_esquiva"],
		["105", "Herói e chefe morrem juntos", "_morte_simultanea"],
		["106", "Moedas do estágio com chefe", "_moedas_do_chefe"],
		["107", "Salvamentos da versão 3 convertidos", "_versao_3"],
		["108", "Desafio crescente nos cinco estágios", "_dificuldade"],
		["109", "Telas: Tropas, Loja, Mapa e Pronto", "_telas"],
		["110", "HUD: chefe, elites e avisos", "_hud_do_chefe"],
	]


func _perto(a: float, b: float, folga := 0.05) -> bool:
	return abs(a - b) <= folga


# Batalha de teste sem inimigos nem renda, com o herói longe da ação.
func _campo(estagio := {}) -> void:
	var mudancas := {"inimigos": []}
	for campo in estagio:
		mudancas[campo] = estagio[campo]
	_abrir(mudancas)
	batalha.economia.renda = 0.0
	batalha.heroi.position.x = 200.0


# Parado no lugar e sem atacar.
func _imovel(unidade: Node2D) -> Node2D:
	unidade.velocidade = 0.0
	unidade._recarga = 1e9
	return unidade


func _entrar_chefe() -> Node2D:
	batalha.registro.fortalezas[INIMIGO].receber_dano(1e9, JOGADOR)
	batalha.avancar(DT)
	return batalha.chefe


func _abrir_estagio(numero: int, classe := "guerreiro") -> void:
	_jogo(classe, 0)
	for i in numero - 1:
		campanha.perfil.vencidos.append(campanha.DADOS.estagios[i].id)
	campanha.escolher_estagio(numero - 1)
	yield(_abrir_batalha(), "completed")


# --- tropas ---

func _quatro_tropas() -> void:
	_campo({"ouro_inicial": 1000})
	var nomes := ["Infantaria leve", "Infantaria pesada", "Projéteis", "Curandeiro"]
	var gastos := [30, 80, 50, 70]
	for i in 4:
		var antes: int = batalha.economia.ouro
		var tecla := InputEventKey.new()
		tecla.scancode = KEY_1 + i
		tecla.pressed = true
		tela._unhandled_input(tecla)
		var nova: Node2D = batalha.registro.unidades[JOGADOR].back()
		_conferir(nova.dados.nome == nomes[i] and antes - batalha.economia.ouro == gastos[i], "tecla %d: %s por %d" % [i + 1, nova.dados.nome, antes - batalha.economia.ouro])
		var botao: Button = _hud("Tropas/Tropa%d" % (i + 1))
		_conferir(botao.text.begins_with("[%d] %s" % [i + 1, nomes[i]]) and str(gastos[i]) in botao.text, botao.text)
		botao.emit_signal("pressed")
		_conferir(antes - batalha.economia.ouro == 2 * gastos[i], "botão %d" % (i + 1))
	_conferir(_hud("Tropas/Heroi1").text.begins_with("[5]") and _hud("Tropas/Heroi3").text.begins_with("[7]"), "heróis deviam ir de 5 em diante")
	batalha.economia.ganhar(1000, "teste")
	for codigo in [KEY_5, KEY_6, KEY_7]:
		var tecla := InputEventKey.new()
		tecla.scancode = codigo
		tecla.pressed = true
		var total: int = batalha.registro.total()
		tela._unhandled_input(tecla)
		_conferir(batalha.registro.total() == total + 1, "tecla de herói %d" % codigo)
	yield(_fechar(), "completed")
	# Cada estágio da campanha compra o que os dados dele dizem.
	var vistas := {}
	for estagio in campanha.DADOS.estagios:
		var categorias := {}
		for t in estagio.inimigos:
			categorias[t.categoria] = true
			vistas[t.categoria] = true
		_conferir(categorias.size() >= [2, 3, 4, 4, 4][estagio.numero - 1], "estágio %d: %s" % [estagio.numero, categorias.keys()])
	_conferir(vistas.size() == 4, "o inimigo não usa as quatro")
	_anotar("teclas 1 a 4 e botões cobram 30, 80, 50 e 70; heróis em 5, 6 e 7; o inimigo tem 2, 3, 4, 4 e 4 categorias nos estágios")


func _cura() -> void:
	_campo()
	batalha.heroi.position.x = 1100.0
	batalha.heroi.definir_vida(1000.0)
	var curandeiro := _colocar(CURANDEIRO, JOGADOR, 1000.0)
	curandeiro.velocidade = 0.0
	var leve := _imovel(_colocar(ALIADO_LEVE, JOGADOR, 1080.0))
	var pior := _imovel(_colocar(ALIADO_LEVE, JOGADOR, 900.0))
	var longe := _imovel(_colocar(ALIADO_LEVE, JOGADOR, 1000.0 + 240.0 + 41.0))
	batalha.registro.fortalezas[JOGADOR].position.x = 1000.0 # colada nele, e ferida
	batalha.registro.fortalezas[JOGADOR].receber_dano(1500.0, INIMIGO)
	batalha.heroi.vida = 700.0 # 70%: o menos grave, embora falte mais vida
	leve.vida = 84.0 # 60%
	pior.vida = 70.0 # 50%
	longe.vida = 1.0 # o pior de todos, 1 px fora do alcance 4
	_avancar(0.5)
	_conferir(_perto(pior.vida, 92.0) and leve.vida == 84.0 and batalha.heroi.vida == 700.0, "1ª cura: %.0f, %.0f, %.0f" % [pior.vida, leve.vida, batalha.heroi.vida])
	_avancar(1.667)
	_conferir(_perto(leve.vida, 106.0) and _perto(pior.vida, 92.0), "a 2ª devia ir para quem ficou pior: %.0f, %.0f" % [leve.vida, pior.vida])
	_avancar(1.667)
	_conferir(_perto(pior.vida, 114.0) and longe.vida == 1.0, "3ª cura: %.0f, longe %.0f" % [pior.vida, longe.vida])
	_avancar(1.667)
	_conferir(_perto(batalha.heroi.vida, 722.0), "o herói devia ser o próximo: %.0f" % batalha.heroi.vida)
	batalha.heroi.vida = batalha.heroi.vida_maxima
	_avancar(12.0)
	_conferir(leve.vida == 140.0 and pior.vida == 140.0, "não encheu, ou passou: %.0f, %.0f" % [leve.vida, pior.vida])
	_conferir(batalha.registro.fortalezas[JOGADOR].vida == 1500.0, "curou a fortaleza")
	# Ele mesmo não conta; outro curandeiro sim.
	curandeiro.vida = 50.0
	batalha.heroi.vida = batalha.heroi.vida_maxima
	_avancar(4.0)
	_conferir(curandeiro.vida == 50.0, "curou a si mesmo")
	longe.vida = 140.0
	var outro := _colocar(CURANDEIRO, JOGADOR, 1040.0)
	outro.velocidade = 0.0
	_avancar(1.2)
	_conferir(_perto(curandeiro.vida, 72.0), "um curandeiro não curou o outro: %.0f" % curandeiro.vida)
	yield(_fechar(), "completed")
	# Do lado inimigo, com a escala do estágio 3; e 0,6 cura por segundo.
	_campo({"numero": 3})
	var deles := _colocar(CURANDEIRO_INIMIGO, INIMIGO, 1500.0)
	deles.velocidade = 0.0
	var ferido := _imovel(_colocar(PESADA, INIMIGO, 1450.0))
	ferido.definir_vida(10000.0)
	ferido.vida = 1.0
	_avancar(10.0)
	_conferir(_perto(ferido.vida, 1.0 + 6 * 24.2, 0.1), "inimigo curou %.1f em 10 s" % (ferido.vida - 1.0))
	_anotar("22 por vez, 6 vezes em 10 s; primeiro o de menor fração de vida, também o herói; nunca a fortaleza, a si mesmo ou além do alcance 4; inimigo no estágio 3 cura 24,2")


func _retaguarda() -> void:
	_campo()
	var frente := _colocar(ALIADO_LEVE, JOGADOR, 1000.0)
	frente.definir_vida(1e6)
	var curandeiro := _colocar(CURANDEIRO, JOGADOR, 700.0)
	var alvo := _imovel(_inimigo(1300.0))
	alvo.definir_vida(1e6)
	batalha.heroi.position.x = 200.0
	_avancar(8.0)
	var atras: float = frente.position.x - curandeiro.position.x
	_conferir(atras > 100.0 and atras < 200.0, "ficou a %.0f px da linha" % atras)
	frente.receber_dano(1e9, INIMIGO)
	alvo.position.x = curandeiro.position.x + 100.0
	var vida: float = alvo.vida
	var x: float = curandeiro.position.x
	_avancar(2.0)
	_conferir(alvo.vida == vida, "o curandeiro atacou")
	_conferir(curandeiro.position.x < x - 60.0, "não recuou do oponente: %.0f px" % (x - curandeiro.position.x))
	_conferir(curandeiro.vivo and curandeiro.habilidades.lista.empty(), "curandeiro inesperado")
	# Só curandeiros em campo, sem ninguém para acompanhar: não avançam sobre a fortaleza.
	batalha.heroi.vivo = false
	alvo.receber_dano(1e9, JOGADOR)
	_avancar(20.0)
	_conferir(curandeiro.position.x < 500.0, "avançou sozinho até %.0f" % curandeiro.position.x)
	batalha.heroi.vivo = true
	yield(_fechar(), "completed")
	# Doze deles não travam a tropa que vem de trás.
	_campo()
	for i in 12:
		_colocar(CURANDEIRO, JOGADOR, 800.0 + i * 5.0)
	var ultimo := _colocar(ALIADO_LEVE, JOGADOR, 400.0)
	_avancar(8.0)
	_conferir(ultimo.position.x > 1100.0, "a tropa parou atrás dos curandeiros, em %.0f" % ultimo.position.x)
	_anotar("fica a %.0f px da linha, recua de quem chega perto, não fere e não bloqueia a passagem" % atras)


# --- estrelas ---

# total de estrelas: Tier, estrelas, % de vida e ATK, % de velocidade, % de DEF
const TABELA := {0: [1, 0, 0, 0, 0], 1: [1, 1, 12, 2, 0], 4: [1, 4, 48, 8, 0], 5: [2, 0, 78, 13, 20], 6: [2, 1, 90, 15, 20], 9: [2, 4, 126, 21, 20]}


func _tabela_de_estrelas() -> void:
	for total in TABELA:
		var e: Array = TABELA[total]
		var b: Dictionary = REGRAS.bonus_das_estrelas(total)
		_conferir(REGRAS.tier(total) == e[0] and REGRAS.estrelas_no_tier(total) == e[1], "%d estrelas: Tier" % total)
		_conferir(_perto(b.vida_e_ataque * 100, e[2], 0.001) and _perto(b.velocidade * 100, e[3], 0.001) and _perto(b.defesa * 100, e[4], 0.001), "%d estrelas: %s" % [total, b])
	# Na batalha da campanha, com uma contagem diferente em cada categoria.
	_jogo("guerreiro", 0)
	var contagens := {"leve": 4, "pesada": 5, "projeteis": 9, "curandeiro": 1}
	for categoria in contagens:
		campanha.perfil.tropas[categoria].estrelas = contagens[categoria]
	yield(_abrir_batalha(), "completed")
	batalha.economia.ganhar(5000, "teste")
	# vida, ATK ou cura, DEF, ataques por segundo
	var esperados := [[207.2, 20.72, 10.0, 1.188], [676.4, 35.6, 60.0, 0.791], [248.6, 40.68, 6.0, 1.089], [145.6, 24.64, 10.0, 0.612]]
	for i in 4:
		batalha.recrutar(i)
		var u: Node2D = batalha.registro.unidades[JOGADOR].back()
		var atuais := [u.vida, u.ataque, u.defesa, 1.0 / u.intervalo_ataque]
		for j in 4:
			_conferir(_perto(atuais[j], esperados[i][j], 0.001), "tropa %d, coluna %d: %.3f em vez de %.3f" % [i + 1, j + 1, atuais[j], esperados[i][j]])
	_conferir(ALIADO_LEVE.vida_maxima == 140.0, "mudou os dados do jogo")
	_anotar("Tier 1 com 4: +48/+8/0; Tier 2 com 0: +78/+13/+20; Tier 2 com 4: +126/+21/+20; por categoria, sobre a base")


func _promocao() -> void:
	_jogo("guerreiro", 0)
	_conferir(campanha.perfil.tropas.size() == 4, "categorias")
	for categoria in campanha.perfil.tropas:
		_conferir(campanha.perfil.tropas[categoria].estrelas == 0, "não começou do zero")
	var vistos := []
	for _i in 12:
		campanha.perfil.dar_estrela()
		var n: int = campanha.perfil.tropas.pesada.estrelas
		vistos.append("%d-%d" % [REGRAS.tier(n), REGRAS.estrelas_no_tier(n)])
	_conferir(vistos == ["1-1", "1-2", "1-3", "1-4", "2-0", "2-1", "2-2", "2-3", "2-4", "2-4", "2-4", "2-4"], str(vistos))
	campanha._gravar()
	_conferir(salvamento.ler(1).perfil.tropas.curandeiro.estrelas == 9, "não gravou")
	yield(_abrir_batalha(), "completed")
	var inimigo: Node2D = batalha._criar_com_ia(batalha.estagio.inimigos[0], INIMIGO)
	var aliado: Node2D = batalha._criar_com_ia(batalha.recrutamento.tropas[0], JOGADOR)
	_conferir(inimigo.vida == 140.0 and inimigo.ataque == 14.0 and _perto(aliado.vida, 316.4), "inimigo %.0f, aliado %.1f" % [inimigo.vida, aliado.vida])
	_anotar("1-1 a 1-4, depois 2-0 a 2-4, e para em 9; com 9, a leve aliada tem 316 de vida e a inimiga segue com 140")


func _estrela_unica() -> void:
	yield(_abrir_estagio(3), "completed")
	var pedido: Reference = current_scene._pedido
	_vencer()
	_conferir("+1 estrela" in _texto("Resultado/Caixa/Detalhes") and "Hargo Vult" in _texto("Resultado/Caixa/Detalhes"), _texto("Resultado/Caixa/Detalhes"))
	campanha.aplicar_resultado(pedido, batalha.resultado)
	for classe in ["guerreiro", "mago"]:
		campanha.escolher_protagonista(HEROIS_IDS[CLASSES_IDS.find(classe)])
		campanha.escolher_estagio(2)
		yield(_abrir_batalha(), "completed")
		_vencer()
		_conferir(not "estrela" in _texto("Resultado/Caixa/Detalhes"), "anunciou outra estrela")
	campanha.perfil = null
	yield(_ir("menu"), "completed")
	campanha.continuar(1)
	for categoria in campanha.perfil.tropas:
		_conferir(campanha.perfil.tropas[categoria].estrelas == 1, "%s com %d" % [categoria, campanha.perfil.tropas[categoria].estrelas])
	_conferir(campanha.perfil.chefes == ["hargo_vult"], str(campanha.perfil.chefes))
	# Estágio sem chefe não dá, e outro salvamento começa do zero.
	campanha.escolher_estagio(3)
	yield(_abrir_batalha(), "completed")
	_vencer()
	_conferir(campanha.perfil.tropas.leve.estrelas == 1, "estágio comum deu estrela")
	campanha.novo_jogo(2, _heroi("mago"))
	_conferir(campanha.perfil.tropas.leve.estrelas == 0 and campanha.perfil.chefes.empty(), "o espaço 2 herdou estrelas")
	# Perder para ele não dá nada.
	yield(_abrir_estagio(3), "completed")
	_derrubar_chefe()
	batalha.heroi.receber_dano(1e9, INIMIGO)
	_conferir(campanha.perfil.tropas.leve.estrelas == 0 and campanha.perfil.chefes.empty(), "derrota deu estrela")
	_anotar("4 vitórias, 2 classes e reabertura: 1 estrela em cada categoria; estágio comum, derrota e outro espaço: 0")


func _descontos() -> void:
	_jogo("guerreiro", 2399)
	yield(_ir("campanha"), "completed")
	_apertar("Abas/Loja")
	_apertar("Paginas/Loja/Tropas")
	var item := "Paginas/Loja/Itens/Item%d/"
	_conferir("Infantaria pesada" in _texto(item % 2 + "Nome") and "600" in _texto(item % 2 + "Comprar"), _texto(item % 2 + "Comprar"))
	_apertar(item % 2 + "Comprar")
	_conferir(campanha.perfil.moedas == 1799 and campanha.desconto("pesada") == 5 and "1200" in _texto(item % 2 + "Comprar"), "1ª compra: %d" % campanha.perfil.moedas)
	_apertar(item % 2 + "Comprar") # clique duplo
	_conferir(campanha.perfil.moedas == 1799, "o clique duplo comprou outra vez")
	OS.delay_msec(310)
	_apertar(item % 2 + "Comprar")
	_conferir(campanha.perfil.moedas == 599 and campanha.desconto("pesada") == 10 and current_scene.get_node(item % 2 + "Comprar").disabled, "2ª compra: %d" % campanha.perfil.moedas)
	_conferir(campanha.comprar_desconto("pesada") == campanha.Compra.NO_LIMITE and campanha.comprar_desconto("leve") == campanha.Compra.SEM_MOEDAS \
		and campanha.comprar_desconto("dragao") == campanha.Compra.INDISPONIVEL and campanha.perfil.moedas == 599, "recusas")
	_conferir(salvamento.ler(1).perfil.tropas.pesada.descontos == 2 and salvamento.ler(1).perfil.tropas.leve.descontos == 0, "não gravou por categoria")
	var custos := []
	for base in campanha.DADOS.tropas:
		custos.append([base.evoluida(0, 5).custo, base.evoluida(0, 10).custo])
	_conferir(custos == [[28, 27], [76, 72], [47, 45], [66, 63]], str(custos))
	yield(_abrir_batalha(), "completed")
	batalha.economia.ganhar(1000, "teste")
	var ouro: int = batalha.economia.ouro
	batalha.recrutar(1)
	_conferir(ouro - batalha.economia.ouro == 72, "cobrou %d pela pesada" % (ouro - batalha.economia.ouro))
	batalha.recrutar(0)
	_conferir(ouro - batalha.economia.ouro == 102, "a leve devia custar 30")
	_conferir("72" in _texto("Hud/Tropas/Tropa2"), _texto("Hud/Tropas/Tropa2"))
	_anotar("600 e depois 1200, só naquela categoria; pesada de 80 para 76 e 72; recusa no limite, sem moedas e em clique duplo")


# --- elites ---

func _elites() -> void:
	# custo, vida, ATK e ouro do elite de cada tropa
	var esperados := {"leve": [75, 350, 21, 36], "pesada": [200, 950, 30, 96], "projeteis": [125, 275, 27, 60], "curandeiro": [175, 325, 33, 84]}
	_campo()
	for nome in esperados:
		var base: Resource = load("res://dados/unidades/inimigo_%s.tres" % nome)
		var dados: Resource = base.de_elite(Tropa.Caracteristica.VELOZ)
		var e: Array = esperados[nome]
		_conferir([dados.custo, int(dados.vida_maxima), int(dados.ataque)] == e.slice(0, 2), "%s: %s" % [nome, [dados.custo, dados.vida_maxima, dados.ataque]])
		var unidade := _colocar(dados, INIMIGO, 1500.0)
		var ouro: int = batalha.economia.ouro
		unidade.receber_dano(1e9, JOGADOR)
		_conferir(batalha.economia.ouro - ouro == e[3] and e[3] == 3 * REGRAS.ouro_do_abate(base), "%s rendeu %d" % [nome, batalha.economia.ouro - ouro])
	yield(_fechar(), "completed")
	var Comandante := preload("res://scripts/batalha/comandante_inimigo.gd")
	var resumo := PoolStringArray()
	for estagio in campanha.DADOS.estagios:
		var comandante: Reference = Comandante.new(estagio.inimigos, 0.0, estagio.elites_prontos(), estagio.elite_a_cada)
		var tipos := {}
		var elites := 0
		for _i in 80:
			if comandante.proxima().caracteristica != 0:
				elites += 1
				tipos[comandante.proxima().caracteristica] = true
			comandante.compradas += 1
		_conferir((elites > 0) == (estagio.numero >= 4) and elites <= 6, "estágio %d: %d elites em 80 compras" % [estagio.numero, elites])
		_conferir(tipos.size() == [0, 0, 0, 2, 4][estagio.numero - 1], "estágio %d: %d características" % [estagio.numero, tipos.size()])
		resumo.append(str(elites))
	_anotar("vida x2,5, ATK x1,5, preço x2,5, ouro x3 (36, 96, 60 e 84); elites em 80 compras, por estágio: " + resumo.join(", "))


func _caracteristicas() -> void:
	var C := Tropa.Caracteristica
	_campo()
	var blindado := _colocar(PESADA.de_elite(C.BLINDADO), INIMIGO, 1500.0)
	var comum := _colocar(PESADA, INIMIGO, 1500.0)
	_conferir(blindado.defesa == 100.0 and comum.defesa == 50.0, "DEF %.0f" % blindado.defesa)
	var veloz := _colocar(LEVE.de_elite(C.VELOZ), INIMIGO, 2000.0)
	_conferir(_perto(veloz.velocidade, 1.4 * 70.0 * 1.5), "velocidade %.1f" % veloz.velocidade)
	yield(_fechar(), "completed")
	# Explosivo: 200% de 21 em raio 1,5, só em tropas e heróis do outro lado.
	_campo()
	var bomba := _imovel(_colocar(LEVE.de_elite(C.EXPLOSIVO), INIMIGO, 300.0))
	var perto := _imovel(_colocar(ALIADO_LEVE, JOGADOR, 300.0 + 90.0 + 19.0))
	var longe := _imovel(_colocar(ALIADO_LEVE, JOGADOR, 300.0 + 90.0 + 21.0))
	var parceiro := _imovel(_colocar(LEVE, INIMIGO, 310.0))
	batalha.heroi.position.x = 250.0
	var fortaleza: float = batalha.registro.fortalezas[JOGADOR].vida # em 150: dentro do raio
	bomba.receber_dano(1e9, JOGADOR)
	_conferir(_perto(140.0 - perto.vida, 42.0 * 100.0 / 110.0) and longe.vida == 140.0, "perto %.1f, longe %.1f" % [perto.vida, longe.vida])
	_conferir(_perto(batalha.heroi.vida_maxima - batalha.heroi.vida, 42.0 * 100.0 / 160.0), "herói perdeu %.1f" % (batalha.heroi.vida_maxima - batalha.heroi.vida))
	_conferir(parceiro.vida == 140.0 and batalha.registro.fortalezas[JOGADOR].vida == fortaleza, "feriu o próprio lado ou a fortaleza")
	yield(_fechar(), "completed")
	# Fortalecedor: +20% em raio 3, menos nele; some depois que ele cai.
	_campo()
	var lider := _imovel(_colocar(LEVE.de_elite(C.FORTALECEDOR), INIMIGO, 1500.0))
	var segundo := _imovel(_colocar(LEVE.de_elite(C.FORTALECEDOR), INIMIGO, 1480.0))
	var vizinho := _imovel(_colocar(LEVE, INIMIGO, 1500.0 + 180.0 + 19.0))
	var distante := _imovel(_colocar(LEVE, INIMIGO, 1500.0 + 180.0 + 21.0))
	var nosso := _imovel(_colocar(ALIADO_LEVE, JOGADOR, 1400.0))
	_avancar(2.0)
	_conferir(_perto(vizinho.ataque_atual(), 16.8, 0.001) and _perto(vizinho.origem().ataque, 16.8, 0.001), "vizinho com %.2f" % vizinho.ataque_atual())
	_conferir(distante.ataque_atual() == 14.0 and nosso.ataque_atual() == 14.0, "chegou longe demais ou ao outro lado")
	_conferir(_perto(lider.ataque_atual(), 25.2, 0.001), "dois fortalecedores não acumulam: %.2f" % lider.ataque_atual())
	segundo.receber_dano(1e9, JOGADOR)
	_avancar(1.0)
	_conferir(lider.ataque_atual() == 21.0 and _perto(vizinho.ataque_atual(), 16.8, 0.001), "fortaleceu a si mesmo: %.2f" % lider.ataque_atual())
	lider.receber_dano(1e9, JOGADOR)
	_avancar(1.0)
	_conferir(vizinho.ataque_atual() == 14.0, "a aura continuou sem ele")
	# Cada característica tem uma forma própria sobre a barra.
	var formas := {}
	for forma in preload("res://scripts/batalha/barra_vida.gd").SIMBOLOS.values():
		formas[str(forma)] = true
	_conferir(formas.size() == 4 and veloz != null, "símbolos repetidos")
	_anotar("DEF 50 para 100; 98 para 147 px/s; explosão tira 38 a até 1,5 e poupa a fortaleza; +20% de ATK até 3, sem acumular nem valer para si")


# --- chefe ---

func _chefe() -> void:
	yield(_abrir_estagio(3), "completed")
	var chefe := _entrar_chefe()
	_conferir(chefe.dados == HARGO and _perto(chefe.vida_maxima, 3300.0) and _perto(chefe.ataque, 66.0) and _perto(chefe.defesa, 44.0) and _perto(chefe.intervalo_ataque, 1.0 / 0.7, 0.001),
		"%.0f de vida, %.1f de ATK, %.1f de DEF" % [chefe.vida_maxima, chefe.ataque, chefe.defesa])
	_conferir(chefe.alcance == 60.0 and _perto(chefe.velocidade, 56.0), "alcance ou movimento")
	# Empurrão nenhum; metade da lentidão e da provocação.
	var Efeito := preload("res://scripts/modelos/dados_efeito.gd")
	var origem: Reference = batalha.heroi.origem()
	var e: Resource = Efeito.new()
	e.tipo = Efeito.Tipo.EMPURRAO
	var x: float = chefe.position.x
	_conferir(not chefe.aplicar_efeito(e, origem) and chefe.position.x == x, "foi empurrado")
	e = Efeito.new()
	e.tipo = Efeito.Tipo.LENTIDAO
	e.valor = 0.4
	e.duracao = 1.0
	chefe.aplicar_efeito(e, origem)
	_conferir(_perto(chefe.efeitos.lentidao, 0.2, 0.001), "lentidão %.2f" % chefe.efeitos.lentidao)
	e = Efeito.new()
	e.tipo = Efeito.Tipo.PROVOCACAO
	e.duracao = 5.0
	chefe.aplicar_efeito(e, origem)
	_conferir(_perto(chefe.efeitos._tempo_provocacao, 2.5, 0.001), "provocação %.1f s" % chefe.efeitos._tempo_provocacao)
	var ouro: int = batalha.economia.ouro
	chefe.receber_dano(1e9, JOGADOR)
	_conferir(batalha.economia.ouro - ouro == 200, "rendeu %d" % (batalha.economia.ouro - ouro))
	# A escala segue o número do estágio.
	for caso in [[1, 3000.0, 60.0, 40.0], [36, 8250.0, 165.0, 98.0]]:
		_campo({"numero": caso[0], "chefe": HARGO})
		var outro := _entrar_chefe()
		_conferir(_perto(outro.vida, caso[1]) and _perto(outro.ataque, caso[2]) and _perto(outro.defesa, caso[3]), "estágio %d: %.0f, %.1f, %.1f" % [caso[0], outro.vida, outro.ataque, outro.defesa])
		yield(_fechar(), "completed")
	for estagio in campanha.DADOS.estagios:
		_conferir((estagio.chefe != null) == (estagio.numero == 3), "chefe no estágio %d" % estagio.numero)
	_anotar("estágio 3: 3300 de vida, 66 de ATK, 44 de DEF, 200 de ouro; no 36, 8250, 165 e 98; sem empurrão, lentidão de 20% e provocação de 2,5 s")


func _fortaleza_protegida() -> void:
	yield(_abrir_estagio(3), "completed")
	var fortaleza: Node2D = batalha.registro.fortalezas[INIMIGO]
	_conferir(fortaleza.vida == 4400.0, "vida %.0f" % fortaleza.vida)
	fortaleza.receber_dano(2199.0, JOGADOR)
	_avancar(0.1)
	_conferir(batalha.chefe == null and not fortaleza.protegida, "entrou antes da metade")
	fortaleza.receber_dano(1e9, JOGADOR) # um golpe enorme para na metade
	_conferir(fortaleza.vida == 2200.0 and fortaleza.protegida and fortaleza.vivo, "ficou com %.0f" % fortaleza.vida)
	batalha.avancar(DT)
	_conferir(is_instance_valid(batalha.chefe) and batalha.chefe.lado == INIMIGO, "o chefe não entrou")
	_conferir(not fortaleza.receber_dano(500.0, JOGADOR) and not fortaleza.receber_golpe(batalha.heroi.origem(), 5.0) and fortaleza.vida == 2200.0, "perdeu vida protegida")
	_conferir("PROTEGIDA" in _texto("Hud/Topo/FortalezaInimiga/Rotulo"), _texto("Hud/Topo/FortalezaInimiga/Rotulo"))
	# Enquanto ele luta, o inimigo não junta ouro; depois volta a juntar.
	batalha.comandante.economia.ouro = 0
	var compradas: int = batalha.comandante.compradas
	_avancar(10.0)
	_conferir(batalha.comandante.economia.ouro == 0 and batalha.comandante.compradas == compradas, "o inimigo recrutou durante a luta com o chefe")
	batalha.chefe.receber_dano(1e9, JOGADOR)
	_conferir(not fortaleza.protegida and not "PROTEGIDA" in _texto("Hud/Topo/FortalezaInimiga/Rotulo"), "continuou protegida")
	_conferir(batalha.resultado == null, "matar o chefe não é a vitória")
	_avancar(1.0)
	_conferir(batalha.comandante.economia.ouro in [10, 11], "não voltou a juntar ouro: %d" % batalha.comandante.economia.ouro)
	_conferir(fortaleza.receber_dano(200.0, JOGADOR) and fortaleza.vida <= 2000.0, "não voltou a perder vida")
	fortaleza.receber_dano(1e9, JOGADOR)
	_conferir(batalha.resultado != null and batalha.resultado.vitoria and batalha.resultado.chefe_vencido, "não venceu")
	# Com o campo cheio, ele espera uma vaga, e ela não vai para outro inimigo.
	_abrir({"chefe": HARGO, "limite_unidades": 6, "maximo_inimigos": 5, "ouro_inicial": 5000, "morte_do_heroi_derrota": false})
	batalha.comandante.economia.ganhar(100000, "teste")
	batalha.avancar(DT)
	_conferir(batalha.registro.total() == 6, "campo com %d" % batalha.registro.total())
	batalha.registro.fortalezas[INIMIGO].receber_dano(1e9, JOGADOR)
	_avancar(0.5)
	_conferir(batalha.chefe == null and batalha.registro.fortalezas[INIMIGO].protegida and batalha.registro.total() == 6, "passou do limite")
	batalha.registro.unidades[INIMIGO][0].receber_dano(1e9, JOGADOR)
	batalha.avancar(DT)
	_conferir(is_instance_valid(batalha.chefe) and batalha.registro.total() == 6, "a vaga não foi do chefe")
	_avancar(1.0)
	_conferir(batalha.registro.total() == 6, "campo com %d" % batalha.registro.total())
	_anotar("4400 de vida; para em 2200, protegida, e só reabre quando ele cai; sem compras do inimigo durante a luta; com o campo cheio, a primeira vaga é dele")


# Chefe em x, já na hora de avisar. Todos imóveis.
func _pronto_para_investir(x: float) -> Node2D:
	var chefe := _entrar_chefe()
	chefe.position.x = x
	chefe.definir_vida(1e7)
	chefe.idade = 10.0
	return chefe


func _investida_do_chefe() -> void:
	_campo({"chefe": HARGO, "vida_fortaleza_jogador": 1e9})
	var Fase = preload("res://scripts/batalha/controle_chefe.gd").Fase
	# Atinge quem estiver no trajeto de 5 a partir do corpo; nem um pouco além.
	var chefe := _pronto_para_investir(1500.0)
	var borda := 1500.0 - 40.0 - 300.0
	var dentro := _imovel(_colocar(ALIADO_LEVE, JOGADOR, borda - 18.0))
	var fora := _imovel(_colocar(ALIADO_LEVE, JOGADOR, borda - 22.0))
	var colado := _imovel(_colocar(ALIADO_LEVE, JOGADOR, 1485.0))
	var costas := _imovel(_colocar(ALIADO_LEVE, JOGADOR, 1520.0)) # encostado, do outro lado
	for u in [dentro, fora, colado, costas]:
		u.definir_vida(1000.0)
	# O mais próximo decide o sentido.
	batalha.avancar(DT)
	_conferir(chefe.controle.fase == Fase.AVISO and chefe.controle.sentido == -1.0, "não avisou")
	var parado: float = chefe.position.x
	_avancar(1.45)
	_conferir(chefe.position.x == parado and dentro.vida == 1000.0 and colado.vida == 1000.0 and chefe.controle.fase == Fase.AVISO, "agiu antes de 1,5 s")
	_avancar(0.9)
	var golpe := 60.0 * 2.0 * 100.0 / 110.0
	_conferir(chefe.controle.fase != Fase.INVESTIDA and _perto(parado - chefe.position.x, 300.0, 2.0) or chefe.position.x < parado - 290.0, "percorreu %.0f" % (parado - chefe.position.x))
	_conferir(_perto(1000.0 - dentro.vida, golpe) , "no trajeto: %.1f" % (1000.0 - dentro.vida))
	_conferir(1000.0 - colado.vida >= golpe - 0.05 and 1000.0 - colado.vida < golpe * 1.9, "colado: %.1f" % (1000.0 - colado.vida))
	_conferir(fora.vida == 1000.0 and costas.vida == 1000.0, "atingiu fora do trajeto ou às costas")
	yield(_fechar(), "completed")
	# De dez em dez segundos, também lutando; sem ninguém perto, espera.
	_campo({"chefe": HARGO})
	chefe = _entrar_chefe()
	chefe.definir_vida(1e7)
	batalha.heroi.position.x = 200.0
	var saco := _imovel(_colocar(ALIADO_LEVE, JOGADOR, chefe.position.x - 100.0))
	saco.definir_vida(1e7)
	var avisos := []
	var antes: int = Fase.NORMAL
	for passo in 60 * 35:
		saco.position.x = chefe.position.x - 90.0
		batalha.avancar(DT)
		if chefe.controle.fase == Fase.AVISO and antes == Fase.NORMAL:
			avisos.append(passo * DT)
		antes = chefe.controle.fase
	_conferir(avisos.size() == 3 and _perto(avisos[0], 10.0, 0.5) and _perto(avisos[1] - avisos[0], 10.0, 0.5) and _perto(avisos[2] - avisos[1], 10.0, 0.5), "avisos em %s" % [avisos])
	saco.receber_dano(1e9, INIMIGO)
	_avancar(1.0)
	chefe.position.x = 1800.0
	chefe.velocidade = 0.0
	_avancar(12.0)
	_conferir(chefe.controle.fase == Fase.NORMAL, "investiu no vazio")
	yield(_fechar(), "completed")
	# Não atinge a fortaleza nem sai do campo.
	_campo({"chefe": HARGO})
	batalha.heroi.position.x = 300.0
	batalha.heroi.definir_vida(1e6)
	chefe = _pronto_para_investir(420.0)
	var vida: float = batalha.registro.fortalezas[JOGADOR].vida
	_avancar(1.55)
	while chefe.controle.fase == Fase.INVESTIDA:
		batalha.avancar(DT)
	_conferir(batalha.registro.fortalezas[JOGADOR].vida == vida and chefe.position.x >= chefe.limite_esquerdo, "atingiu a fortaleza ou saiu do campo")
	_anotar("aviso de 1,5 s, 300 px, %.0f de dano uma vez em cada um; avisos em %.1f, %.1f e %.1f s; poupa quem está fora, às costas e a fortaleza" % [golpe, avisos[0], avisos[1], avisos[2]])


func _esquiva() -> void:
	var Fase = preload("res://scripts/batalha/controle_chefe.gd").Fase
	var margens := PoolStringArray()
	for i in 4:
		for reacao in [0.3, 0.5]:
			_abrir({"inimigos": [], "chefe": HARGO}, campanha.DADOS.classes[i])
			var heroi: Node2D = batalha.heroi
			var chefe := _pronto_para_investir(1500.0)
			# Lutando de verdade: à distância de ataque, ou a 2 no caso de quem atira.
			heroi.position.x = 1500.0 - chefe.meia_largura - heroi.meia_largura - (50.0 if i == 0 else 120.0)
			chefe.velocidade = 0.0
			var vida: float = heroi.vida
			_avancar(DT + reacao)
			Input.action_press("heroi_esquerda")
			for _p in 180:
				if chefe.controle.fase == Fase.NORMAL:
					break
				batalha.avancar(DT)
			Input.action_release("heroi_esquerda")
			_conferir(heroi.vida == vida, "%s, reação de %.1f s: levou %.0f" % [heroi.dados.nome, reacao, vida - heroi.vida])
			yield(_fechar(), "completed")
	# Parado, leva o golpe; Muralha e escudo reduzem.
	var perdas := []
	for caso in ["nada", "muralha", "escudo"]:
		_abrir({"inimigos": [], "chefe": HARGO}, campanha.DADOS.classes[0])
		var heroi: Node2D = batalha.heroi
		var chefe := _pronto_para_investir(1500.0)
		heroi.position.x = 1300.0
		chefe._recarga = 1e9
		_avancar(1.0)
		if caso == "muralha":
			batalha.usar_habilidade(1)
		elif caso == "escudo":
			var Efeito := preload("res://scripts/modelos/dados_efeito.gd")
			var e: Resource = Efeito.new()
			e.tipo = Efeito.Tipo.ESCUDO
			e.duracao = 6.0
			e.valor = 0.5 # 30 pontos
			heroi.aplicar_efeito(e, heroi.origem())
		_avancar(1.6)
		perdas.append(heroi.vida_maxima - heroi.vida)
		yield(_fechar(), "completed")
	_conferir(_perto(perdas[0], 75.0) and _perto(perdas[1], 45.0) and _perto(perdas[2], 45.0), "perdas: %s" % [perdas])
	_anotar("os 4 heróis escapam com reação de 0,3 e de 0,5 s; parado, o Guerreiro perde %.0f; com Muralha %.0f; com escudo de 30, %.0f" % perdas)


func _morte_simultanea() -> void:
	for primeiro in ["heroi", "chefe"]:
		yield(_abrir_estagio(3), "completed")
		var chefe := _entrar_chefe()
		var caidos := [batalha.heroi, chefe] if primeiro == "heroi" else [chefe, batalha.heroi]
		caidos[0].receber_dano(1e9, 1 - caidos[0].lado)
		caidos[1].receber_dano(1e9, 1 - caidos[1].lado)
		batalha.avancar(DT)
		_conferir(batalha.resultado != null and not batalha.resultado.vitoria and batalha.resultado.motivo == Resultado.HEROI_MORTO, "%s primeiro: não foi derrota" % primeiro)
		_conferir(campanha.perfil.chefes.empty() and campanha.perfil.moedas == 0 and not campanha.perfil.vencidos.has(MINAS) and campanha.perfil.tropas.leve.estrelas == 0, "%s primeiro: rendeu algo" % primeiro)
	# Golpe final na fortaleza e no herói no mesmo passo: vale o que veio antes, uma vez só.
	yield(_abrir_estagio(3), "completed")
	_vencer()
	batalha.heroi.receber_dano(1e9, INIMIGO)
	_conferir(batalha.resultado.vitoria and campanha.perfil.chefes == ["hargo_vult"] and campanha.perfil.moedas == 360, "a vitória já dada mudou")
	_anotar("nas duas ordens é derrota, sem estrela nem moedas: a vitória exige a fortaleza")


func _moedas_do_chefe() -> void:
	var minas: Resource = campanha.DADOS.estagios[2]
	_conferir([minas.moedas(true), minas.moedas(false), minas.xp(true), minas.xp(false)] == [360, 30, 130, 33], "tabela: %s" % [[minas.moedas(true), minas.moedas(false), minas.xp(true), minas.xp(false)]])
	yield(_abrir_estagio(3), "completed")
	_vencer()
	_conferir(campanha.perfil.moedas == 360 and campanha.perfil.herois.guerreiro_defensor.xp == 130, "1ª: %d" % campanha.perfil.moedas)
	campanha.escolher_estagio(2)
	yield(_abrir_batalha(), "completed")
	_vencer()
	_conferir(campanha.perfil.moedas == 390 and campanha.perfil.herois.guerreiro_defensor.xp == 163, "repetição: %d" % campanha.perfil.moedas)
	_anotar("360 na primeira vitória, 30 ao repetir; XP de 130 e 33, como nos outros")


# --- salvamento ---

func _versao_3() -> void:
	var antigo := {"versao": 3, "perfil": {"protagonista": "mago_de_fogo", "moedas": 580, "tempo": 100.0,
		"herois": {"mago_de_fogo": {"xp": 312, "habilidades": [2, 1, 1, 1]}}, "vencidos": ["vau_do_moinho", "bosque_dos_sussurros", MINAS],
		"vitorias": {MINAS: {"mago": 2}}}}
	_limpar()
	_escrever(salvamento.caminho(1), JSON.print(antigo))
	var original := _ler_texto(salvamento.caminho(1))
	_conferir(campanha.continuar(1) == EstadoSave.OK, "não leu a versão 3")
	var p: Reference = campanha.perfil
	_conferir(p.moedas == 580 and p.herois.mago_de_fogo.xp == 312 and p.herois.mago_de_fogo.habilidades == [2, 1, 1, 1] and p.vencidos.size() == 3 and p.vitorias[MINAS].mago == 2, "mudou o progresso")
	_conferir(p.tropas.leve.estrelas == 0 and p.chefes.empty(), "estrelas do nada")
	_conferir(campanha.estado_do_estagio(3) == campanha.EstadoDoEstagio.LIBERADO and campanha.chefe_pendente(2) and campanha.moedas_a_ganhar(2) == 240, "o estágio 4 fechou ou o chefe não está pendente")
	_conferir(_ler_texto(salvamento.caminho(1)) == original, "gravou só de ler")
	yield(_ir("campanha"), "completed")
	_conferir("chefe" in _texto("Aviso") and "240" in _texto("Aviso"), "aviso: " + _texto("Aviso"))
	campanha.sair()
	var guardados := _arquivos("versao3")
	_conferir(guardados.size() == 1 and _ler_texto(salvamento.pasta_dados + "saves/" + guardados[0]) == original, "o original não foi guardado")
	# Várias leituras e gravações não repetem nada.
	for _i in 3:
		campanha.continuar(1)
		campanha.sair()
	campanha.continuar(1)
	_conferir(campanha.perfil.moedas == 580 and campanha.perfil.conversao.empty() and _arquivos("versao").size() == 1, "converteu de novo")
	campanha.escolher_estagio(2)
	yield(_abrir_batalha(), "completed")
	_vencer()
	_conferir("Primeira vitória sobre o chefe: +240" in _texto("Resultado/Caixa/Detalhes"), _texto("Resultado/Caixa/Detalhes"))
	_conferir(campanha.perfil.moedas == 820 and campanha.perfil.tropas.pesada.estrelas == 1 and campanha.perfil.herois.mago_de_fogo.xp == 345, "1ª vitória sobre o chefe: %d moedas, %d XP" % [campanha.perfil.moedas, campanha.perfil.herois.mago_de_fogo.xp])
	campanha.sair()
	campanha.continuar(1)
	campanha.escolher_estagio(2)
	yield(_abrir_batalha(), "completed")
	_vencer()
	_conferir(campanha.perfil.moedas == 850 and campanha.perfil.tropas.pesada.estrelas == 1, "2ª vitória: %d moedas" % campanha.perfil.moedas)
	# Quem ainda não tinha vencido o estágio 3 recebe a recompensa inteira.
	antigo.perfil.vencidos = ["vau_do_moinho", "bosque_dos_sussurros"]
	_limpar()
	_escrever(salvamento.caminho(1), JSON.print(antigo))
	campanha.continuar(1)
	_conferir(not campanha.chefe_pendente(2) and campanha.moedas_a_ganhar(2) == 360 and campanha.perfil.conversao.empty(), "estágio 3 por vencer")
	# Valores inválidos na versão nova.
	antigo.versao = 4
	antigo.perfil["tropas"] = {"leve": {"estrelas": 99, "descontos": -3}, "pesada": "x", "dragao": {"estrelas": 2}}
	antigo.perfil["chefes"] = ["ninguem", 7]
	_escrever(salvamento.caminho(1), JSON.print(antigo))
	campanha.continuar(1)
	p = campanha.perfil
	_conferir(p.tropas.leve.estrelas == 9 and p.tropas.leve.descontos == 0 and p.tropas.pesada.estrelas == 0 and not p.tropas.has("dragao") and p.chefes.empty(), "inválidos: %s %s" % [p.tropas, p.chefes])
	# As versões 1 e 2 passam por todas as etapas.
	var da_1: Dictionary = Migracao.atualizar({"classe": "guerreiro", "moedas": 10, "vencidos": [MINAS]}, 1)
	_conferir(da_1.conversao.has("heroi") and da_1.conversao.chefe and da_1.chefes == [], "da versão 1: %s" % da_1.get("conversao"))
	_anotar("580 moedas e estágio 4 mantidos; original guardado; a primeira vitória sobre o chefe dá 240 e 1 estrela, a segunda 30; reabrir 4 vezes não repete")


# --- dificuldade e telas ---

func _dificuldade() -> void:
	# fortaleza e ouro por segundo do inimigo, com escala e "Desafio crescente"
	var esperados := [[3000, 7.5], [3675, 9.1875], [4400, 11.0], [5175, 12.9375], [6000, 15.0]]
	for i in 5:
		var e: Resource = campanha.DADOS.estagios[i]
		_conferir(e.vida_da_fortaleza(true) == esperados[i][0] and _perto(e.renda_inimiga(), esperados[i][1], 0.0001) and e.dificuldade_ataque == 1.0, "estágio %d: %.0f e %.3f" % [i + 1, e.vida_da_fortaleza(true), e.renda_inimiga()])
		_conferir(_perto(e.vida_da_fortaleza(false), 3000.0 * (1.0 + 0.05 * i)) and e.ouro_inicial == 150 and e.limite_unidades == 64, "mudou algo do jogador no estágio %d" % (i + 1))
		_conferir(e.area == ("1-1" if i < 3 else "1-2"), "área do estágio %d" % (i + 1))
	yield(_abrir_estagio(5), "completed")
	_conferir(batalha.registro.fortalezas[INIMIGO].vida == 6000.0 and batalha.comandante.economia.renda == 15.0, "os dados não chegaram à batalha")
	_campo({"dificuldade_ataque": 1.6})
	_conferir(_perto(_inimigo(1500.0).ataque, 22.4) and _perto(_soldado(500.0).ataque, 14.0), "o multiplicador de ATK não funciona")
	_anotar("fortalezas 3000 a 6000 e 7,5 a 15 de ouro por segundo; ATK x1; o lado do jogador igual")


func _telas() -> void:
	_jogo("guerreiro", 0)
	for categoria in campanha.perfil.tropas:
		campanha.perfil.tropas[categoria].estrelas = 4
	campanha.perfil.chefes = ["hargo_vult"]
	yield(_ir("campanha"), "completed")
	_apertar("Abas/Tropas")
	var cartao := "Paginas/Tropas/Cartoes/Tropa%d/"
	_conferir("Tier 1, 4 de 4" in _texto(cartao % 1 + "Tier") and "+48%" in _texto(cartao % 1 + "Atributos") and "207,2" in _texto(cartao % 1 + "Atributos"), _texto(cartao % 1 + "Atributos"))
	_conferir("Cura:" in _texto(cartao % 4 + "Atributos") and "ATK:" in _texto(cartao % 3 + "Atributos"), "cura e ATK")
	_conferir("Promoção" in _texto(cartao % 2 + "Proxima") and "+30%" in _texto(cartao % 2 + "Proxima") and "+20% de DEF" in _texto(cartao % 2 + "Proxima"), _texto(cartao % 2 + "Proxima"))
	_apertar("Paginas/Tropas/Loja")
	_conferir(current_scene.get_node("Paginas/Loja").visible and "Infantaria leve" in _texto("Paginas/Loja/Itens/Item1/Nome"), "não abriu os descontos")
	_apertar("Paginas/Loja/Seletor/Heroi1")
	_conferir("Investida" in _texto("Paginas/Loja/Itens/Item1/Nome"), "não voltou às habilidades")
	for i in 4:
		campanha.perfil.vencidos.append(campanha.DADOS.estagios[i].id)
	campanha.escolher_estagio(2)
	_apertar("Abas/Mapa")
	_conferir("Hargo Vult" in _texto("Paginas/Mapa/Detalhes/Dados") and "1-1" in _texto("Paginas/Mapa/Detalhes/Nome"), _texto("Paginas/Mapa/Detalhes/Dados"))
	_apertar("Abas/Pronto")
	_conferir("Hargo Vult" in _texto("Paginas/Pronto/Pocoes/Inimigo") and "Curandeiro (70)" in _texto("Paginas/Pronto/Resumo/Dados"), _texto("Paginas/Pronto/Pocoes/Inimigo"))
	campanha.escolher_estagio(4)
	_conferir("Bomba" in _texto("Paginas/Pronto/Pocoes/Inimigo") and "Escudo" in _texto("Paginas/Pronto/Pocoes/Inimigo"), "elites do estágio 5")
	for pasta in ["dados", "cenas", "scripts"]:
		for nome in ["Soldado", "Atirador (", "\"Atirador\"\ncusto"]:
			_conferir(not nome in _texto("Paginas/Pronto/Resumo/Dados"), pasta + ": nome antigo na tela")
	_anotar("estrelas, bônus e promoção em Tropas; descontos na Loja; chefe e elites no Mapa e no Pronto")


func _hud_do_chefe() -> void:
	yield(_abrir_estagio(3), "completed")
	var hud: Node = current_scene.get_node("Hud")
	_conferir(not hud.get_node("Chefe").visible and not hud.get_node("Anuncio").visible, "apareceu antes da hora")
	var chefe := _entrar_chefe()
	_conferir(hud.get_node("Chefe").visible and "Hargo Vult, o Capataz do Sal" in _texto("Hud/Chefe/Rotulo") and "3300 / 3300" in _texto("Hud/Chefe/Vida/Valor"), _texto("Hud/Chefe/Vida/Valor"))
	_conferir(hud.get_node("Anuncio").visible and "protegida" in _texto("Hud/Anuncio/Detalhe"), "sem anúncio")
	chefe.receber_dano(300.0, JOGADOR)
	_conferir("3000 / 3300" in _texto("Hud/Chefe/Vida/Valor"), "a barra não acompanha")
	batalha.heroi.position.x = chefe.position.x - 150.0
	chefe.idade = 10.0
	batalha.avancar(DT)
	_conferir("INVESTIDA" in _texto("Hud/Anuncio/Titulo") and batalha.get_node("Visuais")._trajeto.visible and chefe._barra._alerta, "aviso da investida")
	_conferir(root.get_node("Audio").tocados.get("aviso", 0) > 0 and root.get_node("Audio").tocados.get("chefe", 0) > 0, "sem som")
	chefe.receber_dano(1e9, JOGADOR)
	batalha.avancar(DT)
	_conferir(not hud.get_node("Chefe").visible and not batalha.get_node("Visuais")._trajeto.visible and "caiu" in _texto("Hud/Anuncio/Titulo"), "a barra ou a faixa ficaram")
	# A batalha que acaba durante o aviso também apaga a faixa.
	batalha.get_node("Visuais").trajeto(batalha.heroi, 300.0, 600.0, 1.5)
	_conferir(batalha.get_node("Visuais")._trajeto.visible, "a faixa não apareceu")
	batalha._criar_com_ia(LEVE.de_elite(Tropa.Caracteristica.EXPLOSIVO), INIMIGO)
	_conferir("Elite explosivo" in _texto("Hud/Anuncio/Titulo") and "Afaste-se" in _texto("Hud/Anuncio/Detalhe"), _texto("Hud/Anuncio/Titulo"))
	_conferir("Afaste-se" in _texto("Hud/Anuncio/Detalhe"), "anúncio do elite")
	batalha.registro.fortalezas[INIMIGO].receber_dano(1e9, JOGADOR)
	_avancar(1.6)
	_conferir(batalha.resultado != null and not batalha.get_node("Visuais")._trajeto.visible and not hud.get_node("Anuncio").visible, "a faixa ou o anúncio ficaram depois do fim")
	_anotar("barra própria, anúncio, faixa no chão, exclamação e som; tudo some com ele; elite novo é explicado")
