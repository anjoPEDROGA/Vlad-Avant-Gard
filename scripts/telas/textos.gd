extends Reference
# Textos de atributos e habilidades, comuns às telas.


static func numero(valor: float) -> String:
	return ("%.1f" % valor).trim_suffix(".0").replace(".", ",")


static func atributos(classe: Resource) -> String:
	return "Vida: %d      ATK: %s      DEF: %s\nMana: %s por segundo\nAtaques: %s por segundo\nAlcance: %s      Movimento: %s" % [
		classe.vida_maxima, numero(classe.ataque), numero(classe.defesa), numero(classe.regeneracao_mana),
		numero(classe.ataques_por_segundo), numero(classe.alcance), numero(classe.movimento_protagonista)]


# `recarga`: a de verdade, já com as reduções.
static func custo(habilidade: Resource, recarga: float) -> String:
	if habilidade.ultimate:
		return "Ultimate"
	return "%d de Mana, %s s" % [habilidade.mana, numero(recarga)]
