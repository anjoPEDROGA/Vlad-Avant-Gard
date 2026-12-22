extends "res://testes/funcionais/testes_campanha.gd"
# Testes da Fase 5: sons, limites de vozes, volumes e configurações de áudio.
# Rode com --audio-driver Dummy, o driver mudo que o Godot usa quando não há
# dispositivo de áudio. Estes testes não dizem se os sons são agradáveis.

const DO_JOGO := ["golpe", "disparo", "impacto", "giro", "grito", "fogo", "gelo", "perfurante", "flechas", "cura", "escudo",
	"investida", "muralha", "barreira", "meteoro", "recuo", "certeiro", "julgamento", "bencao",
	"pocao", "recrutar", "morte", "fortaleza", "moeda", "clique", "bloqueio", "vitoria", "derrota"]

var audio: Node
var configuracoes: Node


func _testes() -> Array:
	audio = root.get_node("Audio")
	configuracoes = root.get_node("Configuracoes")
	return [
		["58", "Arquivos de som inteiros e sem distorção", "_arquivos_de_som"],
		["59", "Cada acontecimento toca o seu som", "_acontecimentos"],
		["60", "Limites de vozes, repetição e prioridade", "_limites"],
		["61", "64 unidades: vozes e pico sob controle", "_multidao_sonora"],
		["62", "Volume, mudo e botões das configurações", "_volumes"],
		["63", "Áudio salvo, configuração antiga e inválida", "_persistencia"],
		["64", "Som durante a pausa", "_som_na_pausa"],
		["65", "Sem dispositivo de áudio", "_sem_dispositivo"],
		["66", "Desvio das fileiras é só visual", "_desvio_visual"],
	]


func _esperar_silencio() -> void:
	var limite := OS.get_ticks_msec() + 4000
	while audio.vozes_ativas() > 0 and OS.get_ticks_msec() < limite:
		yield(self, "idle_frame")
	yield(create_timer(0.3), "timeout")


func _arquivos_de_som() -> void:
	var ids := []
	var maior := 0.0
	for som in audio.SONS.lista:
		ids.append(som.id)
		var dados: PoolByteArray = som.arquivo.data
		_conferir(som.arquivo.format == AudioStreamSample.FORMAT_16_BITS and som.arquivo.loop_mode == AudioStreamSample.LOOP_DISABLED, som.id + ": formato ou repetição")
		var leitor := StreamPeerBuffer.new()
		leitor.data_array = dados
		var pico := 0.0
		var energia := 0.0
		var ultima := 0.0
		var quantidade := dados.size() / 2
		for _i in quantidade:
			ultima = leitor.get_16() / 32768.0
			pico = max(pico, abs(ultima))
			energia += ultima * ultima
		_conferir(pico > 0.5 and pico < 0.99, "%s: pico %.2f" % [som.id, pico])
		_conferir(sqrt(energia / quantidade) > 0.02, som.id + ": quase mudo")
		_conferir(abs(ultima) < 0.02, "%s: termina com estalo (%.3f)" % [som.id, ultima])
		var duracao: float = som.arquivo.get_length()
		_conferir(duracao > 0.03 and duracao < 2.0, "%s: %.2f s" % [som.id, duracao])
		maior = max(maior, duracao)
	for id in DO_JOGO:
		_conferir(id in ids, "falta o som " + id)
	for classe in campanha.DADOS.classes:
		for habilidade in classe.habilidades:
			_conferir(habilidade.som in ids, habilidade.nome + " sem som")
	_anotar("%d sons, sem distorção nem estalo no fim, o mais longo com %.1f s" % [ids.size(), maior])
	yield(self, "idle_frame")


