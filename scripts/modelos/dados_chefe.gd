extends "res://scripts/modelos/dados_unidade.gd"
# Chefe de fim de área. A mecânica é a investida anunciada: para, avisa e
# atravessa uma distância fixa, atingindo quem estiver no trajeto.

export(String) var id := "" # gravado nos salvamentos: não mude sem migração
export(String) var titulo := ""
export(String, MULTILINE) var historia := ""

export(float) var investida_intervalo := 10.0 # segundos entre um aviso e o próximo
export(float) var investida_aviso := 1.5
export(float) var investida_dano := 2.0 # multiplicador do ATK
export(float) var investida_distancia := 5.0 # em alcances
export(float) var investida_velocidade := 400.0 # pixels por segundo


func nome_completo() -> String:
	return "%s, %s" % [nome, titulo]
