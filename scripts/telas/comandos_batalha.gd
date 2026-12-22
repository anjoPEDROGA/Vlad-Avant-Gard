extends Node
# Base das telas de batalha: cria a instância, liga o HUD e traduz as teclas.

signal batalha_aberta(batalha)
signal comando_recusado

const CENA_BATALHA := preload("res://cenas/batalha/batalha.tscn")
const Pedido := preload("res://scripts/modelos/pedido_de_batalha.gd")
const ACOES_TROPAS := ["recrutar_tropa_1", "recrutar_tropa_2", "recrutar_tropa_3", "recrutar_tropa_4"]
const ACOES_HEROIS := ["recrutar_heroi_1", "recrutar_heroi_2", "recrutar_heroi_3", "recrutar_heroi_4"]
const ACOES_HABILIDADES := ["habilidade_1", "habilidade_2", "habilidade_3", "habilidade_4"]
const ACOES_POCOES := ["pocao_1", "pocao_2"]

var batalha: Node2D

onready var _hud := $Hud


func _ligar_hud() -> void:
	_hud.connect("recrutamento_pedido", self, "_ao_pedir_recrutamento")
	_hud.connect("heroi_pedido", self, "_ao_pedir_heroi")
	_hud.connect("habilidade_pedida", self, "_ao_pedir_habilidade")
	_hud.connect("pocao_pedida", self, "_ao_pedir_pocao")


# Troca a instância por uma nova, para que nenhum estado antigo sobreviva.
func _abrir_batalha(pedido: Reference) -> void:
	_descartar_batalha()
	batalha = CENA_BATALHA.instance()
	add_child(batalha)
	move_child(batalha, 0)
	batalha.iniciar(pedido)
	_hud.acompanhar(batalha)
	emit_signal("batalha_aberta", batalha)


func _descartar_batalha() -> void:
	if batalha != null:
		remove_child(batalha)
		batalha.queue_free()
		batalha = null


func _ao_pedir_recrutamento(indice: int) -> void:
	_hud.mostrar_recrutamento(_conferido(batalha.recrutar(indice)))


func _ao_pedir_heroi(indice: int) -> void:
	_hud.mostrar_recrutamento(_conferido(batalha.recrutar_heroi(indice)))


func _ao_pedir_habilidade(indice: int) -> void:
	_hud.mostrar_habilidade(_conferido(batalha.usar_habilidade(indice)))


func _ao_pedir_pocao(indice: int) -> void:
	_hud.mostrar_pocao(_conferido(batalha.usar_pocao(indice)))


# Em todas as respostas da batalha, 0 é OK.
func _conferido(resposta: int) -> int:
	if resposta != 0:
		emit_signal("comando_recusado")
	return resposta


func _comandar(evento: InputEvent) -> void:
	_despachar(evento, ACOES_TROPAS, "_ao_pedir_recrutamento")
	_despachar(evento, ACOES_HEROIS, "_ao_pedir_heroi")
	_despachar(evento, ACOES_HABILIDADES, "_ao_pedir_habilidade")
	_despachar(evento, ACOES_POCOES, "_ao_pedir_pocao")


func _despachar(evento: InputEvent, acoes: Array, metodo: String) -> void:
	for i in acoes.size():
		if evento.is_action_pressed(acoes[i]):
			call(metodo, i)