func _acontecimentos() -> void:
	audio.tocados.clear()
	for i in 4:
		_jogo(CLASSES_IDS[i], 500)
		campanha.perfil.herois[HEROIS_IDS[i]].xp = 2340 # nível 10: as quatro habilidades
		yield(_abrir_batalha(), "completed")
		batalha.registro.fortalezas[INIMIGO].definir_vida(1e6)
		var jogador = JogadorSimulado.new()
		for passo in 60 * 30:
			jogador.jogar(batalha, DT)
			batalha.avancar(DT)
			if batalha.resultado != null:
				break
			if passo % 6 == 0:
				yield(self, "idle_frame")
		_soltar_tudo()
		# As que o jogador simulado não chegou a usar.
		var heroi: Node2D = batalha.heroi
		for h in 4:
			var _alvo := _inimigo(heroi.position.x + 100.0)
			heroi.virar(1.0)
			heroi.vida = heroi.vida_maxima * 0.5
			heroi.habilidades.mana = 100.0
			heroi.habilidades.carga = 100.0
			heroi.habilidades._recargas = [0.0, 0.0, 0.0, 0.0]
			_conferir(batalha.usar_habilidade(h) == 0, "%s recusada" % heroi.habilidades.lista[h].nome)
			_avancar(0.6)
			yield(create_timer(0.2), "timeout")
		batalha.heroi.vida = 1.0
		batalha.economia.ganhar(100, "teste")
		batalha.usar_pocao(0)
		if i % 2 == 0:
			_vencer()
		else:
			batalha.heroi.receber_dano(1e9, INIMIGO)
		yield(_quadros(2), "completed")
	yield(_esperar_silencio(), "completed")
	_apertar("Resultado/Caixa/Continuar")
	yield(_quadros(4), "completed")
	campanha.perfil.moedas = 400
	campanha.aprimorar(campanha.perfil.protagonista, 0)
	yield(_abrir_batalha(), "completed")
	batalha.economia.gastar(batalha.economia.ouro, "teste")
	yield(_teclar(KEY_1), "completed")
	for id in DO_JOGO:
		_conferir(audio.tocados.get(id, 0) > 0, "não tocou: " + id)
	# Botão desabilitado: o clique do mouse soa como bloqueio.
	var antes: int = audio.tocados.get("bloqueio", 0)
	yield(create_timer(0.3), "timeout")
	var botao := Button.new()
	botao.disabled = true
	current_scene.add_child(botao)
	var evento := InputEventMouseButton.new()
	evento.button_index = BUTTON_LEFT
	evento.pressed = true
	botao.emit_signal("gui_input", evento)
	_conferir(audio.tocados.get("bloqueio", 0) == antes + 1, "botão desabilitado sem som")
	_anotar("os %d sons tocaram a partir do próprio jogo, com as 4 classes" % DO_JOGO.size())


func _limites() -> void:
	yield(_ir("menu"), "completed")
	yield(_esperar_silencio(), "completed")
	audio._ultimo.clear()
	_conferir(audio.tocar("golpe") and not audio.tocar("golpe"), "repetiu sem intervalo")
	yield(create_timer(0.1), "timeout")
	_conferir(audio.tocar("golpe"), "não repetiu depois do intervalo")
	# Sem intervalo, sobra o limite de cópias.
	for _i in 10:
		audio._ultimo.clear()
		audio.tocar("grito")
	_conferir(audio.vozes_ativas("grito") == 2, "cópias de grito: %d" % audio.vozes_ativas("grito"))
	yield(_esperar_silencio(), "completed")
	for _volta in 5:
		for som in audio.SONS.lista:
			if som.prioridade <= 3:
				audio._ultimo.clear()
				audio.tocar(som.id)
	var cheias: int = audio.vozes_ativas()
	_conferir(cheias == audio.VOZES, "vozes: %d" % cheias)
	audio._ultimo.clear()
	_conferir(audio.tocar("vitoria") and audio.vozes_ativas("vitoria") == 1 and audio.vozes_ativas() == audio.VOZES, "o som importante não tomou lugar")
	audio._ultimo.clear()
	_conferir(not audio.tocar("golpe") or audio.vozes_ativas() <= audio.VOZES, "passou do limite")
	_anotar("máximo de %d vozes; 2 cópias de grito em 10 pedidos; vitória entra mesmo com tudo ocupado" % cheias)
	yield(_esperar_silencio(), "completed")


