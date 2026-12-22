extends Node2D
# Clarões de área, só visuais. Reaproveita poucos sprites; sem um livre, o
# clarão mais antigo é substituído.

const REGIAO := Rect2(640, 768, 128, 128)
const DURACAO := 0.45
const QUANTIDADE := 12
const ACHATAMENTO := 0.35 # vista em perspectiva, no chão

const Trajeto := preload("res://scripts/batalha/aviso_de_trajeto.gd")

var _sprites := []
var _trajeto: Node2D
var _tempos := []
var _raios := []
var _proximo := 0


func configurar(atlas: Texture) -> void:
	_trajeto = Node2D.new()
	_trajeto.set_script(Trajeto)
	_trajeto.configurar(atlas)
	add_child(_trajeto)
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


func trajeto(autor: Node2D, de: float, ate: float, duracao: float) -> void:
	_trajeto.mostrar(autor, de, ate, duracao)


func avancar(delta: float) -> void:
	_trajeto.avancar(delta)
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
