extends Camera2D
# Segue o herói. Se ele morrer e a batalha continuar, os mesmos comandos
# de movimento passam a mover a câmera.

const VELOCIDADE_LIVRE := 600.0

var heroi: Node2D
var largura_campo := 0.0


func avancar(delta: float) -> void:
	var meia_tela := get_viewport_rect().size.x / 2.0
	var x := position.x
	if is_instance_valid(heroi) and heroi.vivo:
		x = heroi.position.x
	else:
		x += (Input.get_action_strength("heroi_direita") - Input.get_action_strength("heroi_esquerda")) * VELOCIDADE_LIVRE * delta
	position.x = round(clamp(x, meia_tela, max(meia_tela, largura_campo - meia_tela)))
