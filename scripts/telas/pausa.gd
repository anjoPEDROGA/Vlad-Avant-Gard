extends CanvasLayer
# Pausa da batalha. Continua processando enquanto o resto do jogo está parado.

signal abandonada

var permitida := true

onready var _confirmacao := $Confirmacao


func _ready() -> void:
	$Caixa/Continuar.connect("pressed", self, "continuar")
	$Caixa/Abandonar.connect("pressed", self, "_perguntar")


func pausar() -> void:
	if permitida:
		get_tree().paused = true
		self.visible = true
		focar()


func continuar() -> void:
	get_tree().paused = false
	self.visible = false


func focar() -> void:
	$Caixa/Continuar.grab_focus()


func _perguntar() -> void:
	_confirmacao.perguntar("Abandonar conta como derrota.\nAs poções usadas não voltam.", "Abandonar", self, "_abandonar")


func _abandonar() -> void:
	continuar()
	emit_signal("abandonada")


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("pausar") and not evento.is_echo():
		get_tree().set_input_as_handled()
		if self.visible:
			continuar()
		else:
			pausar()
