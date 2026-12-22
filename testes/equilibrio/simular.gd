extends SceneTree
# Mede o equilíbrio, sem aprovar nem reprovar. Uma classe por processo, sem
# melhorias, nos cinco estágios. Modos:
#   completo   habilidades, poções, tropas e heróis aliados
#   simples    só ataque comum e tropas
#   parado     não faz nada
# Uso: --script ... --classe=1 a 4 --pasta-dados=<pasta própria>

const BATALHA := preload("res://cenas/batalha/batalha.tscn")
const Pedido := preload("res://scripts/modelos/pedido_de_batalha.gd")
const Jogador := preload("res://testes/funcionais/jogador_simulado.gd")
const REACOES := [0.15, 0.25, 0.4] # três jogadores, do mais rápido ao mais lento
const DT := 1.0 / 60.0
const TEMPO_MAXIMO := 600.0


func _init() -> void:
	call_deferred("_executar")


func _executar() -> void:
	var numero := 1
	for argumento in OS.get_cmdline_args():
		if argumento.begins_with("--classe="):
			numero = int(argumento.trim_prefix("--classe="))
	var campanha := load("res://dados/campanha.tres")
	var classe: Resource = campanha.classes[numero - 1]
	print("LINHA;classe;estagio;modo;reacao;venceu;motivo;segundos;vida_minima;ultimates;carga_final;habilidades;pocoes;herois;tropas;abates")
	for estagio in campanha.estagios:
		for reacao in REACOES:
			yield(_partida(estagio, classe, "completo", reacao), "completed")
		yield(_partida(estagio, classe, "simples", 0.25), "completed")
		yield(_partida(estagio, classe, "parado", 0.0), "completed")
	quit()


func _partida(estagio: Resource, classe: Resource, modo: String, reacao: float) -> void:
	var batalha: Node2D = BATALHA.instance()
	root.add_child(batalha)
	batalha.set_process(false)
	batalha.iniciar(Pedido.new(estagio, classe))
	var jogador := Jogador.new()
	jogador.reacao = reacao
	jogador.completo = modo == "completo"
	var menor := 1.0
	var tempo := 0.0
	while batalha.resultado == null and tempo < TEMPO_MAXIMO:
		if modo != "parado":
			jogador.jogar(batalha, DT)
		batalha.avancar(DT)
		tempo += DT
		menor = min(menor, batalha.heroi.vida / batalha.heroi.vida_maxima)
	for acao in ["heroi_esquerda", "heroi_direita", "heroi_atacar"]:
		Input.action_release(acao)
	var r: Reference = batalha.resultado
	var usos: Array = batalha.heroi.habilidades.usos
	print("LINHA;%s;%d;%s;%.2f;%s;%s;%.0f;%d;%d;%d;%d;%d;%d;%d;%d" % [classe.nome, estagio.numero, modo, reacao, r != null and r.vitoria,
		r.motivo if r != null else "tempo esgotado", tempo, menor * 100.0, usos[3], batalha.heroi.habilidades.carga, usos[0] + usos[1] + usos[2], jogador.pocoes,
		jogador.herois, jogador.recrutados, batalha.comandante.compradas - batalha.registro.unidades[1].size()])
	batalha.free()
	yield(self, "idle_frame")
