extends Node2D
# Barra de vida desenhada com a área branca do atlas, na mesma textura das
# unidades, para o Godot agrupar os desenhos.

const BRANCO := Rect2(520, 776, 4, 4)
const FUNDO := Color(0.08, 0.08, 0.08)
const ESCUDO := Color(0.55, 0.85, 1.0)
const MARCADOR := Color(1.0, 0.85, 0.3)
const CORES := [Color(0.3, 0.8, 0.35), Color(0.9, 0.25, 0.2)]

var _atlas: Texture
var _tamanho := Vector2(44, 6)
var _cor := Color.white
var _fracao := 1.0
var _fracao_escudo := 0.0
var _marcador := false


func configurar(atlas: Texture, largura: float, altura: float, lado: int) -> void:
	_atlas = atlas
	_tamanho = Vector2(largura, altura)
	_cor = CORES[lado]
	update()


# Destaca o herói do jogador com outra cor e uma seta acima da barra.
func destacar(cor: Color) -> void:
	_cor = cor
	_marcador = true
	update()


func definir_escudo(fracao: float) -> void:
	if fracao != _fracao_escudo:
		_fracao_escudo = min(1.0, fracao)
		update()


func definir(vida: float, vida_maxima: float) -> void:
	_fracao = clamp(vida / vida_maxima, 0.0, 1.0)
	update()


func _draw() -> void:
	var canto := Vector2(-_tamanho.x / 2.0, 0)
	draw_texture_rect_region(_atlas, Rect2(canto, _tamanho), BRANCO, FUNDO)
	draw_texture_rect_region(_atlas,
		Rect2(canto + Vector2.ONE, Vector2((_tamanho.x - 2.0) * _fracao, _tamanho.y - 2.0)), BRANCO, _cor)
	if _fracao_escudo > 0.0:
		draw_texture_rect_region(_atlas, Rect2(canto + Vector2(0, -4), Vector2(_tamanho.x * _fracao_escudo, 3)), BRANCO, ESCUDO)
	if _marcador:
		for i in 4:
			draw_texture_rect_region(_atlas, Rect2(Vector2(-8 + i * 2, -18 + i * 3), Vector2(16 - i * 4, 3)), BRANCO, MARCADOR)
