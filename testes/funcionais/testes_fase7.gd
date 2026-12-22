extends "res://testes/funcionais/testes_campanha.gd"
# Testes da Fase 7: níveis, XP, protagonista e desbloqueio de habilidades.
# Os valores esperados foram calculados à mão a partir das tabelas de Ph.

const REGRAS := preload("res://dados/regras.tres")
const Habilidade := preload("res://scripts/batalha/batalha.gd").RespostaHabilidade


func _testes() -> Array:
	return [
		["78", "Curva de XP e teto no nível 30", "_curva"],
		["79", "Moedas e XP dos cinco estágios", "_tabela_de_recompensas"],
		["80", "Atributos por nível, na batalha", "_atributos"],
		["81", "Habilidades liberam nos níveis 1, 3, 7 e 10", "_desbloqueio"],
		["82", "Só quem participou recebe XP", "_participacao"],
		["83", "+50% de XP até alcançar o protagonista", "_bonus"],
		["84", "XP e moedas uma única vez", "_uma_vez"],
		["85", "Troca de protagonista", "_troca"],
		["86", "O que cada aprimoramento aumenta", "_efeitos"],
		["87", "Resultado mostra XP, nível e desbloqueio", "_resultado"],
		["88", "Aliados: nível próprio, até 4, sem repetir", "_aliados"],
		["89", "Redução de recarga por mapa, à parte do CDR", "_mapas"],
		["90", "Dados dos heróis", "_dados_dos_herois"],
	]


func _com_nivel(id: String, nivel: int) -> void:
	campanha.perfil.herois[id].xp = REGRAS.xp_do_nivel(nivel)


func _curva() -> void:
	for par in [[1, 0], [2, 100], [3, 240], [4, 420], [5, 640], [6, 900], [10, 2340], [30, 19140]]:
		_conferir(REGRAS.xp_do_nivel(par[0]) == par[1], "nível %d em %d XP" % [par[0], REGRAS.xp_do_nivel(par[0])])
	for par in [[0, 1], [99, 1], [100, 2], [639, 4], [640, 5], [650, 5], [899, 5], [19139, 29], [19140, 30], [999999, 30]]:
		_conferir(REGRAS.nivel_com_xp(par[0]) == par[1], "%d XP deu nível %d" % [par[0], REGRAS.nivel_com_xp(par[0])])
	# No teto, vencer não passa de 30.
	_jogo("mago", 0)
	campanha.perfil.herois.mago_de_fogo.xp = 19139
	yield(_abrir_batalha(), "completed")
	_vencer()
	_conferir(campanha.perfil.herois.mago_de_fogo.xp == 19140 and campanha.perfil.nivel("mago_de_fogo") == 30, "passou do teto")
	_conferir("máximo" in _texto("Resultado/Caixa/Herois/Heroi1/Xp/Valor"), "a tela não diz que é o máximo")
	yield(_ir("campanha"), "completed")
	current_scene.mostrar(1)
	_conferir(not "nível 31" in _texto("Paginas/Heroi/Ficha/Atributos"), "prometeu o nível 31")
	_anotar("100, 240, 420, 640 XP nos níveis 2 a 5; 650 = nível 5; 19140 = nível 30, e dali não passa")


func _tabela_de_recompensas() -> void:
	var moedas := [[100, 25], [110, 28], [360, 30], [130, 33], [140, 35]]
	var xp := [[78, 20], [104, 26], [130, 33], [156, 39], [182, 46]]
	var soma := 0
	for i in 5:
		var e: Resource = campanha.DADOS.estagios[i]
		_conferir([e.moedas(true), e.moedas(false)] == moedas[i], "moedas do estágio %d: %s" % [i + 1, [e.moedas(true), e.moedas(false)]])
		_conferir([e.xp(true), e.xp(false)] == xp[i], "XP do estágio %d: %s" % [i + 1, [e.xp(true), e.xp(false)]])
		soma += e.xp(true)
	_conferir(soma == 650, "soma: %d" % soma)
	_anotar("moedas 100 a 140 e XP 78 a 182 (650 no total); repetição 25%, arredondada")
	yield(self, "idle_frame")


