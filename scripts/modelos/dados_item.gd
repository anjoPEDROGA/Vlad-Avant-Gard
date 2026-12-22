extends Resource
# Item consumível usado pelo herói do jogador durante a batalha.

export(String) var nome := "Item"
export(String, MULTILINE) var descricao := ""
export(Array, Resource) var efeitos := [] # DadosEfeito
export(Color) var cor := Color.white
