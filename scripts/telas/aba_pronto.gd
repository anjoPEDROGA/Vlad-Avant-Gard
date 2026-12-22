extends Control
# Conferência antes da batalha: estágio, protagonista, aliados e poções.

const REGRAS := preload("res://dados/regras.tres")


func _ready() -> void:
	$Iniciar.connect("pressed", Navegacao, "ir_para", ["carregamento"])
	$Seletor.connect("escolhido", Campanha, "escolher_protagonista")


func atualizar() -> void:
	var estagio: Resource = Campanha.estagio()
	var classe: Resource = Campanha.ficha(Campanha.perfil.protagonista)
	$Seletor.atualizar(Campanha.perfil.protagonista)
	$Resumo/Estagio.text = "Estágio %d: %s" % [Campanha.estagio_escolhido + 1, estagio.nome]
	var aliados := PoolStringArray()
	for heroi in Campanha.herois():
		if heroi.id != Campanha.perfil.protagonista:
			aliados.append("%s, %s de nível %d (%d de ouro)" % [heroi.nome, heroi.classe.nome, Campanha.perfil.nivel(heroi.id), heroi.classe.custo])
	var tropas := PoolStringArray()
	for tropa in estagio.recrutaveis:
		tropas.append("%s (%d de ouro)" % [tropa.nome, tropa.custo])
	$Resumo/Dados.text = "%s\n\nVocê: %s, nível %d, %d de vida\n\nHeróis aliados que você pode recrutar:\n%s\n\nTropas de nível %d:\n%s\n\nOuro: %d no início e %d por segundo\nSe o seu herói morrer, a batalha termina." % [
		estagio.descricao, classe.heroi.titulo(), classe.nivel, classe.vida_no_nivel(classe.nivel), aliados.join("\n"), estagio.nivel(), tropas.join("\n"),
		estagio.ouro_inicial, REGRAS.ouro_por_segundo]
	var pocoes := PoolStringArray()
	for pocao in estagio.pocoes:
		pocoes.append("%s: %d de ouro\n%s\nAté %d por batalha, com %d s de espera entre uma e outra." % [
			pocao.nome, pocao.ouro, pocao.descricao, pocao.maximo_por_batalha, pocao.recarga])
	$Pocoes/Lista.text = pocoes.join("\n\n")


func focar() -> void:
	$Iniciar.grab_focus()
