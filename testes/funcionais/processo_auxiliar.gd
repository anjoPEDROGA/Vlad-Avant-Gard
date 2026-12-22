extends SceneTree
# Processo separado usado pelos testes de salvamento. Sempre com --pasta-dados.
#   --acao=gravar   grava um perfil conhecido no espaço 2 e fecha
#   --acao=ler      escreve na saída o perfil do espaço 2
#   --acao=insistir grava sem parar no espaço 3, até ser encerrado à força


func _init() -> void:
	call_deferred("_executar")


func _executar() -> void:
	var salvamento = root.get_node("Salvamento")
	if salvamento.pasta_dados == "user://":
		print("RECUSADO: faltou --pasta-dados")
		quit(1)
		return
	var perfil = load("res://scripts/modelos/perfil.gd").new()
	perfil.protagonista = "arqueiro_atirador"
	perfil.moedas = 777
	perfil.herois = {"arqueiro_atirador": {"xp": 650, "habilidades": [3, 2, 1, 1]}, "mago_de_fogo": {"xp": 78, "habilidades": [1, 1, 1, 1]}}
	perfil.vitorias = {"vau_do_moinho": {"arqueiro": 2, "mago": 1}}
	perfil.vencidos = ["vau_do_moinho", "bosque_dos_sussurros"]
	perfil.tempo = 3723.5
	if "--acao=gravar" in OS.get_cmdline_args():
		print("GRAVOU " + str(salvamento.gravar(2, perfil)))
	elif "--acao=ler" in OS.get_cmdline_args():
		print("PERFIL " + JSON.print(salvamento.ler(2).perfil.para_dicionario()))
	else:
		while true:
			perfil.moedas = (perfil.moedas + 1) % 100000
			salvamento.gravar(3, perfil)
	quit()
