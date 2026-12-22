extends SceneTree
# Dirige o .exe de verdade, de fora do pacote, um processo por etapa:
#   --etapa=vencer    novo jogo, compra, batalha e fica parado no resultado
#   --etapa=conferir  reabre pelo menu, confere, melhora e pede para fechar
#   --etapa=final     reabre e mostra o que ficou gravado
# Sem --pasta-dados: usa a pasta user:// padrão do jogo. Por isso o executor
# troca APPDATA antes de abrir o processo.

var _campanha: Node


func _init() -> void:
	call_deferred("_executar")


func _executar() -> void:
	if not "vlad-exe" in OS.get_user_data_dir():
		print("RECUSADO: pasta de dados real")
		quit(99)
		return
	_campanha = root.get_node("Campanha")
	root.get_node("Navegacao").ir_para("menu") # com --script, o Godot não abre a tela principal
	yield(_quadros(10), "completed")
	_registrar("TELA %s" % current_scene.name)
	for argumento in OS.get_cmdline_args():
		if argumento.begins_with("--etapa="):
			call("_" + argumento.trim_prefix("--etapa="))


func _vencer() -> void:
	_apertar("Opcoes/NovoJogo")
	_apertar("Espacos/Espaco2/Usar")
	_apertar("EscolhaDeClasse/Painel/Cartoes/Classe3/Escolher")
	yield(_quadros(5), "completed")
	_apertar("Abas/Loja")
	_apertar("Paginas/Loja/Itens/Item1/Comprar")
	_apertar("Abas/Pronto")
	_apertar("Paginas/Pronto/Iniciar")
	while current_scene == null or current_scene.name != "BatalhaCampanha":
		yield(self, "idle_frame")
	yield(create_timer(3.0), "timeout")
	# Lança o golpe final: a batalha inteira é coberta pela jornada.
	current_scene.batalha.registro.fortalezas[1].receber_dano(1e9, 0)
	yield(_quadros(5), "completed")
	_mostrar("NO_RESULTADO")
	# Continua aberto até o executor encerrar o processo à força.


func _conferir() -> void:
	_apertar("Opcoes/Carregar")
	_apertar("Espacos/Espaco2/Usar")
	yield(_quadros(5), "completed")
	_mostrar("REABERTO")
	_apertar("Abas/Heroi")
	_apertar("Paginas/Heroi/Melhorias/Melhoria1/Comprar")
	_mostrar("MELHORADO")


func _final() -> void:
	_apertar("Opcoes/Carregar")
	_apertar("Espacos/Espaco2/Usar")
	yield(_quadros(5), "completed")
	_mostrar("FINAL")
	quit()


func _mostrar(etapa: String) -> void:
	var p: Reference = _campanha.perfil
	_registrar("%s tela=%s classe=%s moedas=%d vida=%d pocoes=%d vencidos=%s" % [etapa, current_scene.name, p.classe, p.moedas,
		p.melhorias.get("vida", 0), p.pocoes.get("pocao_de_vida", 0), p.vencidos])


# Em arquivo: a versão release só descarrega o console ao fechar.
func _registrar(texto: String) -> void:
	var arquivo := File.new()
	var nome := "user://etapas.txt"
	arquivo.open(nome, File.READ_WRITE if arquivo.file_exists(nome) else File.WRITE)
	arquivo.seek_end()
	arquivo.store_line(texto)
	arquivo.close()


func _apertar(caminho: String) -> void:
	var botao: Button = current_scene.get_node(caminho)
	if botao.disabled or not botao.is_visible_in_tree():
		_registrar("FALHA: %s não pode ser apertado" % caminho)
	botao.emit_signal("pressed")


func _quadros(quantidade: int) -> void:
	for _i in quantidade:
		yield(self, "idle_frame")