func _atributos() -> void:
	# nível: vida, ATK, DEF e Mana por segundo do Guerreiro e do Mago.
	var esperados := {1: [1200, 60.0, 60.0, 2.0, 640, 96.0, 15.0, 4.0], 5: [1584, 76.8, 72.0, 2.16, 845, 122.88, 18.0, 4.32],
		30: [3984, 181.8, 147.0, 3.16, 2125, 290.88, 36.75, 6.32]}
	for nivel in esperados:
		for j in 2:
			var id: String = HEROIS_IDS[j]
			_jogo(CLASSES_IDS[j], 0)
			_com_nivel(id, nivel)
			yield(_abrir_batalha(), "completed")
			var h: Node2D = batalha.heroi
			var e: Array = esperados[nivel].slice(j * 4, j * 4 + 3)
			_conferir(h.vida == e[0] and abs(h.ataque - e[1]) < 0.01 and abs(h.defesa - e[2]) < 0.01, "%s nível %d: %.0f, %.2f, %.2f" % [id, nivel, h.vida, h.ataque, h.defesa])
			_conferir(abs(h.k - 100.0 * (1.0 + 0.05 * (nivel - 1))) < 0.01, "K %.1f" % h.k)
			h.habilidades.mana = 0.0
			_avancar(1.0)
			_conferir(abs(h.habilidades.mana - e[3]) < 0.02, "Mana %.2f" % h.habilidades.mana)
	_anotar("Guerreiro 1200/60/60 no nível 1, 1584/76,8/72 no 5 e 3984/181,8/147 no 30; Mago também; K e Mana conferidos")


func _desbloqueio() -> void:
	var liberadas := {1: 1, 2: 1, 3: 2, 6: 2, 7: 3, 9: 3, 10: 4}
	for nivel in liberadas:
		_jogo("guerreiro", 0)
		_com_nivel("guerreiro_defensor", nivel)
		yield(_abrir_batalha(), "completed")
		var h: Node2D = batalha.heroi
		h.habilidades.carga = 100.0
		var _alvo := _inimigo(h.position.x + 60.0)
		h.virar(1.0)
		for i in 4:
			var bloqueada: bool = batalha.usar_habilidade(i) == Habilidade.BLOQUEADA
			_conferir(bloqueada == (i >= liberadas[nivel]), "nível %d, habilidade %d" % [nivel, i + 1])
	# Abaixo do 10, a barra da Ultimate não enche e o HUD explica.
	_jogo("guerreiro", 0)
	yield(_abrir_batalha(), "completed")
	batalha.heroi.habilidades.marcar_combate()
	_avancar(2.0)
	current_scene.get_node("Hud")._atualizar_recargas()
	_conferir(batalha.heroi.habilidades.carga == 0.0, "carregou bloqueada")
	_conferir("Libera no nível 3" in _texto("Hud/Base/Acoes/Habilidade2") and current_scene.get_node("Hud/Base/Acoes/Habilidade2").disabled, _texto("Hud/Base/Acoes/Habilidade2"))
	_conferir("nível 10" in _texto("Hud/Topo/Ultimate/Valor"), "barra: " + _texto("Hud/Topo/Ultimate/Valor"))
	yield(_teclar(KEY_E), "completed")
	_conferir("nível" in _texto("Hud/Base/Mensagem"), "mensagem: " + _texto("Hud/Base/Mensagem"))
	_anotar("1, 2, 3 e 4 habilidades nos níveis 1, 3, 7 e 10; bloqueadas dizem o nível exigido")


