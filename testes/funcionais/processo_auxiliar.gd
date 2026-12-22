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
	perfil.classe = "arqueiro"
	perfil.moedas = 777
	perfil.pocoes = {"pocao_de_vida": 4, "pocao_de_furia": 1}
	perfil.melhorias = {"vida": 2, "dano": 5, "recarga": 1}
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
