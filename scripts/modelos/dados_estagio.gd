extends Resource
# Regras de um estágio. Um estágio novo é um novo arquivo .tres com este script.

const REGRAS := preload("res://dados/regras.tres")

export(String) var id := "" # gravado nos salvamentos: não mude depois
export(int) var numero := 1 # na região; define a escala e o nível das tropas
export(String) var nome := "Estágio"
export(String, MULTILINE) var descricao := ""
export(float) var largura_campo := 2400.0

# Tons multiplicados sobre o cenário provisório.
export(Color) var cor_ceu := Color.white
export(Color) var cor_morros := Color.white
export(Color) var cor_chao := Color.white

export(String) var area := "" # mapa e área, como "1-1"

# Antes da escala do estágio e da dificuldade.
export(float) var vida_fortaleza_jogador := 3000.0
export(float) var vida_fortaleza_inimiga := 2000.0
export(bool) var morte_do_heroi_derrota := true

export(int) var ouro_inicial := 150
# Único ponto de configuração do limite: soma heróis, tropas, inimigos e chefe.
export(int) var limite_unidades := 64

# Só na batalha de teste. Na campanha, os heróis vêm do perfil.
export(Resource) var heroi # DadosClasse
export(Array, Resource) var herois := [] # DadosClasse
export(int) var maximo_herois_aliados := 4 # simultâneos
export(Array, Resource) var recrutaveis := [] # DadosUnidade
export(Array, Resource) var pocoes := [] # DadosItem
export(int) var limite_projeteis := 48 # simultâneos

# O inimigo junta ouro e compra estas tropas, uma após a outra, em ciclo.
export(Array, Resource) var inimigos := [] # DadosUnidade
export(int) var maximo_inimigos := 30 # simultâneos; menor que limite_unidades
export(Array, Resource) var elites := [] # DadosElite, também em ciclo
export(int) var elite_a_cada := 0 # compras; 0 desliga
export(Resource) var chefe # DadosChefe; protege a fortaleza inimiga enquanto vive

# Dificuldade, por cima da escala.
export(float) var dificuldade_fortaleza := 1.0
export(float) var dificuldade_ouro := 1.0 # renda do inimigo
export(float) var dificuldade_ataque := 1.0 # ATK de tudo o que é do inimigo


func escala() -> float:
	return REGRAS.escala(numero)


func nivel() -> int:
	return REGRAS.nivel(numero)


# Moedas permanentes: nada têm a ver com o ouro da batalha.
func moedas(primeira_vitoria: bool) -> int:
	return REGRAS.moedas_da_vitoria(numero, primeira_vitoria, chefe != null)


# O que falta receber quem venceu este estágio antes de haver chefe nele.
func diferenca_do_chefe() -> int:
	return moedas(true) - REGRAS.moedas_da_vitoria(numero, true)


func xp(primeira_vitoria: bool) -> int:
	return REGRAS.xp_da_vitoria(numero, primeira_vitoria)


func vida_da_fortaleza(inimiga: bool) -> float:
	return round((vida_fortaleza_inimiga * dificuldade_fortaleza if inimiga else vida_fortaleza_jogador) * escala())


func renda_inimiga() -> float:
	return REGRAS.ouro_inimigo_por_segundo * escala() * dificuldade_ouro


func elites_prontos() -> Array:
	var lista := []
	for elite in elites:
		lista.append(elite.dados())
	return lista
