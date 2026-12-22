extends Resource
# Poção do protagonista, paga com o ouro da batalha.

export(String) var id := ""
export(String) var nome := "Item"
export(String, MULTILINE) var descricao := ""
export(Array, Resource) var efeitos := [] # DadosEfeito
export(Color) var cor := Color.white
export(int) var ouro := 0
export(float) var recarga := 30.0 # segundos
export(int) var maximo_por_batalha := 2
