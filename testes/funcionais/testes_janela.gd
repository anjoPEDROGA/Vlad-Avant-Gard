extends "res://testes/funcionais/testes_campanha.gd"
# Configurações e F11 em janela real. Rode sem --no-window e com --pasta-dados.


func _testes() -> Array:
	return [["57", "Configurações e F11 em janela real", "_configuracoes"]]


func _configuracoes() -> void:
	var servico: Node = root.get_node("Configuracoes")
	var arquivo: String = salvamento.pasta_dados + "config.cfg"
	servico.restaurar_padrao()
	yield(_ir("menu"), "completed")
	_apertar("Opcoes/Configuracoes")
	_apertar("Configuracoes/TelaCheia")
	_apertar("Configuracoes/Vsync")
	yield(create_timer(0.7), "timeout")
	_conferir(OS.window_fullscreen and not OS.vsync_enabled, "não aplicou: %s %s" % [OS.window_fullscreen, OS.vsync_enabled])
	_conferir("ligada" in current_scene.get_node("Configuracoes/TelaCheia").text, "texto do botão")
	# Outra instância do serviço lê o arquivo do zero, como ao reabrir o jogo.
	OS.window_fullscreen = false
	OS.vsync_enabled = true
	var reaberto: Node = load("res://scripts/servicos/configuracoes.gd").new()
	root.add_child(reaberto)
	yield(create_timer(0.7), "timeout")
	_conferir(reaberto.valores.tela_cheia and not reaberto.valores.vsync and OS.window_fullscreen and not OS.vsync_enabled, "não persistiu")
	reaberto.queue_free()
	yield(_teclar(KEY_F11), "completed")
	yield(create_timer(0.7), "timeout")
	_conferir(not OS.window_fullscreen and not servico.valores.tela_cheia, "F11 não saiu da tela cheia")
	_apertar("Configuracoes/Restaurar")
	_conferir(not OS.window_fullscreen and OS.vsync_enabled, "restaurar padrão")
	_escrever(arquivo, "[video]\ntela_cheia=\"talvez\"\nvsync=7\n")
	var estragado: Node = load("res://scripts/servicos/configuracoes.gd").new()
	root.add_child(estragado)
	_conferir(not estragado.valores.tela_cheia and estragado.valores.vsync, "valor inválido não voltou ao padrão")
	estragado.queue_free()
	servico.restaurar_padrao()
	_anotar("tela cheia e vsync aplicados, gravados e relidos do arquivo; F11 sincronizado; padrão restaurado; valor inválido ignorado")
