extends SceneTree
# Gera os sons provisórios, por síntese, em audio/efeitos/. Nada é baixado nem
# copiado de outro lugar. A semente é fixa: rodar de novo dá os mesmos arquivos.
#
#   Godot --no-window --path . --script res://ferramentas/gerar_sons_provisorios.gd
#
# Cada som é uma lista de camadas:
#   [onda, frequência inicial, final, início (s), duração (s), ataque (s), volume, corte]
# O corte só vale para o ruído: 0 a 1, do mais abafado ao mais brilhante.

const TAXA := 22050
const PICO := 0.8
const SENO := 0
const TRIANGULO := 1
const QUADRADA := 2
const RUIDO := 3

const SONS := {
	"golpe": [[RUIDO, 0, 0, 0.0, 0.07, 0.002, 0.9, 0.45], [TRIANGULO, 190, 80, 0.0, 0.12, 0.002, 0.8, 0]],
	"disparo": [[RUIDO, 0, 0, 0.0, 0.05, 0.002, 0.5, 0.8], [TRIANGULO, 900, 380, 0.0, 0.11, 0.002, 0.6, 0]],
	"impacto": [[RUIDO, 0, 0, 0.0, 0.06, 0.001, 0.8, 0.3], [SENO, 260, 110, 0.0, 0.09, 0.001, 0.7, 0]],
	"giro": [[RUIDO, 0, 0, 0.0, 0.16, 0.07, 0.6, 0.5], [RUIDO, 0, 0, 0.13, 0.2, 0.08, 0.8, 0.6], [TRIANGULO, 180, 420, 0.0, 0.3, 0.05, 0.3, 0]],
	"grito": [[TRIANGULO, 165, 247, 0.0, 0.45, 0.04, 0.7, 0], [TRIANGULO, 247, 330, 0.06, 0.45, 0.04, 0.5, 0], [QUADRADA, 110, 165, 0.0, 0.4, 0.04, 0.12, 0]],
	"fogo": [[RUIDO, 0, 0, 0.0, 0.4, 0.03, 0.9, 0.18], [SENO, 150, 60, 0.0, 0.35, 0.01, 0.7, 0]],
	"gelo": [[SENO, 1568, 1480, 0.0, 0.3, 0.003, 0.4, 0], [SENO, 2093, 1975, 0.06, 0.3, 0.003, 0.35, 0], [SENO, 2637, 2489, 0.12, 0.35, 0.003, 0.3, 0], [RUIDO, 0, 0, 0.0, 0.2, 0.02, 0.15, 0.9]],
	"perfurante": [[TRIANGULO, 1300, 260, 0.0, 0.22, 0.002, 0.7, 0], [RUIDO, 0, 0, 0.0, 0.14, 0.01, 0.4, 0.7]],
	"flechas": [[RUIDO, 0, 0, 0.0, 0.07, 0.01, 0.6, 0.7], [RUIDO, 0, 0, 0.09, 0.07, 0.01, 0.6, 0.6], [RUIDO, 0, 0, 0.17, 0.07, 0.01, 0.6, 0.7], [RUIDO, 0, 0, 0.26, 0.08, 0.01, 0.6, 0.5], [TRIANGULO, 700, 300, 0.0, 0.3, 0.02, 0.3, 0]],
	"cura": [[SENO, 523, 523, 0.0, 0.3, 0.02, 0.5, 0], [SENO, 659, 659, 0.09, 0.3, 0.02, 0.5, 0], [SENO, 784, 784, 0.18, 0.4, 0.02, 0.5, 0]],
	"escudo": [[SENO, 392, 392, 0.0, 0.45, 0.08, 0.5, 0], [SENO, 587, 587, 0.0, 0.45, 0.1, 0.4, 0], [TRIANGULO, 196, 294, 0.0, 0.3, 0.05, 0.3, 0]],
	"investida": [[RUIDO, 0, 0, 0.0, 0.18, 0.05, 0.6, 0.35], [TRIANGULO, 110, 330, 0.0, 0.2, 0.03, 0.6, 0], [TRIANGULO, 160, 60, 0.16, 0.16, 0.002, 0.8, 0]],
	"muralha": [[QUADRADA, 98, 92, 0.0, 0.3, 0.004, 0.2, 0], [SENO, 392, 380, 0.0, 0.4, 0.002, 0.5, 0], [SENO, 1046, 1020, 0.0, 0.25, 0.002, 0.25, 0], [RUIDO, 0, 0, 0.0, 0.08, 0.002, 0.6, 0.5]],
	"barreira": [[SENO, 440, 880, 0.0, 0.3, 0.05, 0.45, 0], [SENO, 660, 1320, 0.05, 0.35, 0.05, 0.3, 0]],
	"meteoro": [[TRIANGULO, 880, 110, 0.0, 0.3, 0.02, 0.4, 0], [RUIDO, 0, 0, 0.26, 0.6, 0.004, 1.0, 0.1], [SENO, 110, 38, 0.26, 0.6, 0.004, 0.9, 0]],
	"recuo": [[RUIDO, 0, 0, 0.0, 0.16, 0.04, 0.5, 0.75], [TRIANGULO, 620, 280, 0.0, 0.16, 0.01, 0.5, 0]],
	"certeiro": [[TRIANGULO, 220, 260, 0.0, 0.12, 0.05, 0.4, 0], [TRIANGULO, 1760, 180, 0.12, 0.35, 0.002, 0.8, 0], [RUIDO, 0, 0, 0.12, 0.2, 0.002, 0.6, 0.6]],
	"julgamento": [[SENO, 784, 523, 0.0, 0.18, 0.005, 0.45, 0], [SENO, 262, 131, 0.14, 0.4, 0.003, 0.8, 0], [RUIDO, 0, 0, 0.14, 0.2, 0.003, 0.5, 0.25]],
	"bencao": [[SENO, 523, 523, 0.0, 0.7, 0.05, 0.35, 0], [SENO, 659, 659, 0.08, 0.7, 0.05, 0.35, 0], [SENO, 784, 784, 0.16, 0.7, 0.05, 0.35, 0], [SENO, 1047, 1047, 0.24, 0.8, 0.05, 0.35, 0]],
	"curar": [[SENO, 880, 988, 0.0, 0.12, 0.01, 0.5, 0], [SENO, 1175, 1175, 0.07, 0.18, 0.01, 0.4, 0]],
	"explosao": [[RUIDO, 0, 0, 0.0, 0.45, 0.002, 1.0, 0.14], [SENO, 140, 42, 0.0, 0.4, 0.002, 0.9, 0]],
	"aviso": [[QUADRADA, 392, 392, 0.0, 0.16, 0.005, 0.35, 0], [QUADRADA, 392, 392, 0.24, 0.16, 0.005, 0.35, 0], [QUADRADA, 523, 554, 0.48, 0.5, 0.005, 0.4, 0], [TRIANGULO, 98, 196, 0.0, 1.0, 0.3, 0.6, 0]],
	"chefe": [[TRIANGULO, 98, 92, 0.0, 0.9, 0.02, 0.9, 0], [QUADRADA, 73, 69, 0.35, 1.1, 0.02, 0.35, 0], [TRIANGULO, 147, 139, 0.35, 1.1, 0.02, 0.6, 0], [RUIDO, 0, 0, 0.0, 0.5, 0.004, 0.6, 0.1]],
	"pocao": [[SENO, 300, 520, 0.0, 0.09, 0.01, 0.7, 0], [SENO, 340, 600, 0.11, 0.09, 0.01, 0.7, 0], [SENO, 400, 760, 0.22, 0.14, 0.01, 0.7, 0]],
	"recrutar": [[TRIANGULO, 330, 330, 0.0, 0.11, 0.005, 0.7, 0], [TRIANGULO, 440, 440, 0.1, 0.18, 0.005, 0.7, 0]],
	"morte": [[TRIANGULO, 280, 80, 0.0, 0.28, 0.005, 0.7, 0], [RUIDO, 0, 0, 0.1, 0.15, 0.02, 0.4, 0.2]],
	"fortaleza": [[RUIDO, 0, 0, 0.0, 0.22, 0.002, 0.9, 0.12], [SENO, 95, 50, 0.0, 0.25, 0.002, 0.9, 0]],
	"moeda": [[SENO, 988, 988, 0.0, 0.08, 0.002, 0.6, 0], [SENO, 1319, 1319, 0.07, 0.28, 0.002, 0.6, 0], [SENO, 2637, 2637, 0.07, 0.12, 0.002, 0.15, 0]],
	"clique": [[TRIANGULO, 720, 560, 0.0, 0.045, 0.002, 0.8, 0]],
	"bloqueio": [[QUADRADA, 175, 165, 0.0, 0.08, 0.004, 0.5, 0], [QUADRADA, 131, 125, 0.1, 0.11, 0.004, 0.5, 0]],
	"vitoria": [[TRIANGULO, 523, 523, 0.0, 0.18, 0.005, 0.6, 0], [TRIANGULO, 659, 659, 0.15, 0.18, 0.005, 0.6, 0], [TRIANGULO, 784, 784, 0.3, 0.18, 0.005, 0.6, 0], [TRIANGULO, 1047, 1047, 0.45, 0.7, 0.005, 0.6, 0], [SENO, 523, 523, 0.45, 0.7, 0.01, 0.4, 0], [SENO, 784, 784, 0.45, 0.7, 0.01, 0.3, 0]],
	"derrota": [[TRIANGULO, 392, 392, 0.0, 0.28, 0.01, 0.6, 0], [TRIANGULO, 330, 330, 0.24, 0.28, 0.01, 0.6, 0], [TRIANGULO, 262, 262, 0.48, 0.28, 0.01, 0.6, 0], [TRIANGULO, 196, 185, 0.72, 0.7, 0.01, 0.7, 0], [SENO, 98, 92, 0.72, 0.7, 0.02, 0.5, 0]],
}