func _participacao() -> void:
	_jogo("guerreiro", 0)
	yield(_abrir_batalha(), "completed")
	batalha.economia.ganhar(5000, "teste")
	batalha.recrutar_heroi(0) # Mago
	batalha.registro.unidades[JOGADOR].back().receber_dano(1e9, INIMIGO)
	_avancar(31.0)
	batalha.recrutar_heroi(0) # o mesmo Mago, pela segunda vez
	batalha.recrutar_heroi(2) # Clérigo
	batalha.recrutar(0)
	_vencer()
	var xp := []
	for id in HEROIS_IDS:
		xp.append(campanha.perfil.herois[id].xp)
	_conferir(xp == [78, 78, 0, 78], "XP: %s" % [xp])
	_conferir(_iguais(campanha.perfil.vitorias, {"vau_do_moinho": {"guerreiro": 1}}), "vitórias: %s" % campanha.perfil.vitorias)
	# Derrota não rende XP, nem para quem foi chamado.
	yield(_abrir_batalha(), "completed")
	batalha.economia.ganhar(5000, "teste")
	batalha.recrutar_heroi(1)
	batalha.heroi.receber_dano(1e9, INIMIGO)
	_conferir(campanha.perfil.herois.guerreiro_defensor.xp == 78 and campanha.perfil.herois.arqueiro_atirador.xp == 0, "derrota deu XP")
	_anotar("78 para o protagonista, o Mago (chamado duas vezes) e o Clérigo; 0 para o Arqueiro; derrota 0")


func _bonus() -> void:
	# ganho, XP atual, nível do protagonista: XP recebida.
	for c in [[78, 0, 1, 78], [78, 0, 5, 117], [78, 100, 2, 78], [78, 90, 2, 81], [78, 40, 2, 98], [104, 0, 2, 137], [182, 640, 5, 182]]:
		_conferir(REGRAS.xp_de_quem_alcanca(c[0], c[1], c[2]) == c[3], "%s deu %d" % [c, REGRAS.xp_de_quem_alcanca(c[0], c[1], c[2])])
	# Quem parte de trás nunca passa o protagonista por causa do bônus.
	for estagio in range(1, 37):
		for nivel in range(2, 31):
			for atras in [0, REGRAS.xp_do_nivel(nivel) / 2, REGRAS.xp_do_nivel(nivel) - 1]:
				var ganho: int = REGRAS.xp_da_vitoria(estagio, true)
				_conferir(atras + REGRAS.xp_de_quem_alcanca(ganho, atras, nivel) <= REGRAS.xp_do_nivel(nivel) + ganho, "passou: %s" % [[estagio, nivel, atras]])
	# No jogo: Guerreiro no nível 5, Mago no 1 e Clérigo no 5.
	_jogo("guerreiro", 0)
	_com_nivel("guerreiro_defensor", 5)
	_com_nivel("clerigo_curandeiro", 5)
	yield(_abrir_batalha(), "completed")
	batalha.economia.ganhar(5000, "teste")
	batalha.recrutar_heroi(0)
	batalha.recrutar_heroi(2)
	_vencer()
	var h: Dictionary = campanha.perfil.herois
	_conferir(h.guerreiro_defensor.xp == 718 and h.mago_de_fogo.xp == 117 and h.clerigo_curandeiro.xp == 718, "XP: %d, %d, %d" % [h.guerreiro_defensor.xp, h.mago_de_fogo.xp, h.clerigo_curandeiro.xp])
	_conferir("bônus" in _texto("Resultado/Caixa/Herois/Heroi2/Ganho") and not "bônus" in _texto("Resultado/Caixa/Herois/Heroi3/Ganho"), "a tela não separa o bônus")
	_anotar("78 vira 117; faltando 10 para alcançar, vira 81: o bônus para no nível do protagonista; mesmo nível, sem bônus")


