extends Resource
# Uma habilidade: como alcança os alvos, quem são eles e o que acontece.

enum Forma { AREA_EM_VOLTA, AREA_A_FRENTE, PROJETIL }
enum Alvo { INIMIGOS, ALIADOS } # em relação a quem usa; aliados incluem quem usa

export(String) var nome := "Habilidade"
export(String, MULTILINE) var descricao := ""
export(float) var recarga := 8.0 # segundos
export(float) var tempo_conjuracao := 0.2 # segundos até o efeito acontecer
export(Forma) var forma := Forma.AREA_EM_VOLTA
export(Alvo) var alvo := Alvo.INIMIGOS
export(float) var alcance := 0.0 # pixels até o centro da área, ou do projétil
export(float) var raio := 0.0 # pixels
export(Array, Resource) var efeitos := [] # DadosEfeito
export(Resource) var projetil # DadosProjetil, na forma PROJETIL
export(Color) var cor := Color.white
export(String) var som := "" # id em dados/sons/sons.tres
export(int) var minimo_alvos_ia := 2 # a IA espera reunir tantos alvos
