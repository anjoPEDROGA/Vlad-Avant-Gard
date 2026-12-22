extends Node2D
# Barra de vida desenhada com a área branca do atlas, na mesma textura das
# unidades, para o Godot agrupar os desenhos.

const Dados := preload("res://scripts/modelos/dados_unidade.gd")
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
var _simbolo := 0
var _alerta := false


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


# Símbolo dos elites: a forma diz a característica, sem depender da cor.
func marcar_elite(caracteristica: int) -> void:
	_simbolo = caracteristica
	update()


# Exclamação sobre quem anuncia um golpe especial.
func alertar(sim: bool) -> void:
	_alerta = sim
	update()


func definir_escudo(fracao: float) -> void:
	if fracao != _fracao_escudo:
		_fracao_escudo = min(1.0, fracao)
		update()


func definir(vida: float, vida_maxima: float) -> void:
	_fracao = clamp(vida / vida_maxima, 0.0, 1.0)
	update()


# Retângulos [x, y, largura, altura] sobre um fundo escuro de 22x20.
const SIMBOLOS := {
	Dados.Caracteristica.BLINDADO: [[-7, -20, 14, 8], [-5, -12, 10, 3], [-2, -9, 4, 3]], # escudo
	Dados.Caracteristica.VELOZ: [[-9, -20, 4, 2], [-7, -18, 4, 2], [-5, -16, 4, 2], [-5, -14, 4, 2], [-7, -12, 4, 2], [-9, -10, 4, 2],
		[0, -20, 4, 2], [2, -18, 4, 2], [4, -16, 4, 2], [4, -14, 4, 2], [2, -12, 4, 2], [0, -10, 4, 2]], # setas
	Dados.Caracteristica.EXPLOSIVO: [[-6, -15, 12, 7], [-4, -17, 8, 11], [1, -20, 2, 3], [3, -21, 4, 2]], # bomba
	Dados.Caracteristica.FORTALECEDOR: [[-1, -21, 2, 2], [-3, -19, 6, 2], [-5, -17, 10, 2], [-7, -15, 14, 2], [-2, -13, 4, 7]], # seta para cima
}
const FUNDO_DO_SIMBOLO := Rect2(-11, -23, 22, 20)
const ALERTA := [[-4, -50, 8, 28], [-4, -18, 8, 8]]
const COR_DO_ALERTA := Color(1.0, 0.25, 0.15)


func _formas(lista: Array, cor: Color) -> void:
	for r in lista:
		draw_texture_rect_region(_atlas, Rect2(r[0], r[1], r[2], r[3]), BRANCO, cor)


func _draw() -> void:
	if _simbolo != Dados.Caracteristica.NENHUMA:
		draw_texture_rect_region(_atlas, FUNDO_DO_SIMBOLO.grow(2.0), BRANCO, MARCADOR)
		draw_texture_rect_region(_atlas, FUNDO_DO_SIMBOLO, BRANCO, FUNDO)
		_formas(SIMBOLOS[_simbolo], Color.white)
	if _alerta:
		_formas(ALERTA, COR_DO_ALERTA)
	var canto := Vector2(-_tamanho.x / 2.0, 0)
	draw_texture_rect_region(_atlas, Rect2(canto, _tamanho), BRANCO, FUNDO)
	draw_texture_rect_region(_atlas,
		Rect2(canto + Vector2.ONE, Vector2((_tamanho.x - 2.0) * _fracao, _tamanho.y - 2.0)), BRANCO, _cor)
	if _fracao_escudo > 0.0:
		draw_texture_rect_region(_atlas, Rect2(canto + Vector2(0, -4), Vector2(_tamanho.x * _fracao_escudo, 3)), BRANCO, ESCUDO)
	if _marcador:
		for i in 4:
			draw_texture_rect_region(_atlas, Rect2(Vector2(-8 + i * 2, -18 + i * 3), Vector2(16 - i * 4, 3)), BRANCO, MARCADOR)
