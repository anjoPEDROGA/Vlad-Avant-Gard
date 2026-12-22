extends "res://scripts/telas/comandos_batalha.gd"
# Batalha de teste, fora da campanha: escolha de classe, batalha e HUD.
# Abre por linha de comando e nos testes; não usa perfil nem moedas.

export(Resource) var estagio # DadosEstagio

var classe: Resource # DadosClasse; vazia abre a escolha

onready var _escolha := $EscolhaDeClasse


func _ready() -> void:
	_ligar_hud()
	_hud.connect("reinicio_pedido", self, "reiniciar")
	_hud.connect("troca_de_classe_pedida", self, "escolher_classe")
	_escolha.connect("classe_escolhida", self, "_ao_escolher_classe")
	if classe == null:
		escolher_classe()
	else:
		reiniciar()


func escolher_classe() -> void:
	_descartar_batalha()
	_hud.visible = false
	_escolha.abrir(estagio.herois)


func reiniciar() -> void:
	_escolha.fechar()
	var pedido := Pedido.new(estagio, classe)
	pedido.tudo_liberado = true
	_abrir_batalha(pedido)
	_hud.visible = true


func _ao_escolher_classe(escolhida: Resource) -> void:
	classe = escolhida
	reiniciar()


func _unhandled_input(evento: InputEvent) -> void:
	if batalha == null or evento.is_echo() or not evento.is_pressed():
		return
	if batalha.resultado == null:
		_comandar(evento)
	elif evento.is_action_pressed("reiniciar_batalha"):
		reiniciar()
	elif evento.is_action_pressed("trocar_classe"):
		escolher_classe()