func _multidao_sonora() -> void:
	_abrir({"inimigos": [], "ouro_inicial": 100000, "largura_campo": 1366.0, "vida_fortaleza_jogador": 1e8, "vida_fortaleza_inimiga": 1e8, "morte_do_heroi_derrota": false})
	configuracoes.definir("volume_geral", 100)
	configuracoes.definir("volume_efeitos", 100)
	for i in 3:
		batalha.recrutar_heroi(i)
	for i in 28:
		batalha.recrutar(i % 4)
	for i in 32:
		batalha._criar_com_ia(ESTAGIO.inimigos[i % ESTAGIO.inimigos.size()], INIMIGO)
	_conferir(batalha.registro.total() == 64, "unidades: %d" % batalha.registro.total())
	audio.recusados = 0
	audio.tocados.clear()
	var vozes := 0
	var pico := -200.0
	batalha.set_process(true)
	var fim := OS.get_ticks_msec() + 12000
	while OS.get_ticks_msec() < fim:
		yield(self, "idle_frame")
		vozes = int(max(vozes, audio.vozes_ativas()))
		pico = max(pico, AudioServer.get_bus_peak_volume_left_db(0, 0))
	batalha.set_process(false)
	var total := 0
	for id in audio.tocados:
		total += audio.tocados[id]
	_conferir(vozes <= audio.VOZES, "vozes: %d" % vozes)
	_conferir(total > 20, "quase nada tocou: %d" % total)
	_conferir(pico > -40.0, "a mistura não foi medida: %.1f dB" % pico)
	_conferir(pico < 0.0, "estourou: %.1f dB" % pico)
	configuracoes.restaurar_padrao()
	_anotar("em 12 s com volume em 100%%: %d sons tocados, %d recusados, até %d vozes, pico de %.1f dB" % [total, audio.recusados, vozes, pico])


func _volumes() -> void:
	configuracoes.restaurar_padrao()
	yield(_ir("menu"), "completed")
	_apertar("Opcoes/Configuracoes")
	var padrao: float = AudioServer.get_bus_volume_db(0)
	_conferir(abs(db2linear(padrao) - 0.8) < 0.01, "volume padrão %.2f" % db2linear(padrao))
	_apertar("Configuracoes/Geral/Menos")
	_conferir(configuracoes.valores.volume_geral == 70 and abs(db2linear(AudioServer.get_bus_volume_db(0)) - 0.7) < 0.01, "geral")
	_conferir("70%" in current_scene.get_node("Configuracoes/Geral/Valor").text, "texto do volume")
	for _i in 5:
		_apertar("Configuracoes/Efeitos/Mais")
	_conferir(configuracoes.valores.volume_efeitos == 100, "passou de 100: %d" % configuracoes.valores.volume_efeitos)
	for _i in 12:
		_apertar("Configuracoes/Efeitos/Menos")
	_conferir(configuracoes.valores.volume_efeitos == 0 and AudioServer.get_bus_volume_db(1) <= -70.0, "zero não silenciou")
	_apertar("Configuracoes/Som")
	_conferir(AudioServer.is_bus_mute(0) and "desligado" in current_scene.get_node("Configuracoes/Som").text, "mudo")
	_apertar("Configuracoes/Som")
	_conferir(not AudioServer.is_bus_mute(0), "não voltou do mudo")
	_apertar("Configuracoes/Restaurar")
	_conferir(configuracoes.valores.volume_geral == 80 and configuracoes.valores.volume_efeitos == 80 and not configuracoes.valores.mudo, "restaurar padrão")
	_anotar("80%% para 70%% no botão; limites em 0 e 100%%; mudo liga e desliga; padrão restaurado" % [])


