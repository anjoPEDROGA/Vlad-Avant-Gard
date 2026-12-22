extends Sprite
# Unidade do benchmark: anda em vaivém e alterna caminhada e ataque.
# Não tem IA, física nem dano.

const INTERVALO := 0.1 # 10 quadros por segundo
const PASSOS_CAMINHADA := 16
const PASSOS_CICLO := 24

var tipo := 0
var x_min := 0.0
var x_max := 0.0
var velocidade := 60.0
var direcao := 1.0
var passo := 0
var _acumulado := 0.0

onready var _barra := $Barra


func _process(delta: float) -> void:
	position.x += direcao * velocidade * delta
	if position.x >= x_max:
		position.x = x_max
		direcao = -1.0
		flip_h = true
	elif position.x <= x_min:
		position.x = x_min
		direcao = 1.0
		flip_h = false

	_acumulado += delta
	if _acumulado < INTERVALO:
		return
	_acumulado = fmod(_acumulado, INTERVALO)
	passo += 1
	var no_ciclo := passo % PASSOS_CICLO
	var linha := 0 if no_ciclo < PASSOS_CAMINHADA else 8
	frame = tipo * 16 + linha + no_ciclo % 8
	_barra.definir(0.5 + 0.5 * sin(passo * 0.05))
