extends Resource
# Regras de um estágio. Um estágio novo é um novo arquivo .tres com este script.

export(String) var id := "" # gravado nos salvamentos: não mude depois
export(String) var nome := "Estágio"
export(String, MULTILINE) var descricao := ""
export(float) var largura_campo := 2400.0

# Moedas permanentes. Nada têm a ver com o ouro da batalha.
export(int) var recompensa_primeira := 0
export(int) var recompensa_repetida := 0

# Tons multiplicados sobre o cenário provisório.
export(Color) var cor_ceu := Color.white
export(Color) var cor_morros := Color.white
export(Color) var cor_chao := Color.white

export(float) var vida_fortaleza_jogador := 1500.0
export(float) var vida_fortaleza_inimiga := 1500.0
export(bool) var morte_do_heroi_derrota := true

export(int) var ouro_inicial := 150
# Único ponto de configuração do limite: soma herói, soldados e inimigos.
export(int) var limite_unidades := 64

export(Resource) var heroi # DadosClasse sugerida ao jogador
export(Array, Resource) var herois := [] # DadosClasse: escolha do jogador e aliados
export(int) var maximo_herois_aliados := 3 # simultâneos
export(float) var fator_vida_heroi_aliado := 0.5 # sobre a vida da classe
export(Array, Resource) var recrutaveis := [] # DadosUnidade

export(Array, Resource) var pocoes := [] # DadosItem
export(Array, int) var quantidade_pocoes := [] # na mesma ordem de pocoes
export(int) var limite_projeteis := 48 # simultâneos

# Ondas de inimigos. Os tipos se alternam na ordem da lista.
export(Array, Resource) var inimigos := [] # DadosUnidade
export(int) var maximo_inimigos := 30 # simultâneos; menor que limite_unidades
export(float) var primeira_onda := 3.0 # segundos
export(float) var intervalo_ondas := 8.0 # segundos
export(int) var inimigos_por_onda := 1
export(int) var ondas_para_crescer := 4 # a cada N ondas, +1 inimigo por onda
