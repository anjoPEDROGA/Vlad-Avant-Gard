extends Resource
# Um efeito de habilidade, projétil ou poção. Vários podem ser combinados.

enum Tipo { DANO, CURA, REFORCO, LENTIDAO, ESCUDO }

export(Tipo) var tipo := Tipo.DANO
# DANO, CURA e ESCUDO: pontos de vida. REFORCO e LENTIDAO: multiplicador de
# dano e de velocidade (1.4 = 40% a mais; 0.5 = metade).
export(float) var valor := 10.0
export(float) var duracao := 0.0 # segundos; só para reforço, lentidão e escudo
