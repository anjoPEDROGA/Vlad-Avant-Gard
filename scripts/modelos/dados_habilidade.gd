extends Resource
# Uma habilidade: quanto custa, quem ela alcança e o que acontece.
# Distâncias em alcances, como nos atributos das unidades.

enum Forma {
	PROPRIO, # só quem usa
	EM_VOLTA, # raio em volta de quem usa
	A_DISTANCIA, # raio no inimigo mais próximo à frente, até o alcance
	PROJETIL, # sai à frente e vai até o alcance
	INVESTIDA, # todos no caminho à frente, até o alcance
	MAIS_FERIDO, # o aliado com menor fração de vida, até o alcance
}
enum Alvo { INIMIGOS, ALIADOS } # em relação a quem usa; aliados incluem quem usa

export(String) var nome := "Habilidade"
export(String, MULTILINE) var descricao := ""
export(bool) var ultimate := false # usa a barra própria, sem Mana nem recarga
export(int) var nivel_desbloqueio := 1 # ainda sem efeito: os níveis chegam depois
export(float) var mana := 0.0
export(float) var recarga := 0.0 # segundos
export(float) var tempo_conjuracao := 0.2 # segundos até o efeito acontecer
export(Forma) var forma := Forma.EM_VOLTA
export(Alvo) var alvo := Alvo.INIMIGOS
export(float) var alcance := 0.0
export(float) var raio := 0.0 # da área ou da explosão do projétil
export(int) var ondas := 1 # repetições no mesmo lugar
export(float) var intervalo_ondas := 0.0 # segundos
export(float) var deslocamento := 0.0 # de quem usa; negativo vai para trás
export(Array, Resource) var efeitos := [] # DadosEfeito, nos alvos
export(Array, Resource) var efeitos_proprios := [] # DadosEfeito, em quem usa
export(bool) var exige_alvo := false # sem ninguém para atingir, não é gasta
export(Resource) var projetil # DadosProjetil, na forma PROJETIL
export(Color) var cor := Color.white
export(String) var som := "" # id em dados/sons/sons.tres
export(int) var minimo_alvos_ia := 2 # a IA espera reunir tantos alvos
