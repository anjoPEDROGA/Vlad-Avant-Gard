extends Sprite
# Projétil visual reaproveitado: ao terminar o arco, recomeça do início.

var origem := Vector2.ZERO
var destino := Vector2.ZERO
var duracao := 1.0
var tempo := 0.0


func _process(delta: float) -> void:
	tempo += delta
	if tempo >= duracao:
		tempo = fmod(tempo, duracao)
	var t := tempo / duracao
	position = origem.linear_interpolate(destino, t)
	position.y -= sin(t * PI) * 120.0
