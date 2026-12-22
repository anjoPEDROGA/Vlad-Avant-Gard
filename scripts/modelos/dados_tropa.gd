extends "res://scripts/modelos/dados_unidade.gd"
# Tropa comum: uma por categoria e por lado. As versões com estrelas e as de
# elite são cópias feitas aqui, sempre a partir dos valores-base.

const REGRAS := preload("res://dados/regras.tres")
const CATEGORIAS := ["leve", "pesada", "projeteis", "curandeiro"]
const DESCRICAO := {
	Caracteristica.BLINDADO: "blindado", Caracteristica.VELOZ: "veloz",
	Caracteristica.EXPLOSIVO: "explosivo", Caracteristica.FORTALECEDOR: "fortalecedor",
}
# Símbolo sobre a barra e o que fazer, para as telas.
const EXPLICACAO := {
	Caracteristica.BLINDADO: "Escudo: tem a defesa dobrada.",
	Caracteristica.VELOZ: "Setas para o lado: anda 50% mais rápido.",
	Caracteristica.EXPLOSIVO: "Bomba: explode ao morrer. Afaste-se.",
	Caracteristica.FORTALECEDOR: "Seta para cima: aumenta o ataque dos vizinhos. Mate primeiro.",
}

export(String) var categoria := "" # gravada nos salvamentos: não mude sem migração


# Como ela entra em batalha pelo jogador. `desconto` em porcentagem.
func evoluida(estrelas: int, desconto := 0) -> Resource:
	var dados := duplicate()
	var bonus: Dictionary = REGRAS.bonus_das_estrelas(estrelas)
	dados.vida_maxima = vida_maxima * (1.0 + bonus.vida_e_ataque)
	dados.ataque = ataque * (1.0 + bonus.vida_e_ataque)
	dados.ataques_por_segundo = ataques_por_segundo * (1.0 + bonus.velocidade)
	dados.defesa = defesa * (1.0 + bonus.defesa)
	dados.custo = custo * (100 - desconto) / 100 # arredonda a favor de quem joga
	return dados


func de_elite(qual: int) -> Resource:
	var dados := duplicate()
	dados.nome = "Elite %s (%s)" % [DESCRICAO[qual], nome]
	dados.caracteristica = qual
	dados.vida_maxima = vida_maxima * REGRAS.elite_vida
	dados.ataque = ataque * REGRAS.elite_ataque
	dados.custo = int(round(custo * REGRAS.elite_custo))
	dados.ouro_ao_morrer = REGRAS.ouro_do_abate(self) * REGRAS.elite_ouro
	dados.escala = escala * REGRAS.elite_tamanho
	match qual:
		Caracteristica.BLINDADO:
			dados.defesa = defesa * REGRAS.elite_defesa_blindado
		Caracteristica.VELOZ:
			dados.movimento = movimento * REGRAS.elite_movimento_veloz
		Caracteristica.EXPLOSIVO:
			dados.explosao = REGRAS.elite_explosao
			dados.explosao_raio = REGRAS.elite_explosao_raio
		Caracteristica.FORTALECEDOR:
			dados.aura = REGRAS.elite_aura
			dados.aura_raio = REGRAS.elite_aura_raio
	return dados
