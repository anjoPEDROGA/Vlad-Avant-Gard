extends Node2D
# Clarões de área, só visuais. Reaproveita poucos sprites; sem um livre, o
# clarão mais antigo é substituído.

const REGIAO := Rect2(640, 768, 128, 128)
const DURACAO := 0.45
const QUANTIDADE := 12
const ACHATAMENTO := 0.35 # vista em perspectiva, no chão

var _sprites := []
var _tempos := []
var _raios := []
var _proximo := 0


func configurar(atlas: Texture) -> void:
	for _i in QUANTIDADE:
		var sprite := Sprite.new()
		sprite.texture = atlas
		sprite.region_enabled = true
		sprite.region_rect = REGIAO
		sprite.visible = false
		add_child(sprite)
		_sprites.append(sprite)
		_tempos.append(0.0)
		_raios.append(0.0)


func area(centro: Vector2, raio: float, cor: Color) -> void:
	var sprite: Sprite = _sprites[_proximo]
	sprite.position = centro
	sprite.modulate = cor
	sprite.visible = true
	_tempos[_proximo] = 0.0
	_raios[_proximo] = raio
	_atualizar(_proximo)
	_proximo = (_proximo + 1) % QUANTIDADE


func avancar(delta: float) -> void:
	for i in QUANTIDADE:
		if _sprites[i].visible:
			_tempos[i] += delta
			_atualizar(i)


func _atualizar(i: int) -> void:
	var fracao: float = _tempos[i] / DURACAO
	var tamanho: float = _raios[i] / 64.0 * (0.5 + 0.5 * min(1.0, fracao * 2.5))
	_sprites[i].scale = Vector2(tamanho, tamanho * ACHATAMENTO)
	_sprites[i].modulate.a = 1.0 - fracao
	_sprites[i].visible = fracao < 1.0