func _persistencia() -> void:
	configuracoes.definir("volume_geral", 30)
	configuracoes.definir("volume_efeitos", 60)
	configuracoes.definir("mudo", true)
	var valores: Dictionary = _reler()
	_conferir(valores.volume_geral == 30 and valores.volume_efeitos == 60 and valores.mudo, "não gravou: %s" % valores)
	var arquivo: String = salvamento.pasta_dados + "config.cfg"
	_escrever(arquivo, "[video]\n\ntela_cheia=false\nvsync=false\n")
	valores = _reler()
	_conferir(not valores.vsync and valores.volume_geral == 80 and valores.volume_efeitos == 80 and not valores.mudo, "arquivo da Fase 4: %s" % valores)
	_escrever(arquivo, "[video]\nvsync=true\n[audio]\nvolume_geral=900\nvolume_efeitos=\"alto\"\nmudo=3\n")
	valores = _reler()
	_conferir(valores.volume_geral == 100 and valores.volume_efeitos == 80 and not valores.mudo, "valores inválidos: %s" % valores)
	configuracoes.restaurar_padrao()
	_anotar("30%, 60% e mudo relidos do arquivo; arquivo da Fase 4 aberto com o som no padrão; valores inválidos corrigidos")
	yield(self, "idle_frame")


# Outra instância do serviço lê o arquivo do zero, como ao reabrir o jogo.
func _reler() -> Dictionary:
	var outra: Node = load("res://scripts/servicos/configuracoes.gd").new()
	root.add_child(outra)
	var valores: Dictionary = outra.valores.duplicate()
	outra.free()
	return valores


func _som_na_pausa() -> void:
	_jogo("guerreiro", 0)
	yield(_ir("batalha"), "completed")
	batalha = current_scene.batalha
	batalha.recrutar(0)
	yield(create_timer(3.0), "timeout")
	yield(_teclar(KEY_ESCAPE), "completed")
	yield(_esperar_silencio(), "completed")
	audio.tocados.clear()
	yield(create_timer(1.0), "timeout")
	_conferir(paused and audio.vozes_ativas() == 0 and audio.tocados.empty(), "a batalha fez som durante a pausa")
	_apertar("Pausa/Caixa/Abandonar")
	yield(_quadros(2), "completed")
	_conferir(audio.tocados.get("clique", 0) == 1 and audio.vozes_ativas("clique") == 1, "o menu da pausa ficou mudo")
	_apertar("Pausa/Confirmacao/Caixa/Nao")
	_apertar("Pausa/Caixa/Continuar")
	_conferir(not paused, "não continuou")
	_anotar("nenhum som da batalha em 1 s de pausa; os botões da pausa continuam soando")
	navegacao.ir_para("menu")
	yield(_quadros(3), "completed")


func _sem_dispositivo() -> void:
	audio._ultimo.clear()
	_conferir(audio.tocar("moeda"), "tocar falhou com o driver mudo")
	_jogo("mago", 0)
	yield(_abrir_batalha(), "completed")
	_avancar(5.0)
	_conferir(batalha._tempo > 4.9 and batalha.resultado == null, "a batalha não avançou")
	_anotar("com o driver mudo, o jogo e o serviço de áudio seguem normais; não testado sem placa de som de verdade")


# Os mesmos comandos dão a mesma batalha com e sem o desvio do desenho.
func _desvio_visual() -> void:
	var finais := []
	for com_desvio in [true, false]:
		_jogo("mago", 0)
		yield(_ir("batalha"), "completed")
		# Batalha nova, parada desde o início: a primeira já andou alguns quadros
		# em tempo real, em quantidade que varia.
		current_scene.iniciar()
		batalha = current_scene.batalha
		batalha.set_process(false)
		var jogador = JogadorSimulado.new()
		var desviou := false
		for passo in 60 * 45:
			jogador.jogar(batalha, DT)
			batalha.avancar(DT)
			for lado in batalha.registro.unidades:
				for u in lado:
					desviou = desviou or u.offset.x != 0.0
					if not com_desvio:
						u.desviar_desenho(0.0)
			if passo % 300 == 0:
				yield(self, "idle_frame")
		_soltar_tudo()
		_conferir(desviou, "o desenho não foi desviado")
		var retrato := str(batalha.heroi.vida, batalha.economia.ouro, batalha.registro.fortalezas[1].vida)
		for lado in batalha.registro.unidades:
			for u in lado:
				retrato += str(u.position, u.vida)
		finais.append(retrato)
	_conferir(finais[0] == finais[1], "o desvio mudou a batalha")
	_anotar("45 s de batalha terminaram com as mesmas posições, vidas e ouro")
