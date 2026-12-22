extends "res://scripts/modelos/dados_unidade.gd"
# Classe de herói: o padrão que os heróis dela seguem. A batalha recebe cópias
# feitas por DadosHeroi.em_batalha, já com o herói e o nível.

const REGRAS := preload("res://dados/regras.tres")

export(String) var id := "" # gravado nos salvamentos: não mude sem migração
export(String, MULTILINE) var descricao := ""
export(float) var movimento_protagonista := 2.0
export(float) var espera_recrutamento := 30.0 # segundos após morrer como aliado

# Só nas cópias.
var heroi: Resource # DadosHeroi
var nivel := 1


func vida_no_nivel(qual: int) -> float:
	return round(vida_maxima * REGRAS.crescimento(REGRAS.vida_por_nivel, qual))


func ataque_no_nivel(qual: int) -> float:
	return ataque * REGRAS.crescimento(REGRAS.ataque_por_nivel, qual)


func regeneracao_no_nivel(qual: int) -> float:
	return regeneracao_mana * REGRAS.crescimento(REGRAS.regeneracao_por_nivel, qual)
