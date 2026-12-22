extends "res://scripts/batalha/combatente.gd"
# Fortaleza: não se move nem ataca. Escurece e tomba quando destruída.

const REGIAO := [Rect2(0, 768, 256, 256), Rect2(256, 768, 256, 256)]
const BarraVida := preload("res://scripts/batalha/barra_vida.gd")


func configurar(novo_lado: int, vida_inicial: float, atlas: Texture) -> void:
	lado = novo_lado
	meia_largura = 100.0
	folga_cerco = 34.0 # permite duas linhas de atacantes
	texture = atlas
	region_enabled = true
	region_rect = REGIAO[lado]
	scale = Vector2(1.2, 1.2)
	definir_vida(vida_inicial)
	var barra := Node2D.new()
	barra.set_script(BarraVida)
	barra.configurar(atlas, 170.0, 10.0, lado)
	barra.position = Vector2(0, -140)
	add_child(barra)
	connect("vida_alterada", barra, "definir")


func _ao_morrer() -> void:
	modulate = Color(0.35, 0.3, 0.3)
	scale.y = 0.6
	position.y += 60.0
