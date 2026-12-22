extends Control
# Conferência antes da batalha: estágio, herói, aliados e poções.

const REGRAS := preload("res://dados/regras.tres")


func _ready() -> void:
	$Iniciar.connect("pressed", Navegacao, "ir_para", ["carregamento"])


func atualizar() -> void:
	var estagio: Resource = Campanha.estagio()
	var classe: Resource = Campanha.classe_melhorada()
	$Resumo/Estagio.text = "Estágio %d: %s" % [Campanha.estagio_escolhido + 1, estagio.nome]
	var aliados := PoolStringArray()
	for outra in estagio.herois:
		if outra.id != classe.id:
			aliados.append("%s (%d de ouro)" % [outra.nome, outra.custo])
	var tropas := PoolStringArray()
	for tropa in estagio.recrutaveis:
		tropas.append("%s (%d de ouro)" % [tropa.nome, tropa.custo])
	$Resumo/Dados.text = "%s\n\nSeu herói: %s, %d de vida\n\nHeróis aliados que você pode recrutar:\n%s\n\nTropas de nível %d:\n%s\n\nOuro: %d no início e %d por segundo\n\nSe o seu herói morrer, a batalha termina." % [
		estagio.descricao, classe.nome, classe.vida_maxima, aliados.join("\n"), estagio.nivel(), tropas.join("\n"),
		estagio.ouro_inicial, REGRAS.ouro_por_segundo]
	var pocoes := PoolStringArray()
	for pocao in estagio.pocoes:
		pocoes.append("%s: %d de ouro\n%s\nAté %d por batalha, com %d s de espera entre uma e outra." % [
			pocao.nome, pocao.ouro, pocao.descricao, pocao.maximo_por_batalha, pocao.recarga])
	$Pocoes/Lista.text = pocoes.join("\n\n")


func focar() -> void:
	$Iniciar.grab_focus()
