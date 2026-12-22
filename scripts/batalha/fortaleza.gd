extends "res://scripts/batalha/combatente.gd"
# Fortaleza: não se move nem ataca. Escurece e tomba quando destruída.
# Com um chefe no estágio, a vida para no limiar e nada a fere até ele cair.

signal protecao_alterada(protegida)

const REGIAO := [Rect2(0, 768, 256, 256), Rect2(256, 768, 256, 256)]
const BarraVida := preload("res://scripts/batalha/barra_vida.gd")
const COR_PROTEGIDA := Color(0.6, 0.75, 1.25)

var limiar := 0.0 # vida em que a proteção começa; 0 não tem
var protegida := false
var _barra: Node2D


func configurar(novo_lado: int, vida_inicial: float, atlas: Texture) -> void:
	lado = novo_lado
	meia_largura = 100.0
	folga_cerco = 50.0 # permite duas linhas de atacantes
	texture = atlas
	region_enabled = true
	region_rect = REGIAO[lado]
	scale = Vector2(1.2, 1.2)
	definir_vida(vida_inicial)
	_barra = Node2D.new()
	_barra.set_script(BarraVida)
	_barra.configurar(atlas, 170.0, 10.0, lado)
	_barra.position = Vector2(0, -140)
	add_child(_barra)
	connect("vida_alterada", _barra, "definir")


func receber_dano(quantia: float, lado_do_atacante: int) -> bool:
	if protegida or not .receber_dano(quantia, lado_do_atacante):
		return false
	if limiar > 0.0 and vida <= limiar:
		_proteger(true)
	return true


# O golpe que passaria do limiar é cortado nele.
func _absorver(quantia: float) -> float:
	return min(quantia, vida - limiar) if limiar > 0.0 else quantia


# O chefe caiu: daqui em diante é uma fortaleza comum.
func liberar() -> void:
	limiar = 0.0
	_proteger(false)


func _proteger(sim: bool) -> void:
	protegida = sim
	self_modulate = COR_PROTEGIDA if sim else Color.white
	_barra.definir_escudo(1.0 if sim else 0.0)
	emit_signal("protecao_alterada", sim)


func _ao_morrer() -> void:
	modulate = Color(0.35, 0.3, 0.3)
	scale.y = 0.6
	position.y += 60.0
