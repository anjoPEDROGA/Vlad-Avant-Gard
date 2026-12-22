extends Node2D
# Barra de vida desenhada com a área branca do atlas, na mesma textura das
# unidades, para o Godot agrupar os desenhos.

const BRANCO := Rect2(520, 776, 4, 4)
const FUNDO := Color(0.08, 0.08, 0.08)
const CORES := [Color(0.3, 0.8, 0.35), Color(0.9, 0.25, 0.2)]

var _atlas: Texture
var _tamanho := Vector2(44, 6)
var _cor := Color.white
var _fracao := 1.0


func configurar(atlas: Texture, largura: float, altura: float, lado: int) -> void:
	_atlas = atlas
	_tamanho = Vector2(largura, altura)
	_cor = CORES[lado]
	update()


func definir(vida: float, vida_maxima: float) -> void:
	_fracao = clamp(vida / vida_maxima, 0.0, 1.0)
	update()


func _draw() -> void:
	var canto := Vector2(-_tamanho.x / 2.0, 0)
	draw_texture_rect_region(_atlas, Rect2(canto, _tamanho), BRANCO, FUNDO)
	draw_texture_rect_region(_atlas,
		Rect2(canto + Vector2.ONE, Vector2((_tamanho.x - 2.0) * _fracao, _tamanho.y - 2.0)), BRANCO, _cor)
