extends Resource
# Regras de um estágio. Um estágio novo é um novo arquivo .tres com este script.

export(String) var nome := "Estágio"
export(float) var largura_campo := 2400.0

export(float) var vida_fortaleza_jogador := 1500.0
export(float) var vida_fortaleza_inimiga := 1500.0
export(bool) var morte_do_heroi_derrota := true

export(int) var ouro_inicial := 150
# Único ponto de configuração do limite: soma herói, soldados e inimigos.
export(int) var limite_unidades := 64

export(Resource) var heroi # DadosUnidade
export(Array, Resource) var recrutaveis := [] # DadosUnidade

# Ondas de inimigos. Os tipos se alternam na ordem da lista.
export(Array, Resource) var inimigos := [] # DadosUnidade
export(int) var maximo_inimigos := 30 # simultâneos; menor que limite_unidades
export(float) var primeira_onda := 3.0 # segundos
export(float) var intervalo_ondas := 8.0 # segundos
export(int) var inimigos_por_onda := 1
export(int) var ondas_para_crescer := 4 # a cada N ondas, +1 inimigo por onda
