extends Node2D
# Benchmark independente do jogo. Mede o tempo de cada quadro com N unidades.
#
# Argumentos (todos opcionais):
#   --bench-unidades=32       quantidade de unidades, sem limite fixo
#   --bench-duracao=300       segundos medidos
#   --bench-aquecimento=15    segundos descartados no início
#   --bench-vsync=sim|nao
#   --bench-telacheia=sim|nao
#   --bench-csv=CAMINHO       resumo; o FPS por segundo vai para *_segundos.csv
#   --bench-captura=CAMINHO   PNG do viewport, tirado ANTES da medição

const Unidade := preload("res://testes/benchmark/unidade.gd")
const BarraVida := preload("res://testes/benchmark/barra_vida.gd")
const Projetil := preload("res://testes/benchmark/projetil.gd")
const ATLAS := preload("res://testes/benchmark/arte/atlas.png")

const SEMENTE := 20261221
const LIMITE_QUADRO_USEC := 33333
const QUADROS_POR_SEGUNDO_RESERVADOS := 2000

var _opcoes := {
	"unidades": "32",
	"duracao": "300",
	"aquecimento": "15",
	"vsync": "sim",
	"telacheia": "nao",
	"csv": "",
	"captura": "",
}
var _unidades := 0
var _duracao_usec := 0
var _aquecimento_usec := 0

var _tempos := PoolIntArray() # duração de cada quadro, em microssegundos
var _total := 0
var _medindo := false
var _terminou := false
var _captura_pendente := false
var _inicio_usec := 0
var _fim_medicao_usec := 0
var _anterior_usec := 0
var _draw_calls_soma := 0
var _draw_calls_max := 0
var _draw_calls_amostras := 0
var _texto_usec := 0
var _texto_quadros := 0

onready var _texto := $Texto


func _ready() -> void:
	_ler_argumentos()
	_unidades = int(max(1, int(_opcoes["unidades"])))
	_duracao_usec = int(max(1.0, float(_opcoes["duracao"])) * 1000000)
	_aquecimento_usec = int(max(0.0, float(_opcoes["aquecimento"])) * 1000000)
	_captura_pendente = _opcoes["captura"] != ""
	OS.vsync_enabled = _opcoes["vsync"] == "sim"
	OS.window_fullscreen = _opcoes["telacheia"] == "sim"
	_tempos.resize(int(_duracao_usec / 1000000.0 * QUADROS_POR_SEGUNDO_RESERVADOS))
	_criar_unidades()
	_criar_projeteis()
	_inicio_usec = OS.get_ticks_usec()
	_anterior_usec = _inicio_usec
	_texto_usec = _inicio_usec


func _ler_argumentos() -> void:
	for argumento in OS.get_cmdline_args():
		if not argumento.begins_with("--bench-") or argumento.find("=") < 0:
			continue
		var nome: String = argumento.substr(8, argumento.find("=") - 8)
		if _opcoes.has(nome):
			_opcoes[nome] = argumento.substr(argumento.find("=") + 1)
		else:
			push_warning("Argumento desconhecido: " + argumento)


func _criar_unidades() -> void:
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = SEMENTE
	for i in _unidades:
		var u := Sprite.new()
		u.texture = ATLAS
		u.hframes = 8
		u.vframes = 8
		u.set_script(Unidade)
		var esquerda: bool = i % 2 == 0
		u.tipo = (i / 2) % 4
		u.x_min = 64.0 if esquerda else 640.0
		u.x_max = 726.0 if esquerda else 1302.0
		u.velocidade = sorteio.randf_range(40.0, 110.0)
		u.direcao = 1.0 if esquerda else -1.0
		u.flip_h = not esquerda
		u.passo = sorteio.randi_range(0, 23)
		# Distribui em profundidade; quem está mais abaixo é desenhado por último.
		u.position = Vector2(
			sorteio.randf_range(u.x_min, u.x_max),
			420.0 + 280.0 * i / max(1, _unidades - 1))
		var barra := Node2D.new()
		barra.set_script(BarraVida)
		barra.name = "Barra"
		barra.atlas = ATLAS
		barra.position = Vector2(0, -62)
		u.add_child(barra)
		$Unidades.add_child(u)


func _criar_projeteis() -> void:
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = SEMENTE + 1
	for i in int(ceil(_unidades / 4.0)):
		var p := Sprite.new()
		p.texture = ATLAS
		p.region_enabled = true
		p.region_rect = BarraVida.BRANCO
		p.scale = Vector2(6, 1.5)
		p.modulate = Color(1.0, 0.85, 0.4)
		p.set_script(Projetil)
		var da_esquerda: bool = i % 2 == 0
		var y := sorteio.randf_range(420.0, 680.0)
		p.origem = Vector2(200.0 if da_esquerda else 1166.0, y)
		p.destino = Vector2(1166.0 if da_esquerda else 200.0, y)
		p.duracao = sorteio.randf_range(0.9, 1.6)
		p.tempo = sorteio.randf_range(0.0, p.duracao)
		$Projeteis.add_child(p)