func _uma_vez() -> void:
	_jogo("guerreiro", 0)
	yield(_abrir_batalha(), "completed")
	var pedido: Reference = current_scene._pedido
	_vencer()
	for _i in 3:
		campanha.aplicar_resultado(pedido, batalha.resultado)
	_conferir(campanha.perfil.herois.guerreiro_defensor.xp == 78 and campanha.perfil.moedas == 100 and campanha.perfil.vitorias.vau_do_moinho.guerreiro == 1, "contou de novo")
	# Fechar com o resultado na tela: vale o arquivo.
	campanha.perfil = null
	yield(_ir("menu"), "completed")
	campanha.continuar(1)
	_conferir(campanha.perfil.herois.guerreiro_defensor.xp == 78, "arquivo com %d XP" % campanha.perfil.herois.guerreiro_defensor.xp)
	campanha.escolher_estagio(0)
	yield(_abrir_batalha(), "completed")
	_vencer()
	_conferir(campanha.perfil.herois.guerreiro_defensor.xp == 98 and campanha.perfil.vitorias.vau_do_moinho.guerreiro == 2, "repetição: %d XP" % campanha.perfil.herois.guerreiro_defensor.xp)
	# Outra classe no mesmo estágio é repetição, sem bônus.
	campanha.escolher_protagonista("mago_de_fogo")
	campanha.escolher_estagio(0)
	yield(_abrir_batalha(), "completed")
	_vencer()
	_conferir(campanha.perfil.herois.mago_de_fogo.xp == 20 and campanha.perfil.moedas == 150 and _iguais(campanha.perfil.vitorias.vau_do_moinho, {"guerreiro": 2, "mago": 1}), "outra classe: %s" % campanha.perfil.vitorias)
	_anotar("entregar 4 vezes ou fechar no resultado dá 78 XP uma só vez; repetir dá 20; vitórias contadas por classe")


func _troca() -> void:
	_jogo("guerreiro", 0)
	yield(_ir("campanha"), "completed")
	_apertar("Abas/Heroi")
	_apertar("Paginas/Heroi/Seletor/Heroi3")
	_conferir(campanha.perfil.protagonista == "guerreiro_defensor" and "Talvar" in _texto("Paginas/Heroi/Ficha/Nome"), "só olhar não devia trocar")
	_conferir("bloqueada até o nível 3" in _texto("Paginas/Heroi/Habilidades/Habilidade2/Nome"), "bloqueio na seção Herói")
	_apertar("Paginas/Heroi/Ficha/Jogar")
	_conferir(salvamento.ler(1).perfil.protagonista == "arqueiro_atirador" and "Talvar" in _texto("Perfil"), "não trocou ou não gravou")
	_apertar("Abas/Pronto")
	_apertar("Paginas/Pronto/Seletor/Heroi4")
	_conferir(campanha.perfil.protagonista == "clerigo_curandeiro" and "Odran" in _texto("Paginas/Pronto/Resumo/Dados"), "Pronto não trocou")
	_conferir(not campanha.escolher_protagonista("dragao") and campanha.perfil.protagonista == "clerigo_curandeiro", "aceitou um herói inexistente")
	yield(_abrir_batalha(), "completed")
	_conferir(batalha.heroi.dados.id == "clerigo", "entrou com outro herói")
	var nomes := []
	for aliado in batalha.recrutamento.herois:
		nomes.append(aliado.heroi.id)
	_conferir(nomes == ["guerreiro_defensor", "mago_de_fogo", "arqueiro_atirador"], "aliados: %s" % [nomes])
	_anotar("trocado na seção Herói e na Pronto, gravado, e o antigo protagonista vira aliado")


