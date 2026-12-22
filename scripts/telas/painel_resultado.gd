extends CanvasLayer
# Mostra o que já foi aplicado e gravado. Não altera o perfil.

signal continuar_pedido
signal nova_tentativa_pedida

const MOTIVOS := preload("res://scripts/telas/hud_batalha.gd").MOTIVOS


func _ready() -> void:
	$Caixa/Continuar.connect("pressed", self, "emit_signal", ["continuar_pedido"])
	$Caixa/TentarDeNovo.connect("pressed", self, "emit_signal", ["nova_tentativa_pedida"])


func mostrar(resultado: Reference, recompensa: Dictionary) -> void:
	$Caixa/Titulo.text = "VITÓRIA" if resultado.vitoria else "DERROTA"
	$Caixa/Titulo.modulate = Color(1.0, 0.85, 0.35) if resultado.vitoria else Color(1.0, 0.45, 0.4)
	var linhas := PoolStringArray([MOTIVOS[resultado.motivo], "Tempo: %d:%02d   Inimigos eliminados: %d" % [
		int(resultado.duracao) / 60, int(resultado.duracao) % 60, resultado.inimigos_eliminados], ""])
	if resultado.vitoria:
		linhas.append("%s: +%d moedas" % ["Primeira vitória" if recompensa.primeira_vitoria else "Vitória repetida", recompensa.moedas])
	else:
		linhas.append("Derrota: nenhuma moeda")
	linhas.append("Você tem %d moedas" % Campanha.perfil.moedas)
	for item in Campanha.DADOS.itens:
		var usadas: int = resultado.pocoes_usadas.get(item.id, 0)
		if usadas > 0:
			linhas.append("%s: %d usada%s, %d no estoque" % [item.nome, usadas, "s" if usadas > 1 else "", Campanha.estoque(item)])
	if recompensa.liberado != "":
		linhas.append("Estágio liberado: " + recompensa.liberado)
	elif recompensa.primeira_vitoria:
		linhas.append("Você venceu o último estágio da campanha!")
	if Campanha.falha_ao_gravar:
		linhas.append("Não foi possível gravar o progresso.")
	$Caixa/Detalhes.text = linhas.join("\n")
	$Caixa/TentarDeNovo.visible = not resultado.vitoria
	self.visible = true
	$Caixa/Continuar.grab_focus()


func fechar() -> void:
	self.visible = false
