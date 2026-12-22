extends Resource
# Uma habilidade: quanto custa, quem ela alcança e o que acontece.
# Distâncias em alcances, como nos atributos das unidades.

enum Forma {
	PROPRIO, # só quem usa
	EM_VOLTA, # raio em volta de quem usa
	A_DISTANCIA, # raio no inimigo mais próximo à frente, até o alcance
	PROJETIL, # sai à frente e vai até o alcance
	INVESTIDA, # avança até o primeiro inimigo à frente e atinge só ele
	MAIS_FERIDO, # o aliado com menor fração de vida, até o alcance
}
enum Alvo { INIMIGOS, ALIADOS } # em relação a quem usa; aliados incluem quem usa

# O que os níveis 2 e 3 aumentam. Nunca a duração, a área, a Mana ou a recarga.
# INTENSIDADE é a fração de DEFESA ou PROTECAO.
enum Aprimora { DANO, CURA, ESCUDO, INTENSIDADE }

const Efeito := preload("res://scripts/modelos/dados_efeito.gd")
const REGRAS := preload("res://dados/regras.tres")
const TIPOS := {
	Aprimora.DANO: [Efeito.Tipo.DANO], Aprimora.CURA: [Efeito.Tipo.CURA],
	Aprimora.ESCUDO: [Efeito.Tipo.ESCUDO], Aprimora.INTENSIDADE: [Efeito.Tipo.DEFESA, Efeito.Tipo.PROTECAO],
}

export(String) var nome := "Habilidade"
export(String, MULTILINE) var descricao := "" # {efeito}: o valor que se aprimora
export(Aprimora) var aprimora := Aprimora.DANO
export(bool) var ultimate := false # usa a barra própria, sem Mana nem recarga
export(int) var nivel_desbloqueio := 1 # do herói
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


# Cópia no nível pedido. No nível 1, ela mesma.
func aprimorada(nivel: int) -> Resource:
	if nivel <= 1:
		return self
	var copia: Resource = duplicate()
	copia.efeitos = _efeitos_melhores(efeitos, nivel)
	copia.efeitos_proprios = _efeitos_melhores(efeitos_proprios, nivel)
	return copia


func texto() -> String:
	return descricao.replace("{efeito}", ("%.1f" % (_valor_principal() * 100.0)).trim_suffix(".0").replace(".", ",") + "%")


func _valor_principal() -> float:
	for efeito in efeitos + efeitos_proprios:
		if efeito.tipo in TIPOS[aprimora]:
			return efeito.valor
	return 0.0


func _efeitos_melhores(lista: Array, nivel: int) -> Array:
	var novos := []
	for efeito in lista:
		if efeito.tipo in TIPOS[aprimora]:
			efeito = efeito.duplicate()
			efeito.valor *= REGRAS.crescimento(REGRAS.efeito_por_aprimoramento, nivel)
		novos.append(efeito)
	return novos
