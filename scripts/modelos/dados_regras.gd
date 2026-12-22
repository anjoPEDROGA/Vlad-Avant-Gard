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

export(float) var escala_por_estagio := 0.05 # vida e ATK inimigos, fortalezas e renda
export(int) var estagios_da_regiao := 36
export(int) var nivel_maximo := 30

export(float) var mana_maxima := 100.0
export(float) var carga_em_combate := 2.0 # % da Ultimate por segundo
export(float) var duracao_do_combate := 3.0 # segundos após causar ou sofrer dano

export(float) var ouro_por_segundo := 4.0
export(float) var ouro_inimigo_por_segundo := 5.0
export(float) var ouro_por_abate := 0.4 # do custo da unidade


func k(nivel: int) -> float:
	return k_base * (1.0 + k_por_nivel * (nivel - 1))


func defesa(base: float, nivel: int) -> float:
	return base * (1.0 + defesa_por_nivel * (nivel - 1))


func escala(estagio: int) -> float:
	return 1.0 + escala_por_estagio * (estagio - 1)


# De 1, no primeiro estágio, ao nível máximo, no último da região.
func nivel(estagio: int) -> int:
	return 1 + int(round((estagio - 1) * (nivel_maximo - 1) / float(estagios_da_regiao - 1)))