func _efeitos() -> void:
	# O valor que cresce, nos níveis 1, 2 e 3.
	var esperados := {"Investida": [1.5, 1.65, 1.8], "Muralha": [0.4, 0.44, 0.48], "Giro": [1.2, 1.32, 1.44], "Grito de Guerra": [0.25, 0.275, 0.3],
		"Bola de Fogo": [1.8, 1.98, 2.16], "Nevasca": [0.8, 0.88, 0.96], "Barreira Arcana": [2.0, 2.2, 2.4], "Meteoro": [4.0, 4.4, 4.8],
		"Perfurante": [1.6, 1.76, 1.92], "Chuva de Flechas": [0.6, 0.66, 0.72], "Recuo": [1.0, 1.1, 1.2], "Tiro Certeiro": [6.0, 6.6, 7.2],
		"Cura": [3.5, 3.85, 4.2], "Escudo": [2.0, 2.2, 2.4], "Julgamento": [1.7, 1.87, 2.04], "Bênção": [3.0, 3.3, 3.6]}
	var vistas := 0
	for classe in campanha.DADOS.classes:
		for h in classe.habilidades:
			vistas += 1
			for nivel in [1, 2, 3]:
				var a: Resource = h.aprimorada(nivel)
				_conferir(abs(a._valor_principal() - esperados[h.nome][nivel - 1]) < 0.0001, "%s nível %d: %.3f" % [h.nome, nivel, a._valor_principal()])
				_conferir(not "{" in a.texto(), h.nome + " sem o valor no texto")
				var iguais: bool = a.mana == h.mana and a.recarga == h.recarga and a.raio == h.raio and a.alcance == h.alcance and a.ondas == h.ondas
				for lista in ["efeitos", "efeitos_proprios"]:
					for i in h.get(lista).size():
						var antes: Resource = h.get(lista)[i]
						var depois: Resource = a.get(lista)[i]
						iguais = iguais and antes.duracao == depois.duracao and antes.tipo == depois.tipo
						if not antes.tipo in h.TIPOS[h.aprimora]:
							iguais = iguais and antes.valor == depois.valor
				_conferir(iguais, "%s mudou outra coisa além do efeito" % h.nome)
	_conferir(vistas == 16, "vistas: %d" % vistas)
	_anotar("16 habilidades com +10% e +20% no efeito principal; duração, área, Mana, recarga e lentidão iguais")
	yield(self, "idle_frame")


func _resultado() -> void:
	_jogo("guerreiro", 0)
	campanha.perfil.herois.guerreiro_defensor.xp = 200
	yield(_abrir_batalha(), "completed")
	_vencer()
	var linha := "Resultado/Caixa/Herois/Heroi1/"
	_conferir("+78 XP" in _texto(linha + "Ganho") and "38 / 180 de XP" in _texto(linha + "Xp/Valor"), _texto(linha + "Ganho") + _texto(linha + "Xp/Valor"))
	_conferir("2 para 3" in _texto(linha + "Nivel") and "Muralha" in _texto(linha + "Libera"), _texto(linha + "Nivel") + _texto(linha + "Libera"))
	_apertar("Resultado/Caixa/Continuar")
	yield(_quadros(4), "completed")
	yield(_abrir_batalha(), "completed")
	batalha.heroi.receber_dano(1e9, INIMIGO)
	_conferir(current_scene.get_node("Resultado/Caixa/Herois").get_child_count() == 0 and "nenhuma XP" in _texto("Resultado/Caixa/Detalhes"), "derrota mostrou XP")
	_anotar("+78 XP, barra em 38 de 180, 'Subiu: 2 para 3' e 'Liberou Muralha'; na derrota, nenhuma XP")


