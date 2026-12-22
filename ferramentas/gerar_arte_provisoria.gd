extends SceneTree
# Gera a arte provisória da batalha, toda original e feita de retângulos. Uso:
#   Godot --no-window --path <projeto> --script res://ferramentas/gerar_arte_provisoria.gd
#
# Atlas 1024x3584 em células de 128x128. Cada tipo ocupa duas linhas:
#   linha 1: 8 quadros de caminhada
#   linha 2: 4 de ataque, 2 parado, 2 de morte
# Linhas 0-1 guerreiro, 2-3 soldado, 4-5 inimigo; 8-9 mago, 10-11 arqueiro,
# 12-13 clérigo, 14-15 projéteis, 16-17 pesada inimiga, 18-19 pesada aliada,
# 20-21 projéteis inimigos, 22-23 curandeiro aliado, 24-25 curandeiro inimigo,
# 26-27 o chefe Hargo Vult. Nas linhas 6-7
# ficam as fortalezas (256x256), a área branca das barras e as formas dos
# projéteis e clarões, brancas para receberem cor no jogo.

const C := 128
const PELE := Color("e0b48c")
const ACO := Color("cfd4dc")
const LINHAS := [0, 2, 4, 8, 10, 12, 14, 16, 18, 20, 22, 24, 26] # primeira linha de cada tipo
const OURO := Color("f2c84b")

var _img := Image.new()


func _init() -> void:
	_img.create(1024, 3584, false, Image.FORMAT_RGBA8)
	for tipo in LINHAS.size():
		var linha: int = LINHAS[tipo]
		for q in 8:
			var o := Vector2(q, linha) * C
			var fase: float = sin(q * TAU / 8.0)
			_corpo(tipo, o, round(fase * 11.0), round(abs(fase) * 3.0), 0.0)
		for q in 4:
			_corpo(tipo, Vector2(q, linha + 1) * C, 0.0, 0.0, [-10.0, 14.0, 24.0, 10.0][q])
		for q in 2:
			_corpo(tipo, Vector2(4 + q, linha + 1) * C, 0.0, q * 2.0, 0.0)
			_caido(tipo, Vector2(6 + q, linha + 1) * C, q)
	_fortaleza(Vector2(0, 768), Color("7d8aa3"), Color("3568c9"), false)
	_fortaleza(Vector2(256, 768), Color("5a4a50"), Color("b3262a"), true)
	# Longe da borda da célula, para não vazar para o desenho de cima.
	_img.fill_rect(Rect2(514, 772, 20, 20), Color.white)
	_formas()
	_salvar(_img, "res://imagens/personagens/atlas_provisorio.png")
	_cenario()
	quit()


