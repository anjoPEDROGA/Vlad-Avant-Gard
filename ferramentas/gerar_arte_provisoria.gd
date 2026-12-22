extends SceneTree
# Gera a arte provisória da batalha, toda original e feita de retângulos. Uso:
#   Godot --no-window --path <projeto> --script res://ferramentas/gerar_arte_provisoria.gd
#
# Atlas 1024x1024 em células de 128x128. Cada tipo ocupa duas linhas:
#   linha 1: 8 quadros de caminhada
#   linha 2: 4 de ataque, 2 parado, 2 de morte
# Linhas 0-1 herói, 2-3 soldado, 4-5 inimigo. Na base ficam as duas
# fortalezas (256x256) e uma área branca para as barras de vida.

const C := 128
const PELE := Color("e0b48c")
const ACO := Color("cfd4dc")
const OURO := Color("f2c84b")

var _img := Image.new()


func _init() -> void:
	_img.create(1024, 1024, false, Image.FORMAT_RGBA8)
	for tipo in 3:
		for q in 8:
			var o := Vector2(q, tipo * 2) * C
			var fase: float = sin(q * TAU / 8.0)
			_corpo(tipo, o, round(fase * 11.0), round(abs(fase) * 3.0), 0.0)
		for q in 4:
			_corpo(tipo, Vector2(q, tipo * 2 + 1) * C, 0.0, 0.0, [-10.0, 14.0, 24.0, 10.0][q])
		for q in 2:
			_corpo(tipo, Vector2(4 + q, tipo * 2 + 1) * C, 0.0, q * 2.0, 0.0)
			_caido(tipo, Vector2(6 + q, tipo * 2 + 1) * C, q)
	_fortaleza(Vector2(0, 768), Color("7d8aa3"), Color("3568c9"), false)
	_fortaleza(Vector2(256, 768), Color("5a4a50"), Color("b3262a"), true)
	_img.fill_rect(Rect2(512, 768, 24, 24), Color.white)
	_salvar(_img, "res://imagens/personagens/atlas_provisorio.png")
	_cenario()
	quit()


func _r(o: Vector2, x: float, y: float, w: float, h: float, cor: Color) -> void:
	_img.fill_rect(Rect2(o + Vector2(x, y), Vector2(w, h)), cor)


# Os pés ficam em y=124. Todos olham para a direita.
func _corpo(tipo: int, o: Vector2, passo: float, y: float, golpe: float) -> void:
	match tipo:
		0: # Herói: capa longa, elmo dourado com penacho e espada grande.
			var azul := Color("2f63d6")
			_r(o, 32, 48 + y, 16, 62, Color("d8dcf0"))
			_r(o, 48 + passo, 92, 12, 32, Color("1f3f8a"))
			_r(o, 66 - passo, 92, 12, 32, Color("1f3f8a"))
			_r(o, 44, 48 + y, 38, 48, azul)
			_r(o, 44, 76 + y, 38, 6, OURO)
			_r(o, 50, 22 + y, 28, 26, PELE)
			_r(o, 46, 14 + y, 34, 14, OURO)
			_r(o, 56, 4 + y, 10, 10, Color("ffffff"))
			_r(o, 76 + golpe, 62 + y, 16, 8, PELE)
			_r(o, 90 + golpe, 26 + y, 8, 50, ACO)
			_r(o, 84 + golpe, 60 + y, 20, 5, OURO)
		1: # Soldado: escudo quadrado, capacete redondo e lança.
			var verde := Color("35a07a")
			_r(o, 50 + passo, 96, 10, 28, Color("1d5b46"))
			_r(o, 66 - passo, 96, 10, 28, Color("1d5b46"))
			_r(o, 46, 56 + y, 34, 42, verde)
			_r(o, 51, 32 + y, 24, 24, PELE)
			_r(o, 48, 28 + y, 30, 11, ACO)
			_r(o, 54, 24 + y, 18, 5, ACO)
			_r(o, 40 + golpe, 74 + y, 66, 5, Color("8a6a42"))
			_r(o, 104 + golpe * 0.6, 71 + y, 8, 11, ACO)
			_r(o, 66, 64 + y, 18, 28, Color("3568c9"))
			_r(o, 72, 70 + y, 6, 16, Color.white)
		2: # Inimigo: largo, curvado, com chifres e machado.
			var rubro := Color("b3353a")
			_r(o, 44 + passo, 98, 14, 26, Color("4b1a22"))
			_r(o, 68 - passo, 98, 14, 26, Color("4b1a22"))
			_r(o, 38, 58 + y, 50, 42, rubro)
			_r(o, 38, 58 + y, 50, 8, Color("4b1a22"))
			_r(o, 58, 34 + y, 30, 26, Color("7f9a4a"))
			_r(o, 54, 22 + y, 6, 16, Color("f0e6cf"))
			_r(o, 84, 22 + y, 6, 16, Color("f0e6cf"))
			_r(o, 76, 42 + y, 6, 5, Color("ffdf3a"))
			_r(o, 84 + golpe * 0.7, 70 + y, 8, 8, Color("7f9a4a"))
			_r(o, 92 + golpe * 0.7, 44 + y, 5, 48, Color("6b4c30"))
			_r(o, 94 + golpe * 0.7, 42 + y, 16, 20, Color("8f949c"))


