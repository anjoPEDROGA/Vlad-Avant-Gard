extends Control
# Pergunta de sim ou não. O foco começa em Cancelar.

var _alvo: Object
var _metodo := ""
var _argumentos := []


func _ready() -> void:
	$Caixa/Sim.connect("pressed", self, "_responder", [true])
	$Caixa/Nao.connect("pressed", self, "_responder", [false])


# Chama `metodo` em `alvo` só se a resposta for sim.
func perguntar(texto: String, sim: String, alvo: Object, metodo: String, argumentos := []) -> void:
	_alvo = alvo
	_metodo = metodo
	_argumentos = argumentos
	$Caixa/Texto.text = texto
	$Caixa/Sim.text = sim
	visible = true
	$Caixa/Nao.grab_focus()


func _responder(sim: bool) -> void:
	visible = false
	if sim:
		_alvo.callv(_metodo, _argumentos)
	elif _alvo.has_method("focar"):
		_alvo.focar()


func _input(evento: InputEvent) -> void:
	if visible and evento.is_action_pressed("ui_cancel"):
		get_tree().set_input_as_handled()
		_responder(false)
