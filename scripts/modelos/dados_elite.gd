extends Resource
# Um elite que o estágio pode mandar: qual tropa e o que ela tem de especial.

const Tropa := preload("res://scripts/modelos/dados_tropa.gd")

export(Resource) var tropa # DadosTropa
export(Tropa.Caracteristica) var caracteristica := Tropa.Caracteristica.BLINDADO


func dados() -> Resource:
	return tropa.de_elite(caracteristica)
