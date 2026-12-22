extends SceneTree
# Gera a arte provisória do benchmark. Uso:
#   Godot --no-window --path <projeto> --script res://testes/benchmark/gerar_arte.gd
# Atlas 1024x1024, células de 128x128. Cada tipo de unidade ocupa duas linhas:
# 8 quadros de caminhada e 8 quadros de ataque.

const PASTA := "res://testes/benchmark/arte/"
const CELULA := 128
const CORES := [Color("3f6fb5"), Color("8a4fb0"), Color("3f8f4f"), Color("c09a3a")]


func _init() -> void:
	_gerar_atlas()
	_gerar_fundos()
	quit()


func _gerar_atlas() -> void:
	var img := Image.new()
	img.create(1024, 1024, false, Image.FORMAT_RGBA8)
	for tipo in 4:
		for q in 8:
			_desenhar(img, Vector2(q, tipo * 2) * CELULA, CORES[tipo], q, false)
			_desenhar(img, Vector2(q, tipo * 2 + 1) * CELULA, CORES[tipo], q, true)
	_salvar(img, "atlas.png")


func _desenhar(img: Image, o: Vector2, cor: Color, q: int, ataque: bool) -> void:
	var fase := sin(q * TAU / 8.0)
	var y := round(abs(fase) * 3.0)
	var passo := 0.0 if ataque else round(fase * 12.0)
	var escuro := cor.darkened(0.45)
	# Pernas, tronco, cabeça.
	img.fill_rect(Rect2(o + Vector2(48 + passo, 92), Vector2(12, 32)), escuro)
	img.fill_rect(Rect2(o + Vector2(68 - passo, 92), Vector2(12, 32)), escuro)
	img.fill_rect(Rect2(o + Vector2(44, 48 + y), Vector2(40, 48)), cor)
	img.fill_rect(Rect2(o + Vector2(50, 20 + y), Vector2(28, 28)), Color("e0b48c"))
	img.fill_rect(Rect2(o + Vector2(48, 16 + y), Vector2(32, 10)), escuro)
	# Emblema branco: na primeira célula também serve de textura lisa
	# para barras de vida e projéteis, mantendo tudo no mesmo atlas.
	img.fill_rect(Rect2(o + Vector2(60, 60 + y), Vector2(8, 8)), Color.white)
	# Arma: avança no ataque.
	var avanco := round(sin(q * PI / 7.0) * 24.0) if ataque else 0.0
	img.fill_rect(Rect2(o + Vector2(80 + avanco, 64 + y), Vector2(20, 8)), Color("e0b48c"))
	img.fill_rect(Rect2(o + Vector2(96 + avanco, 40 + y), Vector2(6, 40)), Color("c8ccd4"))


func _gerar_fundos() -> void:
	var ceu := Image.new()
	ceu.create(1366, 768, false, Image.FORMAT_RGB8)
	for y in 768:
		ceu.fill_rect(Rect2(0, y, 1366, 1), Color("26304f").linear_interpolate(Color("c98f7a"), y / 767.0))
	_salvar(ceu, "fundo_ceu.png")
	var morros := Image.new()
	morros.create(1366, 768, false, Image.FORMAT_RGBA8)
	for x in 1366:
		var alto := 330.0 + sin(x * 0.006) * 60.0 + sin(x * 0.017) * 25.0
		morros.fill_rect(Rect2(x, alto, 1, 768 - alto), Color("3b3f5c"))
	_salvar(morros, "fundo_morros.png")
	var chao := Image.new()
	chao.create(1366, 768, false, Image.FORMAT_RGBA8)
	chao.fill_rect(Rect2(0, 430, 1366, 338), Color("4a5a3c"))
	for i in 12:
		chao.fill_rect(Rect2(0, 430 + i * 28, 1366, 3), Color("55683f"))
	_salvar(chao, "fundo_chao.png")


func _salvar(img: Image, nome: String) -> void:
	var erro := img.save_png(PASTA + nome)
	print("%s: %s" % [nome, "ok" if erro == OK else "erro %d" % erro])
