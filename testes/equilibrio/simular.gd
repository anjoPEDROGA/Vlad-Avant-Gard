extends SceneTree
# Mede o equilíbrio, sem aprovar nem reprovar. Uma classe por processo.
#   --parte=campanha      os cinco estágios com a progressão real: XP, moedas e
#                         aprimoramentos ganhos no caminho; e a batalha parado
#   --parte=alternativas  outros multiplicadores de fortaleza, ouro e ATK do inimigo
#                         no lugar dos que estão nos estágios (a "E"); --so=C,D limita quais
# Uso: --script ... --parte=campanha --classe=1 a 4 --pasta-dados=<pasta própria>

const BATALHA := preload("res://cenas/batalha/batalha.tscn")
const Pedido := preload("res://scripts/modelos/pedido_de_batalha.gd")
const Jogador := preload("res://testes/funcionais/jogador_simulado.gd")
const REACOES := [0.15, 0.25, 0.4] # três jogadores, do mais rápido ao mais lento
const DT := 1.0 / 60.0
const TEMPO_MAXIMO := 600.0
const TENTATIVAS := 3
# Multiplicadores do inimigo nos estágios 1 a 5; o último vale também para o "12".
const ALTERNATIVAS := {
	"base": {"fortaleza": [1, 1, 1, 1, 1], "ouro": [1, 1, 1, 1, 1], "ataque": [1, 1, 1, 1, 1]},
	"C": {"fortaleza": [2, 2, 2, 2, 2], "ouro": [1.5, 1.5, 1.5, 1.5, 1.5], "ataque": [1, 1, 1, 1, 1]},
	"D": {"fortaleza": [2.5, 2.5, 2.5, 2.5, 2.5], "ouro": [2, 2, 2, 2, 2], "ataque": [1, 1, 1, 1, 1]},
	"E": {"fortaleza": [1.5, 1.75, 2, 2.25, 2.5], "ouro": [1.5, 1.75, 2, 2.25, 2.5], "ataque": [1, 1, 1, 1, 1]},
	"F": {"fortaleza": [1.5, 1.75, 2, 2.25, 2.5], "ouro": [1.5, 2, 2.5, 3, 3.5], "ataque": [1, 1, 1, 1, 1]},
	"G": {"fortaleza": [1.5, 1.75, 2, 2.25, 2.5], "ouro": [1.5, 1.75, 2, 2.25, 2.5], "ataque": [1, 1.15, 1.3, 1.45, 1.6]},
}
# Quem joga: reação em segundos, se recua ferido e com quanta vida bebe a poção.
# Os testes usam o primeiro, que quase não erra.
const JOGADORES := {"cuidadoso": [0.25, true, 0.6], "comum": [0.4, false, 0.5], "iniciante": [0.9, false, 0.4]}
const TROPAS := {"L": "leve", "H": "pesada", "J": "projeteis", "K": "curandeiro"}
const NIVEL_POR_ESTAGIO := [1, 1, 2, 3, 4] # do protagonista, só com primeiras vitórias

var _campanha: Node
var _so := "" # só estas alternativas
var _so_estagio := 0 # --estagio=3 mede só ele
var _inimigos := "" # --inimigos=LLHJK troca a composição, só aqui
var _ritmo := 1.0 # multiplica a reação, para repetir com outras partidas


func _init() -> void:
	call_deferred("_executar")


func _executar() -> void:
	var numero := 1
	var parte := "campanha"
	for argumento in OS.get_cmdline_args():
		if argumento.begins_with("--classe="):
			numero = int(argumento.trim_prefix("--classe="))
		elif argumento.begins_with("--parte="):
			parte = argumento.trim_prefix("--parte=")
		elif argumento.begins_with("--ritmo="):
			_ritmo = float(argumento.trim_prefix("--ritmo="))
		elif argumento.begins_with("--estagio="):
			_so_estagio = int(argumento.trim_prefix("--estagio="))
		elif argumento.begins_with("--inimigos="):
			_inimigos = argumento.trim_prefix("--inimigos=")
		elif argumento.begins_with("--so="):
			_so = argumento.trim_prefix("--so=")
	if root.get_node("Salvamento").pasta_dados == "user://":
		print("RECUSADO: use --pasta-dados")
		quit(99)
		return
	_campanha = root.get_node("Campanha")
	print("LINHA;caso;heroi;nivel;estagio;modo;reacao;venceu;motivo;segundos;vida_minima;ultimates;carga_final;habilidades;pocoes;herois;tropas;abates;chefe_entrou;chefe_caiu")
	yield(call("_medir_" + parte, _campanha.DADOS.herois[numero - 1]), "completed")
	quit()


