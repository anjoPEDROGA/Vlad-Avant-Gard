extends CanvasLayer
# Mostra o que já foi aplicado e gravado. Não altera o perfil.

signal continuar_pedido
signal nova_tentativa_pedida

const MOTIVOS := preload("res://scripts/telas/hud_batalha.gd").MOTIVOS
const Textos := preload("res://scripts/telas/textos.gd")
const REGRAS := preload("res://dados/regras.tres")


func _ready() -> void:
	$Caixa/Continuar.connect("pressed", self, "emit_signal", ["continuar_pedido"])
	$Caixa/TentarDeNovo.connect("pressed", self, "emit_signal", ["nova_tentativa_pedida"])


func mostrar(resultado: Reference, recompensa: Dictionary) -> void:
	$Caixa/Titulo.text = "VITÓRIA" if resultado.vitoria else "DERROTA"
	$Caixa/Titulo.modulate = Color(1.0, 0.85, 0.35) if resultado.vitoria else Color(1.0, 0.45, 0.4)
	var linhas := PoolStringArray(["%s   Tempo: %d:%02d   Inimigos eliminados: %d" % [MOTIVOS[resultado.motivo],
		int(resultado.duracao) / 60, int(resultado.duracao) % 60, resultado.inimigos_eliminados]])
	if resultado.vitoria:
		linhas.append("%s: +%d moedas. Você tem %d." % ["Primeira vitória" if recompensa.primeira_vitoria else "Primeira vitória sobre o chefe" if recompensa.chefe != "" else "Vitória repetida", recompensa.moedas, Campanha.perfil.moedas])
	else:
		linhas.append("Derrota: nenhuma moeda e nenhuma XP. Você tem %d moedas." % Campanha.perfil.moedas)
	if recompensa.chefe != "":
		var total: int = Campanha.perfil.tropas.leve.estrelas
		linhas.append("%s caiu: +1 estrela para todas as tropas (Tier %d, %d de %d)." % [recompensa.chefe, REGRAS.tier(total), REGRAS.estrelas_no_tier(total), REGRAS.estrelas_por_tier - 1])
	if recompensa.liberado != "":
		linhas.append("Estágio liberado: " + recompensa.liberado)
	elif recompensa.primeira_vitoria:
		linhas.append("Você venceu o último estágio da campanha!")
	if Campanha.falha_ao_gravar:
		linhas.append("Não foi possível gravar o progresso.")
	$Caixa/Detalhes.text = linhas.join("\n")
	_mostrar_herois(recompensa.herois)
	$Caixa/TentarDeNovo.visible = not resultado.vitoria
	self.visible = true
	$Caixa/Continuar.grab_focus()


func fechar() -> void:
	self.visible = false


func _mostrar_herois(herois: Array) -> void:
	for antiga in $Caixa/Herois.get_children():
		$Caixa/Herois.remove_child(antiga)
		antiga.queue_free()
	for i in herois.size():
		var ganho: Dictionary = herois[i]
		var linha: Control = $Modelo.duplicate()
		linha.name = "Heroi%d" % (i + 1)
		linha.visible = true
		$Caixa/Herois.add_child(linha)
		var nivel: int = REGRAS.nivel_com_xp(ganho.depois)
		var antes: int = REGRAS.nivel_com_xp(ganho.antes)
		linha.get_node("Nome").text = Campanha.DADOS.buscar(Campanha.DADOS.herois, ganho.id).nome
		linha.get_node("Ganho").text = "+%d XP%s" % [ganho.depois - ganho.antes, " (com bônus)" if ganho.com_bonus else ""]
		Textos.mostrar_xp(linha.get_node("Xp"), ganho.depois)
		linha.get_node("Nivel").text = "Subiu: %d para %d" % [antes, nivel] if nivel > antes else "Nível %d" % nivel
		linha.get_node("Nivel").self_modulate = Color(1.0, 0.85, 0.35) if nivel > antes else Color.white
		linha.get_node("Libera").text = _liberadas(ganho.id, antes, nivel)


func _liberadas(id: String, antes: int, nivel: int) -> String:
	var nomes := PoolStringArray()
	for habilidade in Campanha.ficha(id).habilidades:
		if habilidade.nivel_desbloqueio > antes and habilidade.nivel_desbloqueio <= nivel:
			nomes.append(habilidade.nome)
	return "" if nomes.empty() else "Liberou " + nomes.join(" e ")