# Recorta na borda da célula. Sem isso, uma arma esticada vazava para o quadro
# vizinho e aparecia como um ponto solto perto de outra unidade.
func _r(o: Vector2, x: float, y: float, w: float, h: float, cor: Color, celula := C) -> void:
	var area := Rect2(o + Vector2(x, y), Vector2(w, h)).clip(Rect2(o, Vector2(celula - 1, celula - 1)))
	if area.has_no_area():
		return
	_img.fill_rect(area, cor)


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


		3: # Mago: chapéu pontudo, manto até o chão e cajado com orbe.
			var roxo := Color("6a3fb0")
			for i in 4:
				_r(o, 44 - i * 3, 60 + y + i * 15, 38 + i * 6, 15, roxo)
			_r(o, 46 + passo * 0.6, 120, 12, 4, Color("3a2266"))
			_r(o, 68 - passo * 0.6, 120, 12, 4, Color("3a2266"))
			_r(o, 52, 38 + y, 24, 22, PELE)
			_r(o, 52, 52 + y, 24, 16, Color("e6e6ee"))
			_r(o, 38, 32 + y, 52, 7, roxo.darkened(0.25))
			for i in 4:
				_r(o, 50 + i * 3, 24 + y - i * 8, 28 - i * 7, 9, roxo)
			_r(o, 92 + golpe * 0.6, 30 + y, 5, 92, Color("8a6a42"))
			_r(o, 86 + golpe * 0.6, 16 + y, 17, 17, Color("7fe0ff"))
		4: # Arqueiro: capuz, aljava nas costas e arco alto.
			var mata := Color("2f7d3b")
			_r(o, 34, 44 + y, 10, 40, Color("8a6a42"))
			_r(o, 34, 36 + y, 3, 10, Color.white)
			_r(o, 40, 34 + y, 3, 12, Color.white)
			_r(o, 50 + passo, 92, 10, 32, Color("5b4327"))
			_r(o, 66 - passo, 92, 10, 32, Color("5b4327"))
			_r(o, 46, 52 + y, 32, 42, mata)
			_r(o, 46, 80 + y, 32, 5, Color("5b4327"))
			_r(o, 54, 28 + y, 24, 24, PELE)
			_r(o, 46, 20 + y, 28, 12, Color("245c2d"))
			_r(o, 44, 26 + y, 12, 28, Color("245c2d"))
			_r(o, 76, 62 + y, 22, 6, PELE)
			for i in 7: # arco em degraus
				_r(o, 88 + [0, 7, 11, 13, 11, 7, 0][i], 26 + y + i * 11, 5, 12, Color("c98b3a"))
			_r(o, 88 - golpe * 0.5, 30 + y, 2, 72, Color.white)
		5: # Sacerdote: manto branco largo, mitra dourada e cajado com sol.
			var branco := Color("e8e4d8")
			_r(o, 40, 58 + y, 46, 34, branco)
			_r(o, 34, 92 + y, 58, 30 - y, branco)
			_r(o, 58, 58 + y, 10, 64 - y, OURO)
			_r(o, 48 + passo * 0.6, 120, 12, 4, Color("8a6a42"))
			_r(o, 68 - passo * 0.6, 120, 12, 4, Color("8a6a42"))
			_r(o, 50, 34 + y, 26, 24, PELE)
			_r(o, 48, 20 + y, 30, 16, OURO)
			_r(o, 54, 8 + y, 18, 14, OURO)
			_r(o, 94 + golpe * 0.6, 34 + y, 5, 88, Color("b08a3e"))
			_r(o, 84 + golpe * 0.6, 20 + y, 25, 7, OURO)
			_r(o, 93 + golpe * 0.6, 11 + y, 7, 25, OURO)
		6: # Atirador: magro, chapéu com pena e besta na horizontal.
			var verde_claro := Color("35a07a")
			_r(o, 52 + passo, 96, 9, 28, Color("1d5b46"))
			_r(o, 65 - passo, 96, 9, 28, Color("1d5b46"))
			_r(o, 50, 60 + y, 26, 38, verde_claro)
			_r(o, 52, 38 + y, 22, 22, PELE)
			_r(o, 44, 34 + y, 40, 6, Color("8a6a42"))
			_r(o, 52, 26 + y, 22, 9, Color("8a6a42"))
			_r(o, 48, 14 + y, 5, 18, Color("d94b4b"))
			_r(o, 66 - golpe * 0.2, 68 + y, 40, 6, Color("6b4c30"))
			_r(o, 98 - golpe * 0.2, 56 + y, 5, 30, ACO)
		7: # Inimigo resistente: enorme, sem pescoço, ombros de pedra e clava.
			var vinho := Color("5d2a4a")
			_r(o, 34 + passo * 0.7, 98, 20, 26, Color("2e1526"))
			_r(o, 70 - passo * 0.7, 98, 20, 26, Color("2e1526"))
			_r(o, 24, 46 + y, 76, 56, vinho)
			_r(o, 18, 38 + y, 28, 22, Color("8f949c"))
			_r(o, 80, 38 + y, 26, 22, Color("8f949c"))
			_r(o, 48, 26 + y, 34, 28, Color("6f8f86"))
			_r(o, 70, 34 + y, 8, 5, Color("ff5a3a"))
			_r(o, 74, 48 + y, 5, 9, Color("f0e6cf"))
			_r(o, 56, 48 + y, 5, 9, Color("f0e6cf"))
			_r(o, 100 + golpe * 0.4, 60 + y, 8, 40, Color("6b4c30"))
			_r(o, 95 + golpe * 0.4, 28 + y, 18, 34, Color("4a3320"))
		8: # Infantaria pesada aliada: couraça larga, elmo fechado, escudo torre e maça.
			_r(o, 40 + passo * 0.7, 98, 16, 26, Color("1d5b46"))
			_r(o, 66 - passo * 0.7, 98, 16, 26, Color("1d5b46"))
			_r(o, 34, 48 + y, 56, 54, ACO)
			_r(o, 34, 78 + y, 56, 8, Color("35a07a"))
			_r(o, 26, 44 + y, 22, 16, Color("9aa3b0"))
			_r(o, 48, 20 + y, 30, 30, Color("9aa3b0"))
			_r(o, 58, 32 + y, 20, 5, Color("20242c"))
			_r(o, 58, 12 + y, 8, 10, Color("35a07a"))
			_r(o, 88 + golpe * 0.4, 34 + y, 6, 50, Color("6b4c30"))
			_r(o, 82 + golpe * 0.4, 22 + y, 18, 18, Color("7d8694"))
			_r(o, 70, 54 + y, 26, 58, Color("3568c9"))
			_r(o, 80, 60 + y, 6, 46, Color.white)
			_r(o, 74, 76 + y, 18, 6, Color.white)
		9: # Projéteis inimigo: encurvado, focinho comprido e zarabatana.
			_r(o, 48 + passo, 98, 10, 26, Color("4b1a22"))
			_r(o, 64 - passo, 98, 10, 26, Color("4b1a22"))
			_r(o, 40, 64 + y, 36, 38, Color("b3353a"))
			_r(o, 34, 52 + y, 12, 34, Color("6b4c30"))
			_r(o, 52, 40 + y, 26, 24, Color("7f9a4a"))
			_r(o, 74, 48 + y, 14, 9, Color("7f9a4a"))
			_r(o, 44, 32 + y, 28, 12, Color("4b1a22"))
			_r(o, 68, 44 + y, 5, 5, Color("ffdf3a"))
			_r(o, 74 - golpe * 0.2, 58 + y, 44, 6, Color("c9b27a"))
		10: # Curandeiro aliado: túnica clara, capuz verde e lanterna com cruz.
			_r(o, 46, 56 + y, 34, 40, Color("dfeee4"))
			_r(o, 42, 92 + y, 42, 30 - y, Color("dfeee4"))
			_r(o, 50 + passo * 0.6, 120, 10, 4, Color("8a6a42"))
			_r(o, 66 - passo * 0.6, 120, 10, 4, Color("8a6a42"))
			_r(o, 52, 34 + y, 24, 22, PELE)
			_r(o, 46, 26 + y, 30, 12, Color("35a07a"))
			_r(o, 44, 32 + y, 10, 28, Color("35a07a"))
			_r(o, 58, 66 + y, 8, 24, Color("d23f3f"))
			_r(o, 50, 74 + y, 24, 8, Color("d23f3f"))
			_r(o, 78 + golpe * 0.5, 62 + y, 18, 6, PELE)
			_r(o, 92 + golpe * 0.5, 60 + y, 16, 22, Color("8affa5"))
			_r(o, 92 + golpe * 0.5, 56 + y, 16, 5, Color("8a6a42"))
		11: # Curandeiro inimigo: máscara de osso, manto escuro e cajado de caveira.
			_r(o, 42, 60 + y, 40, 36, Color("4b1a22"))
			_r(o, 38, 92 + y, 48, 30 - y, Color("4b1a22"))
			_r(o, 46 + passo * 0.6, 120, 12, 4, Color("20090d"))
			_r(o, 66 - passo * 0.6, 120, 12, 4, Color("20090d"))
			_r(o, 50, 34 + y, 28, 28, Color("f0e6cf"))
			_r(o, 66, 42 + y, 7, 7, Color("20090d"))
			_r(o, 44, 26 + y, 8, 20, Color("b3353a"))
			_r(o, 54, 20 + y, 8, 16, Color("b3353a"))
			_r(o, 66, 24 + y, 8, 12, Color("b3353a"))
			_r(o, 94 + golpe * 0.6, 40 + y, 5, 82, Color("6b4c30"))
			_r(o, 87 + golpe * 0.6, 24 + y, 19, 18, Color("8affa5"))
			_r(o, 98 + golpe * 0.6, 30 + y, 5, 5, Color("20090d"))
		12: # Chefe Hargo Vult: crosta de sal, lampião no peito, corrente e picareta.
			var couro := Color("4a4038")
			var sal := Color("e4e8ee")
			_r(o, 36 + passo * 0.6, 96, 20, 28, Color("2b2520"))
			_r(o, 68 - passo * 0.6, 96, 20, 28, Color("2b2520"))
			_r(o, 26, 46 + y, 72, 54, couro)
			_r(o, 20, 36 + y, 30, 24, sal)
			_r(o, 26, 28 + y, 12, 10, sal)
			_r(o, 80, 40 + y, 20, 18, sal)
			_r(o, 26, 88 + y, 72, 8, Color("8f949c"))
			for i in 5:
				_r(o, 28 + i * 14, 86 + y, 8, 12, Color("5c6068"))
			_r(o, 50, 18 + y, 32, 32, Color("9aa8a4"))
			_r(o, 46, 10 + y, 40, 12, Color("c9962f"))
			_r(o, 62, 4 + y, 12, 10, Color("fff3a0"))
			_r(o, 70, 28 + y, 8, 6, Color("ff5a3a"))
			_r(o, 56, 40 + y, 28, 12, sal)
			_r(o, 54, 62 + y, 16, 18, Color("ffb52e"))
			_r(o, 52, 58 + y, 20, 5, Color("2b2520"))
			_r(o, 98 + golpe * 0.3, 26 + y, 6, 70, Color("6b4c30"))
			_r(o, 84 + golpe * 0.3, 22 + y, 34, 8, ACO)
			_r(o, 80 + golpe * 0.3, 28 + y, 8, 8, ACO)
			_r(o, 114 + golpe * 0.3, 28 + y, 8, 8, ACO)