func _campanha_inteira(heroi: Resource, reacao: float) -> void:
	_campanha.novo_jogo(1, heroi)
	for estagio in _campanha.DADOS.estagios:
		for _i in TENTATIVAS:
			_campanha.escolher_estagio(estagio.numero - 1)
			var pedido: Reference = _campanha.montar_pedido()
			var r: Reference = yield(_partida("jogo", pedido, "completo", reacao), "completed")
			if r != null:
				_campanha.aplicar_resultado(pedido, r)
				for i in 4:
					_campanha.aprimorar(heroi.id, i)
				if r.vitoria:
					break
	var niveis := []
	for h in _campanha.DADOS.herois:
		niveis.append(_campanha.perfil.nivel(h.id))
	print("FIM;%s;%.2f;níveis %s;%d moedas;habilidades %s" % [heroi.id, reacao, niveis, _campanha.perfil.moedas, _campanha.perfil.herois[heroi.id].habilidades])


func _medir_campanha(heroi: Resource) -> void:
	for reacao in REACOES:
		yield(_campanha_inteira(heroi, reacao), "completed")
	for i in 5:
		yield(_partida("jogo", _pedido(heroi, _campanha.DADOS.estagios[i], NIVEL_POR_ESTAGIO[i]), "parado", 0.0), "completed")


func _medir_alternativas(heroi: Resource) -> void:
	# Nível 10 é o que o documento prevê no estágio 12, que ainda não existe:
	# aqui é o 5 com a escala e o nível do 12.
	var doze: Resource = _campanha.DADOS.estagios[4].duplicate()
	doze.numero = 12
	for nome in ALTERNATIVAS:
		if _so != "" and not nome in _so.split(","):
			continue
		for jogador in JOGADORES:
			for i in 6:
				var estagio: Resource = doze if i == 5 else _campanha.DADOS.estagios[i]
				var nivel: int = 10 if i == 5 else NIVEL_POR_ESTAGIO[i]
				var a: Dictionary = ALTERNATIVAS[nome]
				var qual := int(min(i, 4))
				if _so_estagio > 0 and _so_estagio != estagio.numero:
					continue
				estagio = estagio.duplicate()
				if _inimigos != "":
					estagio.inimigos = []
					for letra in _inimigos:
						estagio.inimigos.append(load("res://dados/unidades/inimigo_%s.tres" % TROPAS[letra]))
				estagio.dificuldade_fortaleza = a.fortaleza[qual]
				estagio.dificuldade_ouro = a.ouro[qual]
				estagio.dificuldade_ataque = a.ataque[qual]
				yield(_partida(nome, _pedido(heroi, estagio, nivel), jogador, JOGADORES[jogador][0] * _ritmo), "completed")


# Aliados três níveis atrás, porque participam menos. A estrela do chefe já vale
# do estágio 4 em diante; sem descontos.
func _pedido(heroi: Resource, estagio: Resource, nivel: int) -> Reference:
	var aliados := []
	for outro in _campanha.DADOS.herois:
		if outro != heroi:
			aliados.append(outro.em_batalha(int(max(1, nivel - 3))))
	var pedido: Reference = Pedido.new(estagio, heroi.em_batalha(nivel), aliados)
	pedido.tropas = []
	for tropa in estagio.recrutaveis:
		pedido.tropas.append(tropa.evoluida(1 if estagio.numero > 3 else 0, 0))
	return pedido


func _partida(caso: String, pedido: Reference, modo: String, reacao: float) -> Reference:
	var batalha: Node2D = BATALHA.instance()
	root.add_child(batalha)
	batalha.set_process(false)
	batalha.iniciar(pedido)
	var jogador := Jogador.new()
	jogador.reacao = reacao
	if JOGADORES.has(modo):
		jogador.recua = JOGADORES[modo][1]
		jogador.vida_para_pocao = JOGADORES[modo][2]
		jogador.afasta_do_chefe = modo != "iniciante"
	var menor := 1.0
	var tempo := 0.0
	var entrou := -1.0 # o chefe
	var caiu := -1.0
	while batalha.resultado == null and tempo < TEMPO_MAXIMO:
		if modo != "parado":
			jogador.jogar(batalha, DT)
		batalha.avancar(DT)
		if batalha.chefe != null and entrou < 0.0:
			entrou = tempo
		if entrou >= 0.0 and caiu < 0.0 and not batalha.registro.fortalezas[1].protegida:
			caiu = tempo
		tempo += DT
		menor = min(menor, batalha.heroi.vida / batalha.heroi.vida_maxima)
	for acao in ["heroi_esquerda", "heroi_direita", "heroi_atacar"]:
		Input.action_release(acao)
	var r: Reference = batalha.resultado
	var usos: Array = batalha.heroi.habilidades.usos
	print("LINHA;%s;%s;%d;%d;%s;%.2f;%s;%s;%.0f;%d;%d;%d;%d;%d;%d;%d;%d;%.0f;%.0f" % [caso, pedido.protagonista.id, pedido.protagonista.nivel, pedido.estagio.numero, modo, reacao,
		r != null and r.vitoria, r.motivo if r != null else "tempo esgotado", tempo, menor * 100.0, usos[3], batalha.heroi.habilidades.carga, usos[0] + usos[1] + usos[2],
		jogador.pocoes, jogador.herois, jogador.recrutados, batalha.comandante.compradas - batalha.registro.unidades[1].size(), entrou, caiu])
	batalha.free()
	yield(self, "idle_frame")
	return r