func _caido(tipo: int, o: Vector2, q: int) -> void:
	var cor: Color = [Color("2f63d6"), Color("35a07a"), Color("b3353a")][tipo]
	var cabeca: Color = [OURO, ACO, Color("7f9a4a")][tipo]
	if q == 0:
		_r(o, 40, 80, 44, 40, cor)
		_r(o, 70, 62, 26, 24, cabeca)
	else:
		_r(o, 30, 106, 58, 18, cor)
		_r(o, 88, 104, 22, 20, cabeca)


func _fortaleza(o: Vector2, pedra: Color, bandeira: Color, espinhos: bool) -> void:
	var escura := pedra.darkened(0.3)
	_r(o, 44, 110, 168, 146, pedra)
	for torre in [20.0, 180.0]:
		_r(o, torre, 70, 56, 186, pedra.lightened(0.08))
		if espinhos: # pontas em degraus
			for i in 5:
				_r(o, torre + i * 5, 62 - i * 8, 56 - i * 10, 8, escura)
		else: # ameias
			for i in 3:
				_r(o, torre + i * 20, 56, 16, 14, pedra.lightened(0.08))
		_r(o, torre + 22, 100, 12, 24, escura)
	for i in 5:
		_r(o, 80 + i * 20, 96, 14, 14, pedra)
	_r(o, 100, 176, 56, 80, Color("2b2024"))
	_r(o, 126, 20, 5, 90, Color("6b4c30"))
	_r(o, 131, 22, 48, 28, bandeira)


func _cenario() -> void:
	var ceu := Image.new()
	ceu.create(1366, 768, false, Image.FORMAT_RGB8)
	for y in 768:
		ceu.fill_rect(Rect2(0, y, 1366, 1), Color("4a6fa8").linear_interpolate(Color("e3c7a4"), min(1.0, y / 480.0)))
	_salvar(ceu, "res://imagens/cenarios/ceu_provisorio.png")
	# Período igual à largura: as repetições encaixam sem emenda.
	var morros := Image.new()
	morros.create(1366, 768, false, Image.FORMAT_RGBA8)
	for x in 1366:
		var a: float = x / 1366.0 * TAU
		var topo: float = round(340.0 + sin(a * 2.0) * 45.0 + sin(a * 5.0 + 1.0) * 18.0)
		morros.fill_rect(Rect2(x, topo, 1, 768 - topo), Color("7389a0"))
	_salvar(morros, "res://imagens/cenarios/morros_provisorio.png")
	var chao := Image.new()
	chao.create(1366, 338, false, Image.FORMAT_RGB8)
	chao.fill(Color("8fa663"))
	chao.fill_rect(Rect2(0, 0, 1366, 5), Color("6f8748"))
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = 2
	for _i in 220:
		var p := Vector2(sorteio.randi_range(0, 1340), sorteio.randi_range(12, 325))
		chao.fill_rect(Rect2(p, Vector2(sorteio.randi_range(6, 24), 3)), Color("7f9655"))
	_salvar(chao, "res://imagens/cenarios/chao_provisorio.png")


func _salvar(img: Image, caminho: String) -> void:
	var erro := img.save_png(caminho)
	print("%s: %s" % [caminho, "ok" if erro == OK else "erro %d" % erro])
