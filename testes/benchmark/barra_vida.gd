extends Node2D
# Barra de vida desenhada com a área branca do atlas (mesma textura das unidades).

const BRANCO := Rect2(62, 62, 4, 4)
const LARGURA := 56.0

var atlas: Texture
var _fracao := 1.0


func definir(fracao: float) -> void:
	_fracao = fracao
	update()


func _draw() -> void:
	draw_texture_rect_region(atlas, Rect2(-LARGURA / 2, 0, LARGURA, 7), BRANCO, Color(0.1, 0.1, 0.1))
	draw_texture_rect_region(atlas, Rect2(-LARGURA / 2 + 1, 1, (LARGURA - 2) * _fracao, 5), BRANCO, Color(0.85, 0.2, 0.2))
