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
	for base in estagio.recrutaveis:
		tropas.append("%s (%d)" % [base.nome, Campanha.tropa(base).custo])
	$Resumo/Dados.text = "%s\n\nVocê: %s, nível %d, %d de vida\n\nHeróis aliados que você pode recrutar:\n%s\n\nTropas de nível %d e o ouro de cada uma:\n%s\n\nOuro: %d no início e %d por segundo\nSe o seu herói morrer, a batalha termina." % [
		estagio.descricao, classe.heroi.titulo(), classe.nivel, classe.vida_no_nivel(classe.nivel), aliados.join("\n"), estagio.nivel(), tropas.join(", "),
		estagio.ouro_inicial, REGRAS.ouro_por_segundo]
	var pocoes := PoolStringArray()
	for pocao in estagio.pocoes:
		pocoes.append("%s: %d de ouro\n%s\nAté %d por batalha, com %d s de espera entre uma e outra." % [
			pocao.nome, pocao.ouro, pocao.descricao, pocao.maximo_por_batalha, pocao.recarga])
	$Pocoes/Lista.text = pocoes.join("\n\n")
	$Pocoes/Inimigo.text = _inimigo(estagio)


func _inimigo(estagio: Resource) -> String:
	var nomes := PoolStringArray()
	for tropa in estagio.inimigos:
		if not tropa.nome in nomes:
			nomes.append(tropa.nome)
	var texto := "Tropas: %s." % nomes.join(", ")
	if not estagio.elites.empty():
		texto += "\nElites, com um símbolo acima da barra de vida:"
		for elite in estagio.elites:
			texto += "\n" + elite.tropa.EXPLICACAO[elite.caracteristica]
	if estagio.chefe != null:
		texto += "\nChefe: %s. Entra quando a fortaleza dele cai à metade e a protege enquanto viver, e nesse tempo o inimigo não recruta. Se ele anunciar a investida, recue ou se defenda." % estagio.chefe.nome_completo()
	return texto


func focar() -> void:
	$Iniciar.grab_focus()
