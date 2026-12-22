extends HBoxContainer
# Fileira com os heróis desbloqueados. Só avisa qual foi escolhido.

signal escolhido(id)

var _ids := []


# `marcado`: id do herói destacado.
func atualizar(marcado: String) -> void:
	var herois: Array = Campanha.herois()
	while get_child_count() < herois.size():
		var botao := Button.new()
		botao.name = "Heroi%d" % (get_child_count() + 1)
		botao.toggle_mode = true
		botao.clip_text = true
		botao.size_flags_horizontal = SIZE_EXPAND_FILL
		botao.connect("pressed", self, "_escolher", [get_child_count()])
		add_child(botao)
	_ids.clear()
	for i in herois.size():
		var id: String = herois[i].id
		_ids.append(id)
		get_child(i).pressed = id == marcado
		get_child(i).text = "%s, %s\nNível %d%s" % [herois[i].nome, herois[i].classe.nome, Campanha.perfil.nivel(id),
			"  (protagonista)" if id == Campanha.perfil.protagonista else ""]


func focar(marcado: String) -> void:
	get_child(int(max(0, _ids.find(marcado)))).grab_focus()


func _escolher(indice: int) -> void:
	emit_signal("escolhido", _ids[indice])
