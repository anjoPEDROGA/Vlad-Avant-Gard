extends "res://scripts/telas/comandos_batalha.gd"
# Batalha da campanha: pede o pedido à Campanha e devolve o resultado a ela.

var _pedido: Reference

onready var _pausa := $Pausa
onready var _resultado := $Resultado


func _ready() -> void:
	_ligar_hud()
	_hud.preparar_para_campanha()
	_pausa.connect("abandonada", self, "_ao_abandonar")
	_resultado.connect("continuar_pedido", Navegacao, "ir_para", ["campanha"])
	_resultado.connect("nova_tentativa_pedida", self, "iniciar")
	iniciar()


func iniciar() -> void:
	_resultado.fechar()
	_pedido = Campanha.montar_pedido()
	_abrir_batalha(_pedido)
	batalha.connect("encerrada", self, "_ao_encerrar")
	_pausa.permitida = true


func _ao_abandonar() -> void:
	batalha.abandonar()


# O progresso é gravado antes de aparecer: fechar o jogo aqui não o perde
# nem o repete.
func _ao_encerrar(resultado: Reference) -> void:
	_pausa.permitida = false
	_resultado.mostrar(resultado, Campanha.aplicar_resultado(_pedido, resultado))


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_pressed() and not evento.is_echo() and batalha.resultado == null:
		_comandar(evento)
