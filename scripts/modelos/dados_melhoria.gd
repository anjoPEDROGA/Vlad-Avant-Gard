extends Resource
# Melhoria permanente do herói, comprada com moedas.

enum Atributo { VIDA, DANO, RECARGA }

export(String) var id := "" # gravado nos salvamentos: não mude depois
export(String) var nome := "Melhoria"
export(String, MULTILINE) var descricao := ""
export(Atributo) var atributo := Atributo.VIDA
export(float) var por_nivel := 0.08 # 0.08 = 8% do valor original por nível
export(Array, int) var custos := [] # um por nível; o tamanho é o nível máximo


func fator(nivel: int) -> float:
	return 1.0 + por_nivel * nivel