func _process(_delta: float) -> void:
	if _terminou:
		return
	var agora := OS.get_ticks_usec()
	var quadro := agora - _anterior_usec
	_anterior_usec = agora

	if _medindo:
		if _total < _tempos.size():
			_tempos[_total] = quadro
			_total += 1
		if agora >= _fim_medicao_usec or _total >= _tempos.size():
			_terminou = true
			_finalizar()
			return
	else:
		var decorrido := agora - _inicio_usec
		if _captura_pendente and decorrido >= _aquecimento_usec / 2:
			_captura_pendente = false
			_capturar()
		if decorrido >= _aquecimento_usec:
			_medindo = true
			_fim_medicao_usec = agora + _duracao_usec

	_atualizar_texto(agora)


func _atualizar_texto(agora: int) -> void:
	_texto_quadros += 1
	var passado := agora - _texto_usec
	if passado < 1000000:
		return
	_texto.text = "FPS: %.1f | Unidades: %d" % [_texto_quadros * 1000000.0 / passado, _unidades]
	_texto_usec = agora
	_texto_quadros = 0
	if _medindo:
		var chamadas := int(Performance.get_monitor(Performance.RENDER_2D_DRAW_CALLS_IN_FRAME))
		_draw_calls_soma += chamadas
		_draw_calls_max = int(max(_draw_calls_max, chamadas))
		_draw_calls_amostras += 1


func _capturar() -> void:
	var img := get_viewport().get_texture().get_data()
	img.flip_y()
	print("BENCH captura: erro=%d" % img.save_png(_opcoes["captura"]))


func _finalizar() -> void:
	var soma := 0
	var acima := 0
	var por_segundo := []
	var janela_usec := 0
	var janela_quadros := 0
	var ordenados := []
	ordenados.resize(_total)
	for i in _total:
		var t: int = _tempos[i]
		ordenados[i] = t
		soma += t
		if t > LIMITE_QUADRO_USEC:
			acima += 1
		janela_usec += t
		janela_quadros += 1
		# Só janelas completas de 1 s contam para o menor e o maior FPS.
		if janela_usec >= 1000000:
			por_segundo.append(janela_quadros * 1000000.0 / janela_usec)
			janela_usec = 0
			janela_quadros = 0
	ordenados.sort()

	var menor := 0.0
	var maior := 0.0
	if not por_segundo.empty():
		menor = por_segundo.min()
		maior = por_segundo.max()
	var tamanho := OS.window_size
	var campos := [
		["unidades", _unidades],
		["vsync", "sim" if OS.vsync_enabled else "nao"],
		["modo", "tela cheia" if OS.window_fullscreen else "janela"],
		["resolucao_real", "%dx%d" % [tamanho.x, tamanho.y]],
		["renderizador", "GLES2" if OS.get_current_video_driver() == OS.VIDEO_DRIVER_GLES2 else "GLES3"],
		["placa", VisualServer.get_video_adapter_name()],
		["segundos_medidos", "%.2f" % (soma / 1000000.0)],
		["quadros", _total],
		["fps_medio", "%.2f" % (_total * 1000000.0 / max(1, soma))],
		["fps_menor_1s", "%.2f" % menor],
		["fps_maior_1s", "%.2f" % maior],
		["quadro_p95_ms", "%.2f" % _percentil(ordenados, 0.95)],
		["quadro_p99_ms", "%.2f" % _percentil(ordenados, 0.99)],
		["quadro_pior_ms", "%.2f" % _percentil(ordenados, 1.0)],
		["quadros_acima_33ms", acima],
		["draw_calls_medio", "%.1f" % (_draw_calls_soma / float(max(1, _draw_calls_amostras)))],
		["draw_calls_max", _draw_calls_max],
		["build_depuracao", "sim" if OS.is_debug_build() else "nao"],
	]
	var nomes := PoolStringArray()
	var valores := PoolStringArray()
	for campo in campos:
		nomes.append(campo[0])
		valores.append(str(campo[1]))
		print("BENCH %s=%s" % campo)

	var codigo := 0
	if _opcoes["csv"] != "":
		var linhas := PoolStringArray(["segundo,fps"])
		for i in por_segundo.size():
			linhas.append("%d,%.2f" % [i + 1, por_segundo[i]])
		var ok_resumo := _gravar(_opcoes["csv"], nomes.join(",") + "\n" + valores.join(","))
		var ok_segundos := _gravar(_opcoes["csv"].get_basename() + "_segundos.csv", linhas.join("\n"))
		codigo = 0 if ok_resumo and ok_segundos else 1
	get_tree().quit(codigo)


func _percentil(ordenados: Array, p: float) -> float:
	if ordenados.empty():
		return 0.0
	var indice := int(clamp(ceil(p * ordenados.size()) - 1, 0, ordenados.size() - 1))
	return ordenados[indice] / 1000.0


func _gravar(caminho: String, conteudo: String) -> bool:
	var arquivo := File.new()
	var erro := arquivo.open(caminho, File.WRITE)
	if erro != OK:
		push_error("Não foi possível gravar %s (erro %d)" % [caminho, erro])
		return false
	arquivo.store_string(conteudo + "\n")
	arquivo.close()
	return true
