extends Resource
# Tudo o que a campanha oferece. Um herói ou estágio novo entra aqui.

export(Array, Resource) var classes := [] # DadosClasse
export(Array, Resource) var estagios := [] # DadosEstagio, na ordem de liberação
export(Array, Resource) var herois := [] # DadosHeroi, também os que ainda não foram desbloqueados
export(Array, Resource) var tropas := [] # DadosTropa do jogador, uma por categoria
export(Resource) var lore # DadosLore
export(int) var moedas_iniciais := 0


# Procura por id em uma das listas acima.
static func buscar(lista: Array, id) -> Resource:
	for dados in lista:
		if dados.id == id:
			return dados
	return null
