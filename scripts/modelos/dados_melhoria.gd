extends Resource
# Melhoria permanente do herói, comprada com moedas.

enum Atributo { VIDA, ATAQUE, RECARGA }

export(String) var id := "" # gravado nos salvamentos: não mude depois
export(String) var nome := "Melhoria"
export(String, MULTILINE) var descricao := ""
export(Atributo) var atributo := Atributo.VIDA
export(float) var por_nivel := 0.08 # 0.08 = 8% do valor original por nível; na RECARGA, soma ao CDR
export(Array, int) var custos := [] # um por nível; o tamanho é o nível máximo


func bonus(nivel: int) -> float:
	return por_nivel * nivel
