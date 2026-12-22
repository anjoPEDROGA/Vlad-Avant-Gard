extends "res://scripts/modelos/dados_unidade.gd"
# Classe de herói. Serve ao protagonista e ao herói aliado.

export(String) var id := "" # gravado nos salvamentos: não mude sem migração
export(String, MULTILINE) var descricao := ""
export(float) var movimento_protagonista := 2.0
export(float) var espera_recrutamento := 30.0 # segundos após morrer como aliado
