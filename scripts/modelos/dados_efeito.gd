extends Resource
# Um efeito de habilidade ou poção. Vários podem ser combinados.

enum Tipo { DANO, CURA, ESCUDO, LENTIDAO, DEFESA, PROTECAO, PROVOCACAO, EMPURRAO, CURA_DO_MAXIMO, MANA, ATAQUE }

export(Tipo) var tipo := Tipo.DANO
# DANO, CURA e ESCUDO: multiplicador do ATK de quem usa (1.5 = 150%).
# LENTIDAO, DEFESA, PROTECAO e ATAQUE: fração (0.4 = 40%). PROTECAO reduz o dano recebido.
# EMPURRAO: distância, em alcances. CURA_DO_MAXIMO: fração da vida. MANA: pontos.
export(float) var valor := 1.0
export(float) var duracao := 0.0 # segundos; só para o que dura
