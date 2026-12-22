extends "res://scripts/modelos/dados_unidade.gd"
# Classe de herói. Serve ao herói do jogador e ao herói aliado.

export(String) var id := "" # gravado nos salvamentos: não mude depois
export(String, MULTILINE) var descricao := ""
export(float) var espera_recrutamento := 20.0 # segundos após morrer como aliado
