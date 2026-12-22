extends Node
# Liga a escolha de classe, a batalha e o HUD. Reiniciar troca a instância da
# batalha por uma nova, para que nenhum estado antigo sobreviva.

const CENA_BATALHA := preload("res://cenas/batalha/batalha.tscn")
const Pedido := preload("res://scripts/modelos/pedido_de_batalha.gd")
const ACOES_SOLDADOS := ["recrutar_soldado", "recrutar_soldado_2"]
const ACOES_HEROIS := ["recrutar_heroi_1", "recrutar_heroi_2", "recrutar_heroi_3"]
const ACOES_HABILIDADES := ["habilidade_1", "habilidade_2", "habilidade_3", "habilidade_4"]
const ACOES_POCOES := ["pocao_1", "pocao_2"]

export(Resource) var estagio # DadosEstagio

var classe: Resource # DadosClasse; vazia abre a escolha
var batalha: Node2D

onready var _hud := $Hud
onready var _escolha := $EscolhaDeClasse


func _ready() -> void:
	_hud.connect("recrutamento_pedido", self, "_ao_pedir_recrutamento")
	_hud.connect("heroi_pedido", self, "_ao_pedir_heroi")
	_hud.connect("habilidade_pedida", self, "_ao_pedir_habilidade")
	_hud.connect("pocao_pedida", self, "_ao_pedir_pocao")
	_hud.connect("reinicio_pedido", self, "reiniciar")
	_hud.connect("troca_de_classe_pedida", self, "escolher_classe")
	_escolha.connect("classe_escolhida", self, "_ao_escolher_classe")
	if classe == null:
		escolher_classe()
	else:
		reiniciar()


func escolher_classe() -> void:
	_descartar_batalha()
	_mostrar_hud(false)
	_escolha.abrir(estagio.herois)


func reiniciar() -> void:
	_descartar_batalha()
	_escolha.fechar()
	batalha = CENA_BATALHA.instance()
	add_child(batalha)
	move_child(batalha, 0)
	batalha.iniciar(Pedido.new(estagio, classe))
	_hud.acompanhar(batalha)
	_mostrar_hud(true)


func _descartar_batalha() -> void:
	if batalha != null:
		remove_child(batalha)
		batalha.queue_free()
		batalha = null


# No Godot 3.6.3 o CanvasLayer tem visible; o HUD some por inteiro.
func _mostrar_hud(sim: bool) -> void:
	_hud.visible = sim


func _ao_escolher_classe(escolhida: Resource) -> void:
	classe = escolhida
	reiniciar()


func _ao_pedir_recrutamento(indice: int) -> void:
	_hud.mostrar_recrutamento(batalha.recrutar(indice))


func _ao_pedir_heroi(indice: int) -> void:
	_hud.mostrar_recrutamento(batalha.recrutar_heroi(indice))


func _ao_pedir_habilidade(indice: int) -> void:
	_hud.mostrar_habilidade(batalha.usar_habilidade(indice))


func _ao_pedir_pocao(indice: int) -> void:
	_hud.mostrar_pocao(batalha.usar_pocao(indice))


func _unhandled_input(evento: InputEvent) -> void:
	if batalha == null or evento.is_echo() or not evento.is_pressed():
		return
	if batalha.resultado != null:
		if evento.is_action_pressed("reiniciar_batalha"):
			reiniciar()
		elif evento.is_action_pressed("trocar_classe"):
			escolher_classe()
		return
	_despachar(evento, ACOES_SOLDADOS, "_ao_pedir_recrutamento")
	_despachar(evento, ACOES_HEROIS, "_ao_pedir_heroi")
	_despachar(evento, ACOES_HABILIDADES, "_ao_pedir_habilidade")
	_despachar(evento, ACOES_POCOES, "_ao_pedir_pocao")


func _despachar(evento: InputEvent, acoes: Array, metodo: String) -> void:
	for i in acoes.size():
		if evento.is_action_pressed(acoes[i]):
			call(metodo, i)