func _aliados() -> void:
	_jogo("guerreiro", 0)
	_com_nivel("mago_de_fogo", 10)
	campanha.perfil.herois.mago_de_fogo.habilidades = [2, 1, 1, 1]
	yield(_abrir_batalha(), "completed")
	batalha.economia.ganhar(5000, "teste")
	for i in 3:
		_conferir(batalha.recrutar_heroi(i) == 0 and batalha.recrutar_heroi(i) != 0, "aliado %d: devia entrar uma vez só" % i)
	var heroi_de := {}
	for u in batalha.registro.unidades[JOGADOR]:
		heroi_de[u.dados.id] = u
	var mago: Node2D = heroi_de.mago
	_conferir(mago.vida == 1101.0 and abs(mago.k - 145.0) < 0.01 and mago.habilidades.liberada(3), "Mago: %.0f de vida, K %.0f" % [mago.vida, mago.k])
	_conferir(abs(mago.habilidades.lista[0].efeitos[0].valor - 1.98) < 0.001, "o aprimoramento do aliado não valeu")
	_conferir(heroi_de.clerigo.vida == 920.0 and not heroi_de.clerigo.habilidades.liberada(1), "Clérigo devia estar no nível 1")
	# Quatro vagas de aliados, quando houver mais heróis.
	_conferir(campanha.DADOS.estagios[0].maximo_herois_aliados == 4, "limite de aliados")
	var extra: Resource = campanha.DADOS.herois[1].duplicate()
	extra.id = "mago_de_teste"
	var pedido: Reference = campanha.montar_pedido()
	pedido.aliados.append(extra.em_batalha(1))
	pedido.aliados.append(extra.em_batalha(1))
	current_scene._abrir_batalha(pedido)
	batalha = current_scene.batalha
	batalha.set_process(false)
	batalha.economia.ganhar(5000, "teste")
	for i in 4:
		_conferir(batalha.recrutar_heroi(i) == 0, "aliado %d de 4" % (i + 1))
	_conferir(batalha.recrutar_heroi(4) == batalha.recrutamento.Resposta.LIMITE_HEROIS, "entrou um quinto aliado")
	_anotar("Mago aliado no nível 10 com 1101 de vida, K 145, Ultimate liberada e Bola de Fogo 198%; Clérigo no 1; 4 aliados cabem, o 5º não")


func _mapas() -> void:
	var heroi: Resource = campanha.DADOS.herois[0]
	var sem: Resource = heroi.em_batalha(1)
	var com: Resource = heroi.em_batalha(1, [], 2)
	com.reducao_recarga = 0.9
	var H := preload("res://scripts/batalha/habilidades.gd")
	_conferir(abs(H.new(sem, 1).recarga_total(0) - 8.0) < 0.001, "sem mapas devia ser 8 s")
	# 8 x 0,7 (teto do CDR) x 0,94 (dois mapas)
	_conferir(abs(H.new(com, 1).recarga_total(0) - 5.264) < 0.001, "dois mapas: %.3f" % H.new(com, 1).recarga_total(0))
	_jogo("guerreiro", 0)
	_conferir(campanha.ficha("guerreiro_defensor").reducao_da_campanha == 0.0, "a campanha já reduz, e ainda não há mapas")
	_anotar("3% por mapa, fora do teto de CDR; hoje vale 0, porque não há mapas")
	yield(self, "idle_frame")


func _dados_dos_herois() -> void:
	var vistos := {}
	for i in 4:
		var h: Resource = campanha.DADOS.herois[i]
		_conferir(h.id == HEROIS_IDS[i] and h.classe.id == CLASSES_IDS[i] and h.inicial, "herói %d" % i)
		_conferir(h.variacao_vida == 0.0 and h.variacao_ataque == 0.0 and h.variacao_defesa == 0.0 and h.variacao_regeneracao == 0.0, h.nome + " devia seguir o padrão da classe")
		_conferir(h.historia.length() > 60 and h.estilo != "" and not vistos.has(h.nome) and not vistos.has(h.historia), h.nome + ": história ou nome")
		vistos[h.nome] = true
		vistos[h.historia] = true
	_conferir(campanha.DADOS.herois.size() == 4, "há heróis que ainda não deviam aparecer")
	# A variação de cada herói entra na conta, sem tocar na classe.
	var outro: Resource = campanha.DADOS.herois[0].duplicate()
	outro.variacao_ataque = 0.1
	outro.variacao_vida = -0.1
	var dados: Resource = outro.em_batalha(5)
	_conferir(dados.vida_no_nivel(5) == 1426.0 and abs(dados.ataque_no_nivel(5) - 84.48) < 0.01, "variação: %.0f, %.2f" % [dados.vida_no_nivel(5), dados.ataque_no_nivel(5)])
	_conferir(outro.classe.vida_maxima == 1200.0, "mudou a classe")
	_anotar("4 heróis com nome, estilo e história próprios, no padrão da classe; +10% de ATK e -10% de vida funcionam")
	yield(self, "idle_frame")
