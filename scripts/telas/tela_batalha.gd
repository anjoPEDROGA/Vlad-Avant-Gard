extends Node
# Liga a batalha ao HUD. Reiniciar troca a instância da batalha por uma nova,
# para que nenhum estado antigo sobreviva.

const CENA_BATALHA := preload("res://cenas/batalha/batalha.tscn")
const Pedido := preload("res://scripts/modelos/pedido_de_batalha.gd")

export(Resource) var estagio # DadosEstagio

var batalha: Node2D

onready var _hud := $Hud


func _ready() -> void:
	_hud.connect("recrutamento_pedido", self, "_ao_pedir_recrutamento")
	_hud.connect("reinicio_pedido", self, "reiniciar")
	reiniciar()


func reiniciar() -> void:
	if batalha != null:
		remove_child(batalha)
		batalha.queue_free()
	batalha = CENA_BATALHA.instance()
	add_child(batalha)
	move_child(batalha, 0)
	batalha.iniciar(Pedido.new(estagio))
	_hud.acompanhar(batalha)


func _ao_pedir_recrutamento(indice: int) -> void:
	_hud.mostrar_resposta(batalha.recrutar(indice))


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("recrutar_soldado"):
		_ao_pedir_recrutamento(0)
	elif evento.is_action_pressed("reiniciar_batalha") and batalha.resultado != null:
		reiniciar()
