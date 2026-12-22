extends Resource
# Regras gerais do combate, iguais para todos. Os valores ficam em
# dados/regras.tres e vêm de docs/estrutura-do-jogo.md.

# Conversão das unidades das regras para a tela.
export(float) var pixels_por_alcance := 60.0
export(float) var pixels_por_movimento := 70.0 # por segundo

# Dano = ATK x multiplicador x K / (K + DEF do alvo).
export(float) var k_base := 100.0
export(float) var k_por_nivel := 0.05 # do valor base, por nível do atacante
export(float) var defesa_por_nivel := 0.05 # do valor base

# Só dos heróis, sobre o valor base. Tropas seguem a escala do estágio.
export(float) var vida_por_nivel := 0.08
export(float) var ataque_por_nivel := 0.07
export(float) var regeneracao_por_nivel := 0.02

export(float) var escala_por_estagio := 0.05 # vida e ATK inimigos, fortalezas e renda
export(int) var estagios_da_regiao := 36
export(int) var nivel_maximo := 30

export(float) var mana_maxima := 100.0
export(float) var carga_em_combate := 2.0 # % da Ultimate por segundo
export(float) var duracao_do_combate := 3.0 # segundos após causar ou sofrer dano

export(float) var ouro_por_segundo := 4.0
export(float) var ouro_inimigo_por_segundo := 5.0
export(float) var ouro_por_abate := 0.4 # do custo da unidade

# Tropas: estrelas dadas por chefes. A última do Tier promove em vez de somar.
export(int) var estrelas_por_tier := 5
export(int) var maximo_de_estrelas := 9 # um chefe por área da região
export(float) var estrela_vida_e_ataque := 0.12
export(float) var estrela_velocidade := 0.02
export(float) var promocao_vida_e_ataque := 0.3
export(float) var promocao_velocidade := 0.05
export(float) var promocao_defesa := 0.2
# Desconto por categoria, vendido na loja: total em % e o preço de cada passo.
export(Array, int) var descontos_de_tropa := [5, 10]
export(Array, int) var custos_dos_descontos := [600, 1200]

# Elites, sobre a tropa comum.
export(float) var elite_vida := 2.5
export(float) var elite_ataque := 1.5
export(float) var elite_custo := 2.5
export(int) var elite_ouro := 3
export(float) var elite_tamanho := 1.2 # do desenho
export(float) var elite_defesa_blindado := 2.0
export(float) var elite_movimento_veloz := 1.5
export(float) var elite_explosao := 2.0
export(float) var elite_explosao_raio := 1.5
export(Resource) var elite_aura # DadosEfeito
export(float) var elite_aura_raio := 3.0

export(float) var chefe_entra_com := 0.5 # fração da vida da fortaleza inimiga
export(float) var renda_com_chefe := 0.0 # parte do inimigo, enquanto o chefe está em campo
export(int) var moedas_do_chefe := 3 # multiplica a primeira vitória

# XP: para subir do nível n, base + extra x (n - 1).
export(int) var xp_para_subir_base := 100
export(int) var xp_para_subir_extra := 40
# Recompensas da primeira vitória. A repetição paga uma fração delas.
export(int) var xp_base := 52
export(int) var xp_por_estagio := 26
export(int) var moedas_base := 100
export(int) var moedas_por_estagio := 10 # a partir do segundo
export(float) var fracao_da_repeticao := 0.25
export(float) var bonus_para_alcancar := 0.5 # XP extra abaixo do nível do protagonista

# Habilidades: efeito a mais por nível e o preço de cada um, do 2 em diante.
export(float) var efeito_por_aprimoramento := 0.1
export(Array, int) var custos_do_aprimoramento := [400, 800]

export(float) var reducao_por_mapa := 0.03 # das recargas; ainda não há mapas


func crescimento(por_nivel: float, qual: int) -> float:
	return 1.0 + por_nivel * (qual - 1)


# Total acumulado desde o nível 1.
func xp_do_nivel(qual: int) -> int:
	var degraus := qual - 1
	return degraus * xp_para_subir_base + xp_para_subir_extra * degraus * (degraus - 1) / 2


func xp_maxima() -> int:
	return xp_do_nivel(nivel_maximo)


func nivel_com_xp(xp: int) -> int:
	var qual := 1
	while qual < nivel_maximo and xp >= xp_do_nivel(qual + 1):
		qual += 1
	return qual


func xp_da_vitoria(estagio: int, primeira: bool) -> int:
	return _recompensa(xp_base + xp_por_estagio * estagio, primeira)


# Repetir não leva o múltiplo do chefe.
func moedas_da_vitoria(estagio: int, primeira: bool, com_chefe := false) -> int:
	var normais := moedas_base + moedas_por_estagio * (estagio - 1)
	return _recompensa(normais * moedas_do_chefe if com_chefe and primeira else normais, primeira)


func ouro_do_abate(dados: Resource) -> int:
	return dados.ouro_ao_morrer if dados.ouro_ao_morrer >= 0 else int(round(dados.custo * ouro_por_abate))


# --- estrelas das tropas; `total` conta todas, também as que promoveram ---

func tier(total: int) -> int:
	return 1 + total / estrelas_por_tier


func estrelas_no_tier(total: int) -> int:
	return total % estrelas_por_tier


# Frações somadas sobre o valor-base.
func bonus_das_estrelas(total: int) -> Dictionary:
	var promocoes := total / estrelas_por_tier
	var comuns := total - promocoes
	return {
		"vida_e_ataque": comuns * estrela_vida_e_ataque + promocoes * promocao_vida_e_ataque,
		"velocidade": comuns * estrela_velocidade + promocoes * promocao_velocidade,
		"defesa": promocoes * promocao_defesa,
	}


func _recompensa(cheia: int, primeira: bool) -> int:
	return cheia if primeira else int(round(cheia * fracao_da_repeticao))


# XP recebida por quem tem `atual` e está atrás de um protagonista de nível
# `alvo`. O bônus vale só até alcançar esse nível; o resto vem sem bônus.
func xp_de_quem_alcanca(ganho: int, atual: int, alvo: int) -> int:
	var falta := xp_do_nivel(alvo) - atual
	if falta <= 0:
		return ganho
	var com_bonus := ganho * (1.0 + bonus_para_alcancar)
	if com_bonus <= falta:
		return int(round(com_bonus))
	return falta + int(round(ganho - falta / (1.0 + bonus_para_alcancar)))


func nivel_maximo_da_habilidade() -> int:
	return custos_do_aprimoramento.size() + 1


func k(nivel: int) -> float:
	return k_base * crescimento(k_por_nivel, nivel)


func defesa(base: float, nivel: int) -> float:
	return base * crescimento(defesa_por_nivel, nivel)


func escala(estagio: int) -> float:
	return 1.0 + escala_por_estagio * (estagio - 1)


# De 1, no primeiro estágio, ao nível máximo, no último da região.
func nivel(estagio: int) -> int:
	return 1 + int(round((estagio - 1) * (nivel_maximo - 1) / float(estagios_da_regiao - 1)))
