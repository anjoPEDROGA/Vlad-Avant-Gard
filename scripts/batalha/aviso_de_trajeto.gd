extends Node2D
# Faixa no chão que mostra por onde uma investida vai passar. Usa a área branca
# do atlas, como as barras, e some quando o golpe começa ou o autor morre.

const BRANCO := Rect2(520, 776, 4, 4)
const TOPO := 440.0
const ALTURA := 270.0
const BORDA := 6.0
const COR := Color(1.0, 0.2, 0.1)
const SETAS := 4

var _atlas: Texture
var _autor: Node2D
var _comprimento := 0.0
var _duracao := 1.0
var _tempo := 0.0


func configurar(atlas: Texture) -> void:
	_atlas = atlas
	visible = false


func mostrar(autor: Node2D, de: float, ate: float, duracao: float) -> void:
	_autor = autor
	_comprimento = ate - de
	_duracao = duracao
	_tempo = 0.0
	position = Vector2(de, TOPO)
	visible = true
	update()


func avancar(delta: float) -> void:
	if not visible:
		return
	_tempo += delta
	if _tempo >= _duracao or not is_instance_valid(_autor) or not _autor.vivo:
		visible = false
		return
	update()


func _retangulo(x: float, y: float, largura: float, altura: float, alfa: float) -> void:
	var r := Rect2(x, y, largura, altura).abs()
	draw_texture_rect_region(_atlas, r, BRANCO, Color(COR.r, COR.g, COR.b, alfa))


# O preenchimento cresce até o instante do golpe; as setas mostram o sentido.
func _draw() -> void:
	var sentido := sign(_comprimento)
	_retangulo(0, 0, _comprimento, ALTURA, 0.16)
	_retangulo(0, 0, _comprimento * _tempo / _duracao, ALTURA, 0.22)
	_retangulo(0, 0, _comprimento, BORDA, 0.8)
	_retangulo(0, ALTURA - BORDA, _comprimento, BORDA, 0.8)
	_retangulo(_comprimento - sentido * BORDA, 0, sentido * BORDA, ALTURA, 0.8)
	for i in SETAS:
		var x: float = _comprimento * (i + 0.5) / SETAS
		for degrau in 5:
			for lado in [-1, 1]:
				_retangulo(x - sentido * degrau * 6, ALTURA / 2.0 + lado * degrau * 9 - 5, sentido * 10, 10, 0.75)
