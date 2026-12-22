extends Resource
# Item consumível usado pelo herói do jogador durante a batalha.

export(String) var id := "" # gravado nos salvamentos: não mude depois
export(String) var nome := "Item"
export(String, MULTILINE) var descricao := ""
export(Array, Resource) var efeitos := [] # DadosEfeito
export(Color) var cor := Color.white
export(int) var preco := 0 # moedas
export(int) var maximo_no_estoque := 9
export(int) var maximo_por_batalha := 3