# Flecha, orbe e clarão. Brancos: a cor vem dos dados.
func _formas() -> void:
	_img.fill_rect(Rect2(544, 771, 40, 4), Color.white)
	_img.fill_rect(Rect2(580, 769, 6, 8), Color.white)
	_img.fill_rect(Rect2(586, 771, 6, 4), Color.white)
	_disco(Vector2(616, 784), 15.0, 1.0)
	_disco(Vector2(704, 832), 62.0, 0.4)


func _disco(centro: Vector2, raio: float, alfa_interno: float) -> void:
	_img.lock()
	for x in range(int(centro.x - raio), int(centro.x + raio) + 1):
		for y in range(int(centro.y - raio), int(centro.y + raio) + 1):
			var d: float = centro.distance_to(Vector2(x, y))
			if d <= raio:
				_img.set_pixel(x, y, Color(1, 1, 1, 1.0 if d > raio - 5.0 else alfa_interno))
	_img.unlock()


func _caido(tipo: int, o: Vector2, q: int) -> void:
	var cor: Color = [Color("2f63d6"), Color("35a07a"), Color("b3353a"), Color("6a3fb0"), Color("2f7d3b"), Color("e8e4d8"), Color("35a07a"), Color("5d2a4a"), ACO, Color("b3353a"), Color("dfeee4"), Color("4b1a22"), Color("4a4038")][tipo]
	var cabeca: Color = [OURO, ACO, Color("7f9a4a"), Color("6a3fb0"), Color("245c2d"), OURO, Color("8a6a42"), Color("6f8f86"), Color("9aa3b0"), Color("7f9a4a"), Color("35a07a"), Color("f0e6cf"), Color("e4e8ee")][tipo]
	if q == 0:
		_r(o, 40, 80, 44, 40, cor)
		_r(o, 70, 62, 26, 24, cabeca)
	else:
		_r(o, 30, 106, 58, 18, cor)
		_r(o, 88, 104, 22, 20, cabeca)


func _fortaleza(o: Vector2, pedra: Color, bandeira: Color, espinhos: bool) -> void:
	var escura := pedra.darkened(0.3)
	_r(o, 44, 110, 168, 146, pedra, 2 * C)
	for torre in [20.0, 180.0]:
		_r(o, torre, 70, 56, 186, pedra.lightened(0.08), 2 * C)
		if espinhos: # pontas em degraus
			for i in 5:
				_r(o, torre + i * 5, 62 - i * 8, 56 - i * 10, 8, escura, 2 * C)
		else: # ameias
			for i in 3:
				_r(o, torre + i * 20, 56, 16, 14, pedra.lightened(0.08), 2 * C)
		_r(o, torre + 22, 100, 12, 24, escura, 2 * C)
	for i in 5:
		_r(o, 80 + i * 20, 96, 14, 14, pedra, 2 * C)
	_r(o, 100, 176, 56, 80, Color("2b2024"), 2 * C)
	_r(o, 126, 20, 5, 90, Color("6b4c30"), 2 * C)
	_r(o, 131, 22, 48, 28, bandeira, 2 * C)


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
