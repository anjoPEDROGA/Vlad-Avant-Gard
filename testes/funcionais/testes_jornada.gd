extends "res://testes/funcionais/testes_campanha.gd"
# Campanha inteira pelas telas reais, do Novo Jogo ao quinto estágio, com
# compras. Uso: --classe=1 a 4 e --pasta-dados=<pasta própria>.

const TENTATIVAS := 3
var _numero := 1


func _testes() -> Array:
	for argumento in OS.get_cmdline_args():
		if argumento.begins_with("--classe="):
			_numero = int(argumento.trim_prefix("--classe="))
	return [["J%d" % _numero, "Campanha completa com o " + CLASSES_IDS[_numero - 1].capitalize(), "_jornada"]]


func _jornada() -> void:
	_limpar()
	yield(_ir("menu"), "completed")
	_apertar("Opcoes/NovoJogo")
	_apertar("Espacos/Espaco1/Usar")
	_apertar("EscolhaDeClasse/Painel/Cartoes/Classe%d/Escolher" % _numero)
	yield(_quadros(4), "completed")
	var compras := 0
	for i in 5:
		var tentativa := 0
		while campanha.estado_do_estagio(i) != campanha.EstadoDoEstagio.VENCIDO and tentativa < TENTATIVAS:
			tentativa += 1
			compras += _gastar()
			_apertar("Abas/Mapa")
			_apertar("Paginas/Mapa/Estagios/Estagio%d" % (i + 1))
			_apertar("Paginas/Mapa/Detalhes/Preparar")
			_apertar("Paginas/Pronto/Iniciar")
			yield(_quadros(4), "completed")
			while not current_scene.pronta():
				yield(self, "idle_frame")
			yield(_teclar(KEY_ENTER), "completed")
			yield(_quadros(4), "completed")
			batalha = current_scene.batalha
			batalha.set_process(false)
			var jogador = JogadorSimulado.new()
			var moedas: int = campanha.perfil.moedas
			var passos := 0
			while batalha.resultado == null and passos < 60 * 900:
				jogador.jogar(batalha, DT)
				batalha.avancar(DT)
				passos += 1
				if passos % 300 == 0:
					yield(self, "idle_frame")
			_soltar_tudo()
			var r: Reference = batalha.resultado
			if r == null:
				_conferir(false, "estágio %d não terminou em 900 s" % (i + 1))
				return
			var pagou: int = campanha.perfil.moedas - moedas
			_conferir(pagou == (batalha.estagio.recompensa_primeira if r.vitoria else 0), "estágio %d pagou %d" % [i + 1, pagou])
			_anotar("%d: %s em %.0f s (herói %.0f/%.0f, %d poções)" % [i + 1, "venceu" if r.vitoria else "perdeu", r.duracao, batalha.heroi.vida, batalha.heroi.vida_maxima, jogador.pocoes])
			_apertar("Resultado/Caixa/Continuar")
			yield(_quadros(4), "completed")
	_conferir(campanha.perfil.vencidos.size() == 5, "venceu %d de 5" % campanha.perfil.vencidos.size())
	var gravado: Reference = salvamento.ler(1).perfil
	_conferir(gravado.vencidos == campanha.perfil.vencidos and gravado.moedas == campanha.perfil.moedas, "arquivo diferente do jogo")
	_anotar("%d compras, melhorias %s, %d moedas no fim" % [compras, campanha.perfil.melhorias.values(), campanha.perfil.moedas])
	_apertar("Abas/Menu")
	yield(_quadros(4), "completed")


# Uma poção de vida de reserva e, com o resto, melhorias em ordem.
func _gastar() -> int:
	var feitas := 0
	_apertar("Abas/Loja")
	while campanha.perfil.pocoes.get("pocao_de_vida", 0) < 1 and not current_scene.get_node("Paginas/Loja/Itens/Item1/Comprar").disabled:
		_apertar("Paginas/Loja/Itens/Item1/Comprar")
		OS.delay_msec(310)
		feitas += 1
	_apertar("Abas/Heroi")
	var comprou := true
	while comprou:
		comprou = false
		for m in [1, 2, 3]:
			var botao: String = "Paginas/Heroi/Melhorias/Melhoria%d/Comprar" % m
			if not current_scene.get_node(botao).disabled:
				_apertar(botao)
				OS.delay_msec(310)
				feitas += 1
				comprou = true
	return feitas
