extends Reference
# Textos, figura e barra de XP dos heróis, comuns às telas.

const REGRAS := preload("res://dados/regras.tres")
const Habilidades := preload("res://scripts/batalha/habilidades.gd")
const QUADRO_PARADO := 12
const LINHAS_DO_ATLAS := preload("res://scripts/batalha/unidade.gd").LINHAS_DO_ATLAS


static func numero(valor: float) -> String:
	return ("%.1f" % valor).trim_suffix(".0").replace(".", ",")


static func atributos(dados: Resource) -> String:
	return "Vida: %d      ATK: %s      DEF: %s\nMana: %s por segundo\nAtaques: %s por segundo\nAlcance: %s      Movimento: %s" % [
		dados.vida_no_nivel(dados.nivel), numero(dados.ataque_no_nivel(dados.nivel)), numero(REGRAS.defesa(dados.defesa, dados.nivel)),
		numero(dados.regeneracao_no_nivel(dados.nivel)), numero(dados.ataques_por_segundo), numero(dados.alcance), numero(dados.movimento_protagonista)]


# Uma linha por atributo, com o bônus das estrelas quando há.
static func tropa(base: Resource, dados: Resource, bonus: Dictionary) -> String:
	var linhas := PoolStringArray()
	linhas.append("Vida: %s%s" % [numero(dados.vida_maxima), _bonus(bonus.vida_e_ataque)])
	linhas.append("%s: %s%s" % ["Cura" if base.curandeiro else "ATK", numero(dados.ataque), _bonus(bonus.vida_e_ataque)])
	linhas.append("DEF: %s%s" % [numero(dados.defesa), _bonus(bonus.defesa)])
	linhas.append("%s por segundo: %s%s" % ["Curas" if base.curandeiro else "Ataques", ("%.2f" % dados.ataques_por_segundo).replace(".", ","), _bonus(bonus.velocidade)])
	linhas.append("Alcance: %s     Movimento: %s" % [numero(dados.alcance), numero(dados.movimento)])
	linhas.append("Custo: %d de ouro%s" % [dados.custo, " (antes %d)" % base.custo if dados.custo != base.custo else ""])
	return linhas.join("\n")


static func _bonus(fracao: float) -> String:
	return "" if fracao <= 0.0 else "  (+%d%%)" % round(fracao * 100.0)


# Um atributo por linha, com o valor do próximo nível.
static func atributos_e_proximo(dados: Resource) -> String:
	var colunas := []
	for nivel in [dados.nivel, dados.nivel + 1]:
		colunas.append([str(dados.vida_no_nivel(nivel)), numero(dados.ataque_no_nivel(nivel)),
			numero(REGRAS.defesa(dados.defesa, nivel)), "%.2f" % dados.regeneracao_no_nivel(nivel)])
	var linhas := PoolStringArray()
	var nomes := ["Vida", "ATK", "DEF", "Mana por segundo"]
	for i in nomes.size():
		var linha := "%s: %s" % [nomes[i], colunas[0][i].replace(".", ",")]
		if dados.nivel < REGRAS.nivel_maximo:
			linha += "   (nível %d: %s)" % [dados.nivel + 1, colunas[1][i].replace(".", ",")]
		linhas.append(linha)
	linhas.append("Ataques por segundo: %s     Alcance: %s     Movimento: %s" % [
		numero(dados.ataques_por_segundo), numero(dados.alcance), numero(dados.movimento_protagonista)])
	return linhas.join("\n")


# Custo e recarga de verdade, já com as reduções.
static func custo(dados: Resource, indice: int) -> String:
	var habilidade: Resource = dados.habilidades[indice]
	if habilidade.ultimate:
		return "Ultimate"
	return "%d de Mana, %s s" % [habilidade.mana, numero(Habilidades.new(dados, dados.nivel).recarga_total(indice))]


static func nome_e_estado(habilidade: Resource, nivel_do_heroi: int, nivel: int) -> String:
	if nivel_do_heroi < habilidade.nivel_desbloqueio:
		return "%s: bloqueada até o nível %d" % [habilidade.nome, habilidade.nivel_desbloqueio]
	return "%s: nível %d de %d" % [habilidade.nome, nivel, REGRAS.nivel_maximo_da_habilidade()]


static func mostrar_figura(figura: Sprite, dados: Resource) -> void:
	figura.texture = dados.textura
	figura.hframes = 8
	figura.vframes = LINHAS_DO_ATLAS
	figura.frame = dados.linha_atlas * 8 + QUADRO_PARADO


# XP dentro do nível atual.
static func mostrar_xp(barra: ProgressBar, xp: int) -> void:
	var nivel: int = REGRAS.nivel_com_xp(xp)
	var maximo: bool = nivel >= REGRAS.nivel_maximo
	var inicio: int = REGRAS.xp_do_nivel(nivel)
	barra.max_value = 1 if maximo else REGRAS.xp_do_nivel(nivel + 1) - inicio
	barra.value = 1 if maximo else xp - inicio
	barra.get_node("Valor").text = "Nível máximo" if maximo else "%d / %d de XP" % [xp - inicio, barra.max_value]
