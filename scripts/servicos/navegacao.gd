extends Node
# Serviço global: único lugar que conhece os caminhos das telas.

const TELAS := {
	"menu": "res://cenas/telas/menu.tscn",
	"campanha": "res://cenas/telas/campanha.tscn",
	"carregamento": "res://cenas/telas/carregamento.tscn",
	"batalha": "res://cenas/telas/batalha_campanha.tscn",
}


func ir_para(tela: String) -> void:
	get_tree().paused = false
	var erro := get_tree().change_scene(TELAS[tela])
	if erro != OK:
		push_error("Não foi possível abrir a tela %s (erro %d)" % [tela, erro])


# Para quem já carregou a cena em segundo plano.
func mostrar(cena: PackedScene) -> void:
	get_tree().paused = false
	var erro := get_tree().change_scene_to(cena)
	if erro != OK:
		push_error("Não foi possível mostrar a tela (erro %d)" % erro)