var _sorteio := RandomNumberGenerator.new()


func _init() -> void:
	for nome in SONS:
		_sorteio.seed = hash(nome)
		var erro := _gravar("res://audio/efeitos/%s.wav" % nome, _sintetizar(SONS[nome]))
		print("%s %s" % [nome, "ok" if erro == OK else "ERRO %d" % erro])
	quit()


func _sintetizar(camadas: Array) -> PoolRealArray:
	var total := 0.0
	for c in camadas:
		total = max(total, c[3] + c[4])
	var amostras := PoolRealArray()
	amostras.resize(int(total * TAXA) + 1)
	amostras.fill(0.0)
	for c in camadas:
		var fase := 0.0
		var filtrado := 0.0
		var quantidade := int(c[4] * TAXA)
		var inicio := int(c[3] * TAXA)
		for i in quantidade:
			var fracao: float = i / float(quantidade)
			fase = fmod(fase + lerp(c[1], c[2], fracao) / TAXA, 1.0)
			var valor := 0.0
			match c[0]:
				SENO:
					valor = sin(fase * TAU)
				TRIANGULO:
					valor = 4.0 * abs(fase - 0.5) - 1.0
				QUADRADA:
					valor = 1.0 if fase < 0.5 else -1.0
				RUIDO:
					filtrado += c[7] * (_sorteio.randf_range(-1.0, 1.0) - filtrado)
					valor = filtrado / sqrt(c[7]) # compensa o que o filtro tira
			# Sobe no ataque e cai até zero, para não estalar no fim.
			var envelope: float = min(1.0, i / (c[5] * TAXA)) * pow(1.0 - fracao, 1.6)
			amostras[inicio + i] += valor * envelope * c[6]
	var pico := 0.0
	for a in amostras:
		pico = max(pico, abs(a))
	for i in amostras.size():
		amostras[i] *= PICO / pico
	return amostras


func _gravar(caminho: String, amostras: PoolRealArray) -> int:
	var saida := StreamPeerBuffer.new()
	for a in amostras:
		saida.put_16(int(a * 32767.0))
	var som := AudioStreamSample.new()
	som.format = AudioStreamSample.FORMAT_16_BITS
	som.mix_rate = TAXA
	som.data = saida.data_array
	return som.save_to_wav(ProjectSettings.globalize_path(caminho))
