extends "res://testes/funcionais/testes_batalha.gd"
# Testes da Fase 4: salvamento, perfil, telas da campanha, loja e recompensas.
# Exige --pasta-dados: nunca lê nem grava os salvamentos de quem joga.

const EstadoSave := {"VAZIO": 0, "OK": 1, "RECUPERADO": 2, "ILEGIVEL": 3, "VERSAO": 4}
const CLASSES_IDS := ["guerreiro", "mago", "arqueiro", "sacerdote"]

var salvamento: Node
var campanha: Node
var navegacao: Node
var _reais := ""


func _testes() -> Array:
	return [
		["39", "Novo jogo em cada espaço, pelo menu", "_novo_jogo"],
		["40", "Gravar, fechar o processo e reabrir", "_reabrir"],
		["41", "Arquivo danificado, vazio ou de outra versão", "_danificados"],
		["42", "Falha no meio da gravação", "_falha_na_gravacao"],
		["43", "Confirmação ao substituir e apagar", "_confirmacoes"],
		["44", "Valores inválidos no arquivo", "_valores_invalidos"],
		["45", "Compras na loja", "_compras"],
		["46", "Melhorias: compra e efeito na batalha", "_melhorias"],
		["47", "Estoque vai à batalha e volta com o gasto certo", "_estoque"],
		["48", "Bloqueio e liberação de estágios", "_estagios"],
		["49", "Recompensa cheia, parcial, zero e nunca em dobro", "_recompensas"],
		["50", "Pausa congela a batalha", "_pausa"],
		["51", "Abandonar a batalha", "_abandonar"],
		["52", "Carregamento e mensagens", "_carregamento"],
		["53", "Vinte trocas de tela sem sobras", "_trocas_de_tela"],
		["54", "Cinco estágios diferentes; morte do herói encerra", "_cinco_estagios"],
		["54b", "Ficar parado perde nos cinco estágios", "_parado_nos_estagios"],
		["55", "Menu só com o teclado", "_teclado"],
		["56", "Salvamentos de quem joga intocados", "_salvamentos_reais"],
	]


func _executar() -> void:
	salvamento = root.get_node("Salvamento")
	campanha = root.get_node("Campanha")
	navegacao = root.get_node("Navegacao")
	if salvamento.pasta_dados == "user://":
		print("RECUSADO: use --pasta-dados")
		quit(99)
		return
	_reais = _impressao_dos_reais()
	_limpar()
	._executar()


# --- apoio ---

func _limpar() -> void:
	campanha.perfil = null
	var pasta := Directory.new()
	if pasta.open(salvamento.pasta_dados + "saves") != OK:
		return
	pasta.list_dir_begin(true)
	var nome := pasta.get_next()
	while nome != "":
		pasta.remove(nome)
		nome = pasta.get_next()


func _arquivos(filtro := "") -> Array:
	var lista := []
	var pasta := Directory.new()
	if pasta.open(salvamento.pasta_dados + "saves") == OK:
		pasta.list_dir_begin(true)
		var nome := pasta.get_next()
		while nome != "":
			if filtro == "" or filtro in nome:
				lista.append(nome)
			nome = pasta.get_next()
	return lista


func _impressao_dos_reais() -> String:
	var texto := ""
	var arquivo := File.new()
	for nome in ["config.cfg", "saves/espaco_1.json", "saves/espaco_2.json", "saves/espaco_3.json", "saves/espaco_1.bak", "saves/espaco_2.bak", "saves/espaco_3.bak"]:
		texto += "%s=%s;" % [nome, arquivo.get_md5("user://" + nome) if arquivo.file_exists("user://" + nome) else "ausente"]
	return texto


func _escrever(nome: String, texto: String) -> void:
	var arquivo := File.new()
	arquivo.open(nome, File.WRITE)
	arquivo.store_string(texto)
	arquivo.close()


func _ler_texto(nome: String) -> String:
	var arquivo := File.new()
	if arquivo.open(nome, File.READ) != OK:
		return ""
	var texto := arquivo.get_as_text()
	arquivo.close()
	return texto


# No Godot 3, == entre dicionários compara a referência, não o conteúdo.
func _iguais(a: Dictionary, b: Dictionary) -> bool:
	return JSON.print(a, "", true) == JSON.print(b, "", true)


func _quadros(quantidade := 3) -> void:
	for _i in quantidade:
		yield(self, "idle_frame")


func _ir(nome: String) -> void:
	navegacao.ir_para(nome)
	yield(_quadros(4), "completed")


func _apertar(caminho: String) -> void:
	var botao: Button = current_scene.get_node(caminho)
	_conferir(botao.is_visible_in_tree() and not botao.disabled, caminho + " não pode ser apertado")
	botao.emit_signal("pressed")


func _teclar(codigo: int) -> void:
	for apertada in [true, false]:
		var evento := InputEventKey.new()
		evento.scancode = codigo
		evento.pressed = apertada
		Input.parse_input_event(evento)
		yield(_quadros(2), "completed")


func _jogo(classe := "guerreiro", moedas := 100) -> void:
	_limpar()
	campanha.novo_jogo(1, load("res://dados/classes/%s.tres" % classe))
	campanha.perfil.moedas = moedas


func _abrir_batalha() -> void:
	yield(_ir("batalha"), "completed")
	batalha = current_scene.batalha
	batalha.set_process(false)


func _vencer() -> void:
	batalha.registro.fortalezas[INIMIGO].receber_dano(1e9, JOGADOR)


func _auxiliar(acao: String, esperar := true) -> Dictionary:
	var saida := []
	var pid := OS.execute(OS.get_executable_path(), ["--no-window", "--path", ProjectSettings.globalize_path("res://"),
		"--script", "res://testes/funcionais/processo_auxiliar.gd", "--acao=" + acao, "--pasta-dados=" + salvamento.pasta_dados], esperar, saida)
	return {"pid": pid, "saida": "" if saida.empty() else saida[0]}


# --- testes ---

func _novo_jogo() -> void:
	yield(_ir("menu"), "completed")
	_conferir(current_scene.get_node("Opcoes/Carregar").disabled, "Carregar habilitado sem salvamentos")
	for espaco in [1, 2, 3]:
		yield(_ir("menu"), "completed")
		_apertar("Opcoes/NovoJogo")
		_apertar("Espacos/Espaco%d/Usar" % espaco)
		_conferir(current_scene.get_node("EscolhaDeClasse").visible, "não pediu a classe")
		_conferir(salvamento.ler(espaco).estado == EstadoSave.VAZIO, "gravou antes da classe")
		_apertar("EscolhaDeClasse/Painel/Cartoes/Classe%d/Escolher" % espaco)
		yield(_quadros(4), "completed")
		_conferir(current_scene.name == "TelaCampanha", "não abriu a campanha")
		var lido: Dictionary = salvamento.ler(espaco)
		_conferir(lido.estado == EstadoSave.OK and lido.perfil.classe == CLASSES_IDS[espaco - 1] and lido.perfil.moedas == 100, "espaço %d errado" % espaco)
		_apertar("Abas/Menu")
		yield(_quadros(4), "completed")
	_apertar("Opcoes/Carregar")
	_conferir("Mago" in current_scene.get_node("Espacos/Espaco2/Texto").text, "resumo do espaço 2")
	_apertar("Espacos/Espaco3/Usar")
	yield(_quadros(4), "completed")
	_conferir(current_scene.name == "TelaCampanha" and campanha.perfil.classe == "arqueiro" and campanha.espaco == 3, "Carregar abriu outro jogo")
	_anotar("3 espaços criados com classes diferentes, 100 moedas cada; Carregar abriu o espaço 3 certo")


func _reabrir() -> void:
	_limpar()
	var gravou := _auxiliar("gravar")
	_conferir("GRAVOU True" in gravou.saida, "processo 1: " + gravou.saida)
	var saida: String = _auxiliar("ler").saida
	_conferir("PERFIL " in saida, "processo 2 não leu")
	var lido = JSON.parse(saida.split("PERFIL ")[1].split("\n")[0]).result
	var esperado := {"classe": "arqueiro", "moedas": 777.0, "tempo": 3723.5, "vencidos": ["vau_do_moinho", "bosque_dos_sussurros"],
		"pocoes": {"pocao_de_vida": 4.0, "pocao_de_furia": 1.0}, "melhorias": {"vida": 2.0, "dano": 5.0, "recarga": 1.0}}
	for campo in esperado:
		_conferir(JSON.print(lido[campo], "", true) == JSON.print(esperado[campo], "", true), "%s: %s" % [campo, lido[campo]])
	_anotar("um processo gravou e fechou; outro leu os 6 campos iguais (777 moedas, 2 estágios, níveis 2/5/1)")


func _danificados() -> void:
	var casos := {
		"lixo": "isto nao e json {{{", "vazio": "", "lista": "[1, 2]", "sem versão": "{\"perfil\": {}}",
		"classe inexistente": "{\"versao\": 1, \"perfil\": {\"classe\": \"ladrao\"}}",
		"versão futura": "{\"versao\": 99, \"perfil\": {\"classe\": \"mago\"}}",
	}
	_jogo("mago", 500)
	campanha._gravar()
	var inteiro := _ler_texto(salvamento.caminho(1))
	casos["truncado"] = inteiro.substr(0, inteiro.length() / 2)
	for caso in casos:
		_limpar()
		_escrever(salvamento.caminho(1), casos[caso])
		var estado: int = salvamento.ler(1).estado
		_conferir(estado == (EstadoSave.VERSAO if caso == "versão futura" else EstadoSave.ILEGIVEL), "%s sem cópia: estado %d" % [caso, estado])
		yield(_ir("menu"), "completed")
		_apertar("Opcoes/Carregar")
		_conferir("não foi apagado" in current_scene.get_node("Espacos/Espaco1/Texto").text \
			and current_scene.get_node("Espacos/Espaco1/Usar").disabled, caso + ": o menu não avisou")
		_conferir(_ler_texto(salvamento.caminho(1)) == casos[caso], caso + ": o arquivo mudou só por ser lido")
		_escrever(salvamento.caminho(1, ".bak"), inteiro)
		var lido: Dictionary = salvamento.ler(1)
		_conferir(lido.estado == EstadoSave.RECUPERADO and lido.perfil.moedas == 500, caso + ": não usou a cópia")
		current_scene.get_node("Espacos").atualizar()
		_conferir("Recuperado" in current_scene.get_node("Espacos/Espaco1/Texto").text, caso + ": não avisou da cópia")
		_apertar("Espacos/Espaco1/Usar")
		yield(_quadros(4), "completed")
		campanha.sair()
		var guardados := _arquivos("preservado")
		_conferir(guardados.size() == 1 and _ler_texto(salvamento.pasta_dados + "saves/" + guardados[0]) == casos[caso], caso + ": o original não foi preservado")
		_conferir(salvamento.ler(1).estado == EstadoSave.OK, caso + ": não voltou ao normal")
	_anotar("%d casos: nenhum derrubou o jogo; com cópia recuperou 500 moedas; o original ficou guardado em todos" % casos.size())


func _falha_na_gravacao() -> void:
	_jogo("mago", 300)
	campanha._gravar()
	var antes := _ler_texto(salvamento.caminho(1))
	# Temporário pela metade: o arquivo atual vale.
	_escrever(salvamento.caminho(1, ".tmp"), antes.substr(0, 40))
	_conferir(salvamento.ler(1).estado == EstadoSave.OK and salvamento.ler(1).perfil.moedas == 300, "temporário parcial atrapalhou")
	# Parou entre guardar a cópia e trocar: o temporário é o mais novo.
	var pasta := Directory.new()
	pasta.remove(salvamento.caminho(1, ".bak"))
	pasta.rename(salvamento.caminho(1), salvamento.caminho(1, ".bak"))
	_escrever(salvamento.caminho(1, ".tmp"), antes.replace("300", "450"))
	_conferir(salvamento.ler(1).perfil.moedas == 450, "não aproveitou o temporário inteiro")
	_escrever(salvamento.caminho(1, ".tmp"), antes.substr(0, 40))
	_conferir(salvamento.ler(1).perfil.moedas == 300, "não voltou à cópia")
	# Sem conseguir escrever: uma pasta ocupa o nome do temporário.
	_jogo("mago", 300)
	campanha._gravar()
	pasta.make_dir(salvamento.caminho(1, ".tmp"))
	campanha.perfil.moedas = 999
	yield(_ir("campanha"), "completed")
	campanha._alterar()
	_conferir(campanha.falha_ao_gravar and "Não foi possível gravar" in current_scene.get_node("Aviso").text, "não avisou da falha")
	_conferir(salvamento.ler(1).perfil.moedas == 300, "a falha estragou o anterior")
	pasta.remove(salvamento.caminho(1, ".tmp"))
	campanha._alterar()
	_conferir(not campanha.falha_ao_gravar and salvamento.ler(1).perfil.moedas == 999, "não se recuperou")
	# Processo encerrado à força enquanto grava sem parar.
	var estados := []
	var mortes := 5
	for i in mortes:
		var pid: int = _auxiliar("insistir", false).pid
		var limite := OS.get_ticks_msec() + 15000
		while salvamento.ler(3).perfil == null and OS.get_ticks_msec() < limite:
			OS.delay_msec(20)
		OS.delay_msec(150 + i * 37)
		OS.kill(pid)
		OS.delay_msec(100)
		var lido: Dictionary = salvamento.ler(3)
		_conferir(lido.perfil != null and lido.perfil.melhorias.get("dano") == 5, "morte %d deixou o espaço ilegível" % i)
		estados.append(lido.estado)
	_anotar("temporário parcial, troca interrompida e disco sem escrita preservaram o anterior; %d processos mortos durante a gravação, sempre legível (estados %s)" % [mortes, estados])


func _confirmacoes() -> void:
	_jogo("mago", 640)
	campanha.sair()
	yield(_ir("menu"), "completed")
	_apertar("Opcoes/NovoJogo")
	_apertar("Espacos/Espaco1/Usar")
	_conferir(current_scene.get_node("Confirmacao").visible, "não pediu confirmação ao substituir")
	_apertar("Confirmacao/Caixa/Nao")
	_conferir(salvamento.ler(1).perfil.moedas == 640 and not current_scene.get_node("EscolhaDeClasse").visible, "cancelar não preservou")
	_apertar("Espacos/Espaco1/Usar")
	_apertar("Confirmacao/Caixa/Sim")
	_conferir(salvamento.ler(1).perfil.moedas == 640, "gravou antes de escolher a classe")
	yield(_teclar(KEY_ESCAPE), "completed")
	_conferir(current_scene.get_node("Espacos").visible and salvamento.ler(1).perfil.moedas == 640, "desistir na classe perdeu o jogo")
	_apertar("Espacos/Espaco1/Apagar")
	_conferir(current_scene.get_node("Confirmacao").visible, "não pediu confirmação ao apagar")
	_apertar("Confirmacao/Caixa/Nao")
	_conferir(salvamento.ler(1).estado == EstadoSave.OK, "apagou mesmo cancelando")
	_apertar("Espacos/Espaco1/Usar")
	_apertar("Confirmacao/Caixa/Sim")
	_apertar("EscolhaDeClasse/Painel/Cartoes/Classe4/Escolher")
	yield(_quadros(4), "completed")
	_conferir(salvamento.ler(1).perfil.classe == "sacerdote" and salvamento.ler(1).perfil.moedas == 100, "não substituiu")
	_apertar("Abas/Menu")
	yield(_quadros(4), "completed")
	_apertar("Opcoes/Carregar")
	_apertar("Espacos/Espaco1/Apagar")
	_apertar("Confirmacao/Caixa/Sim")
	_conferir(salvamento.ler(1).estado == EstadoSave.VAZIO, "não apagou")
	_anotar("cancelar manteve 640 moedas; desistir na classe também; confirmar substituiu e apagou")


func _valores_invalidos() -> void:
	_limpar()
	_escrever(salvamento.caminho(1), JSON.print({"versao": 1, "perfil": {"classe": "mago", "moedas": -500, "tempo": "ontem",
		"pocoes": {"pocao_de_vida": 9999, "pocao_de_furia": -3, "elixir": 5}, "melhorias": {"vida": 80, "dano": null, "voo": 3},
		"vencidos": ["vau_do_moinho", "estagio_que_nao_existe", 7]}}))
	var perfil: Reference = salvamento.ler(1).perfil
	_conferir(perfil != null, "recusou o perfil inteiro")
	_conferir(perfil.moedas == 0 and perfil.tempo == 0.0, "moedas ou tempo inválidos")
	_conferir(_iguais(perfil.pocoes, {"pocao_de_vida": 9, "pocao_de_furia": 0}), "poções: %s" % perfil.pocoes)
	_conferir(_iguais(perfil.melhorias, {"vida": 5, "dano": 0, "recarga": 0}), "melhorias: %s" % perfil.melhorias)
	_conferir(perfil.vencidos == ["vau_do_moinho"], "estágios: %s" % [perfil.vencidos])
	_escrever(salvamento.caminho(1), "{\"versao\": 1, \"perfil\": {\"classe\": \"mago\", \"moedas\": [], \"pocoes\": 3, \"melhorias\": \"x\", \"vencidos\": {}}}")
	_conferir(salvamento.ler(1).perfil != null and salvamento.ler(1).perfil.moedas == 0, "tipos trocados derrubaram a leitura")
	_anotar("-500 moedas viraram 0; 9999 poções, 9; nível 80, 5; estágio, item e melhoria inexistentes ignorados")


func _compras() -> void:
	_jogo("mago", 100)
	yield(_ir("campanha"), "completed")
	_apertar("Abas/Loja")
	var comprar := "Paginas/Loja/Itens/Item1/Comprar"
	_apertar(comprar)
	current_scene.get_node(comprar).emit_signal("pressed") # clique duplo
	_conferir(campanha.perfil.moedas == 70 and campanha.perfil.pocoes.get("pocao_de_vida") == 1, "clique duplo: %d moedas" % campanha.perfil.moedas)
	_conferir(salvamento.ler(1).perfil.moedas == 70, "não gravou na hora")
	OS.delay_msec(320)
	_apertar("Paginas/Loja/Itens/Item2/Comprar")
	_conferir(campanha.perfil.moedas == 30 and "Moedas: 30" in current_scene.get_node("Moedas").text, "Fúria: %d moedas" % campanha.perfil.moedas)
	OS.delay_msec(320)
	_apertar(comprar)
	_conferir(campanha.perfil.moedas == 0 and current_scene.get_node(comprar).disabled, "botão habilitado sem moedas")
	OS.delay_msec(320)
	current_scene.get_node(comprar).emit_signal("pressed")
	_conferir(campanha.perfil.moedas == 0 and campanha.perfil.pocoes["pocao_de_vida"] == 2, "comprou sem moedas")
	_conferir("insuficientes" in current_scene.get_node("Paginas/Loja/Mensagem").text, "não explicou")
	campanha.perfil.moedas = 5000
	for _i in 12:
		campanha.comprar(campanha.DADOS.itens[0])
	_conferir(campanha.perfil.pocoes["pocao_de_vida"] == 9 and campanha.perfil.moedas == 5000 - 7 * 30, "passou do estoque máximo")
	_conferir(current_scene.get_node(comprar).disabled and "cheio" in current_scene.get_node(comprar).text, "botão com estoque cheio")
	_anotar("100 moedas: Vida 70, Fúria 30, Vida 0; clique duplo comprou 1; sem saldo bloqueou; parou em 9 no estoque")


func _melhorias() -> void:
	_jogo("guerreiro", 500)
	yield(_ir("campanha"), "completed")
	_apertar("Abas/Heroi")
	var vida := "Paginas/Heroi/Melhorias/Melhoria1"
	_conferir("1200 de vida  >  1296 de vida" in current_scene.get_node(vida + "/Detalhes").text, current_scene.get_node(vida + "/Detalhes").text)
	_apertar(vida + "/Comprar")
	current_scene.get_node(vida + "/Comprar").emit_signal("pressed")
	_conferir(campanha.perfil.moedas == 440 and campanha.perfil.melhorias.get("vida") == 1, "clique duplo ou preço: %d moedas" % campanha.perfil.moedas)
	campanha.perfil.moedas = 0
	campanha._alterar()
	_conferir(current_scene.get_node(vida + "/Comprar").disabled, "habilitado sem moedas")
	_conferir(campanha.melhorar(campanha.DADOS.melhorias[0]) == campanha.Compra.SEM_MOEDAS and campanha.perfil.moedas == 0, "melhorou sem saldo")
	campanha.perfil.moedas = 5000
	for melhoria in campanha.DADOS.melhorias:
		for _i in 7:
			campanha.melhorar(melhoria)
	_conferir(_iguais(campanha.perfil.melhorias, {"vida": 5, "dano": 5, "recarga": 5}), "níveis: %s" % campanha.perfil.melhorias)
	_conferir(campanha.perfil.moedas == 5000 - (830 * 3 - 60), "gastou %d" % (5000 - campanha.perfil.moedas))
	_conferir("máximo" in current_scene.get_node(vida + "/Comprar").text, "não mostrou o máximo")
	# Na batalha de verdade.
	yield(_abrir_batalha(), "completed")
	var heroi: Node2D = batalha.heroi
	_conferir(heroi.vida == 1680.0, "vida %.0f" % heroi.vida)
	heroi.position.x = 1000.0
	var alvo := _inimigo(1070.0)
	alvo.dados = alvo.dados.duplicate()
	alvo.dados.velocidade = 0.0
	alvo.dados.dano = 0.0
	alvo.definir_vida(1e5)
	Input.action_press("heroi_atacar")
	_avancar(0.3)
	Input.action_release("heroi_atacar")
	var golpe: float = 1e5 - alvo.vida
	_conferir(abs(golpe - 34.0 * 1.4) < 0.1, "golpe %.1f" % golpe)
	_avancar(1.0)
	batalha.usar_habilidade(0)
	_avancar(0.05)
	var recarga: float = heroi.habilidades.recarga(0)
	_avancar(0.5)
	var giro: float = 1e5 - alvo.vida - golpe
	_conferir(abs(giro - 70.0 * 1.4) < 0.1 and abs(recarga - 6.0) < 0.1, "giro %.1f, recarga %.2f" % [giro, recarga])
	var original: Resource = load("res://dados/classes/guerreiro.tres")
	_conferir(original.vida_maxima == 1200.0 and original.habilidades[0].recarga == 8.0 and original.habilidades[0].efeitos[0].valor == 70.0, "mudou os dados originais")
	_conferir(batalha.recrutamento.herois.size() == 3, "o herói melhorado apareceu como aliado")
	_anotar("nível 5: vida 1200 para %.0f, golpe 34 para %.1f, giro 70 para %.0f, recarga 8 para %.0f s; custo total %d" % [heroi.vida, golpe, giro, round(recarga), 830 * 3])


func _estoque() -> void:
	_jogo("guerreiro", 0)
	campanha.perfil.pocoes = {"pocao_de_vida": 5, "pocao_de_furia": 1}
	yield(_ir("campanha"), "completed")
	_apertar("Abas/Pronto")
	var linha := "Paginas/Pronto/Pocoes/Lista/Pocao1/"
	_conferir(current_scene.get_node(linha + "Quantidade").text == "3" and current_scene.get_node(linha + "Mais").disabled, "não parou no máximo por batalha")
	_apertar(linha + "Menos")
	_conferir(current_scene.get_node(linha + "Quantidade").text == "2", "Menos não funcionou")
	yield(_abrir_batalha(), "completed")
	_conferir(batalha.pocoes.quantidades == [2, 1], "chegou %s" % [batalha.pocoes.quantidades])
	batalha.heroi.vida = 100.0
	batalha.usar_pocao(0)
	batalha.usar_pocao(1)
	_vencer()
	_conferir(_iguais(campanha.perfil.pocoes, {"pocao_de_vida": 4, "pocao_de_furia": 0}), "após vitória: %s" % campanha.perfil.pocoes)
	_conferir(_iguais(salvamento.ler(1).perfil.pocoes, campanha.perfil.pocoes), "gasto não gravado")
	yield(_abrir_batalha(), "completed")
	batalha.heroi.vida = 100.0
	batalha.usar_pocao(0)
	batalha.heroi.receber_dano(1e9, INIMIGO)
	_conferir(campanha.perfil.pocoes["pocao_de_vida"] == 3, "a derrota devolveu a poção")
	_apertar("Resultado/Caixa/TentarDeNovo")
	batalha = current_scene.batalha
	batalha.set_process(false)
	_conferir(batalha.pocoes.quantidades == [2, 0], "nova tentativa com %s" % [batalha.pocoes.quantidades])
	_anotar("de 5, levou 2; usou 1 e voltaram 4; na derrota gastou mais 1 (3); nova tentativa levou o que havia")


func _estagios() -> void:
	_jogo("guerreiro", 0)
	yield(_ir("campanha"), "completed")
	var E: Dictionary = campanha.EstadoDoEstagio
	_conferir(not campanha.escolher_estagio(1) and not campanha.escolher_estagio(9) and not campanha.escolher_estagio(-1), "escolheu estágio bloqueado")
	for i in 5:
		for j in 5:
			var esperado: int = E.VENCIDO if j < i else (E.LIBERADO if j == i else E.BLOQUEADO)
			_conferir(campanha.estado_do_estagio(j) == esperado, "com %d vencidos, estágio %d errado" % [i, j + 1])
		yield(_ir("campanha"), "completed")
		for j in 5:
			_conferir(current_scene.get_node("Paginas/Mapa/Estagios/Estagio%d" % (j + 1)).disabled == (j > i), "botão %d com %d vencidos" % [j + 1, i])
		_apertar("Paginas/Mapa/Estagios/Estagio%d" % (i + 1))
		yield(_abrir_batalha(), "completed")
		_conferir(batalha.estagio == campanha.DADOS.estagios[i], "abriu outro estágio")
		_vencer()
	_conferir(campanha.perfil.vencidos.size() == 5, "vencidos: %d" % campanha.perfil.vencidos.size())
	yield(_ir("campanha"), "completed")
	_apertar("Paginas/Mapa/Estagios/Estagio2")
	_conferir(campanha.estagio_escolhido == 1, "não deixou rejogar")
	_anotar("cada vitória liberou só o seguinte, nos 5; vencidos podem ser escolhidos de novo")


func _recompensas() -> void:
	_jogo("guerreiro", 0)
	yield(_abrir_batalha(), "completed")
	var ouro: int = batalha.economia.ouro
	batalha.heroi.receber_dano(1e9, INIMIGO)
	_conferir(campanha.perfil.moedas == 0 and campanha.perfil.vencidos.empty(), "a derrota rendeu algo")
	_apertar("Resultado/Caixa/TentarDeNovo")
	batalha = current_scene.batalha
	batalha.set_process(false)
	var pedido: Reference = current_scene._pedido
	batalha.economia.ganhar(5000, "teste")
	_vencer()
	_conferir(campanha.perfil.moedas == 120, "primeira vitória: %d" % campanha.perfil.moedas)
	_conferir("+120 moedas" in current_scene.get_node("Resultado/Caixa/Detalhes").text and not current_scene.get_node("Resultado/Caixa/TentarDeNovo").visible, "painel de resultado")
	# Repetir a entrega, avançar a simulação e receber dano de novo não rendem nada.
	campanha.aplicar_resultado(pedido, batalha.resultado)
	_vencer()
	_avancar(1.0)
	_conferir(campanha.perfil.moedas == 120, "recompensa em dobro: %d" % campanha.perfil.moedas)
	# Fechar o jogo com o resultado na tela: o que vale é o arquivo.
	campanha.perfil = null
	change_scene("res://cenas/telas/menu.tscn")
	yield(_quadros(4), "completed")
	campanha.continuar(1)
	_conferir(campanha.perfil.moedas == 120 and campanha.perfil.vencidos == ["vau_do_moinho"], "fechar no resultado perdeu ou dobrou: %d" % campanha.perfil.moedas)
	campanha.escolher_estagio(0)
	yield(_abrir_batalha(), "completed")
	_vencer()
	_conferir(campanha.perfil.moedas == 150, "repetição: %d" % campanha.perfil.moedas)
	_apertar("Resultado/Caixa/Continuar")
	yield(_quadros(4), "completed")
	_conferir(current_scene.name == "TelaCampanha" and campanha.perfil.moedas == 150, "Continuar mudou as moedas")
	_anotar("derrota 0; primeira vitória 120; repetição 30; entregar de novo ou fechar no resultado não muda; %d de ouro não virou moeda" % (ouro + 5000))


func _pausa() -> void:
	_jogo("arqueiro", 0)
	yield(_ir("batalha"), "completed")
	batalha = current_scene.batalha
	batalha.recrutar(0)
	Input.action_press("heroi_atacar")
	batalha.usar_habilidade(0)
	yield(create_timer(4.0), "timeout")
	yield(_teclar(KEY_ESCAPE), "completed")
	Input.action_release("heroi_atacar")
	_conferir(paused and current_scene.get_node("Pausa").visible, "Esc não pausou")
	var antes := _retrato()
	yield(_teclar(KEY_1), "completed")
	yield(_teclar(KEY_Q), "completed")
	yield(create_timer(1.5), "timeout")
	_conferir(_retrato() == antes, "algo mudou durante a pausa:\n%s\n%s" % [antes, _retrato()])
	yield(_teclar(KEY_ESCAPE), "completed")
	yield(create_timer(0.5), "timeout")
	_conferir(not paused and _retrato() != antes, "não continuou")
	_anotar("com luta em andamento, 1,5 s de pausa: tempo, ouro, vida, posições, recargas e projéteis iguais; teclas ignoradas; continuou depois")
	navegacao.ir_para("menu")
	yield(_quadros(3), "completed")


func _retrato() -> String:
	var partes := [batalha._tempo, batalha.economia.ouro, batalha.registro.total(), batalha.gerador._tempo_ate_onda, batalha.projeteis.quantidade_ativa(), batalha.heroi.habilidades._recargas]
	for lado in batalha.registro.unidades:
		for u in lado:
			partes.append([u.position, u.vida, u.frame])
	return str(partes)


func _abandonar() -> void:
	_jogo("guerreiro", 10)
	campanha.perfil.pocoes = {"pocao_de_vida": 1}
	yield(_abrir_batalha(), "completed")
	batalha.heroi.vida = 10.0
	batalha.usar_pocao(0)
	yield(_teclar(KEY_ESCAPE), "completed")
	_apertar("Pausa/Caixa/Abandonar")
	_conferir(current_scene.get_node("Pausa/Confirmacao").visible, "não pediu confirmação")
	_apertar("Pausa/Confirmacao/Caixa/Nao")
	_conferir(batalha.resultado == null and paused, "cancelar encerrou")
	_apertar("Pausa/Caixa/Abandonar")
	_apertar("Pausa/Confirmacao/Caixa/Sim")
	_conferir(not paused and batalha.resultado != null and not batalha.resultado.vitoria and batalha.resultado.motivo == "abandonada", "não contou como derrota")
	_conferir("abandonou" in current_scene.get_node("Resultado/Caixa/Detalhes").text, "o resultado não explica")
	_conferir(campanha.perfil.moedas == 10 and campanha.perfil.pocoes["pocao_de_vida"] == 0, "moedas ou poção erradas")
	yield(_teclar(KEY_ESCAPE), "completed")
	_conferir(not paused, "pausou depois do fim")
	_anotar("cancelar manteve a batalha; confirmar deu derrota, 0 moedas e poção gasta; Esc não pausa depois do fim")


func _carregamento() -> void:
	var mensagens: Array = campanha.DADOS.lore.mensagens
	var unicas := {}
	var anterior := ""
	for _i in 1000:
		var sorteada: String = campanha.sortear_mensagem()
		_conferir(sorteada != anterior, "repetiu a anterior")
		unicas[sorteada] = true
		anterior = sorteada
	_conferir(mensagens.size() >= 12 and unicas.size() == mensagens.size(), "%d mensagens, %d sorteadas" % [mensagens.size(), unicas.size()])
	_jogo()
	var inicio := OS.get_ticks_msec()
	yield(_ir("carregamento"), "completed")
	yield(_teclar(KEY_ENTER), "completed")
	_conferir(current_scene.name == "Carregamento", "pulou antes de terminar")
	while not current_scene.pronta():
		yield(self, "idle_frame")
	var minimo := (OS.get_ticks_msec() - inicio) / 1000.0
	_conferir(minimo >= 2.0 and current_scene.get_node("Barra").value == 1.0, "pronta em %.1f s" % minimo)
	yield(_teclar(KEY_ENTER), "completed")
	yield(_quadros(4), "completed")
	_conferir(current_scene.name == "BatalhaCampanha", "não pulou depois de terminar")
	yield(_ir("carregamento"), "completed")
	inicio = OS.get_ticks_msec()
	while current_scene != null and current_scene.name == "Carregamento" and OS.get_ticks_msec() - inicio < 12000:
		yield(self, "idle_frame")
	var sozinha := (OS.get_ticks_msec() - inicio) / 1000.0
	_conferir(sozinha > 5.0 and sozinha < 9.0, "seguiu sozinha em %.1f s" % sozinha)
	_anotar("%d mensagens, 1000 sorteios sem repetir a anterior; mínimo de %.1f s; seguiu sozinha em %.1f s" % [mensagens.size(), minimo, sozinha])
	yield(_quadros(3), "completed")


func _trocas_de_tela() -> void:
	_jogo()
	yield(_volta_pelas_telas(), "completed")
	var nos = Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
	var orfaos = Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)
	var recursos = Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)
	for _i in 5:
		yield(_volta_pelas_telas(), "completed")
	var depois = Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
	_conferir(current_scene.name == "Menu" and depois == nos, "nós: %d para %d" % [nos, depois])
	_conferir(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT) == orfaos, "nós órfãos")
	_conferir(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT) <= recursos + 2, "recursos: %d para %d" % [recursos, Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)])
	_conferir(campanha.get_signal_connection_list("alterada").empty(), "sobrou conexão com tela antiga")
	_anotar("%d nós antes e %d depois, %d órfãos" % [nos, depois, orfaos])


# Quatro trocas: campanha, carregamento, batalha e menu.
func _volta_pelas_telas() -> void:
	yield(_ir("campanha"), "completed")
	_conferir(current_scene.name == "TelaCampanha", "não abriu a campanha")
	yield(_ir("carregamento"), "completed")
	while not current_scene.pronta():
		yield(self, "idle_frame")
	yield(_teclar(KEY_ENTER), "completed")
	yield(_quadros(4), "completed")
	_conferir(current_scene.name == "BatalhaCampanha", "não abriu a batalha")
	yield(_ir("menu"), "completed")
	_conferir(current_scene.name == "Menu", "não abriu o menu")
	yield(_quadros(5), "completed")


func _parado_nos_estagios() -> void:
	_jogo()
	for i in 5:
		campanha.estagio_escolhido = i
		yield(_abrir_batalha(), "completed")
		var tempo := 0
		while batalha.resultado == null and tempo < 900:
			_avancar(1.0)
			tempo += 1
			if tempo % 5 == 0:
				yield(self, "idle_frame")
		_conferir(batalha.resultado != null and not batalha.resultado.vitoria, "parado não perdeu no estágio %d" % (i + 1))
		_anotar("estágio %d: derrota em %d s" % [i + 1, tempo])


func _cinco_estagios() -> void:
	_jogo()
	var vistos := {}
	var vida_anterior := 0.0
	for i in 5:
		var e: Resource = campanha.DADOS.estagios[i]
		for campo in ["id", "nome", "descricao", "largura_campo", "vida_fortaleza_inimiga", "ouro_inicial", "recompensa_primeira", "intervalo_ondas", "cor_ceu", "cor_chao"]:
			var chave := "%s=%s" % [campo, e.get(campo)]
			_conferir(not vistos.has(chave), "repetido: " + chave)
			vistos[chave] = true
		_conferir(e.recompensa_repetida > 0 and e.recompensa_repetida < e.recompensa_primeira, "recompensa parcial")
		_conferir(e.vida_fortaleza_inimiga > vida_anterior, "fortaleza não cresce")
		vida_anterior = e.vida_fortaleza_inimiga
		campanha.estagio_escolhido = i
		yield(_abrir_batalha(), "completed")
		_avancar(1.0)
		_conferir(batalha._camera.largura_campo == e.largura_campo and batalha.get_node("Ceu/Imagem").modulate == e.cor_ceu, "campo ou cor do estágio %d" % (i + 1))
		batalha.heroi.receber_dano(1e9, INIMIGO)
		_conferir(batalha.resultado != null and batalha.resultado.motivo == "heroi_morto", "estágio %d não encerrou" % (i + 1))
	_anotar("5 estágios sem valores repetidos em 10 campos; fortaleza cresce; morte do herói encerrou os 5")


func _teclado() -> void:
	_limpar()
	yield(_ir("menu"), "completed")
	yield(_teclar(KEY_ENTER), "completed") # Novo Jogo
	_conferir(current_scene.get_node("Espacos").visible, "Enter não abriu os espaços")
	yield(_teclar(KEY_DOWN), "completed")
	yield(_teclar(KEY_ENTER), "completed") # espaço 2
	yield(_teclar(KEY_2), "completed") # Mago
	yield(_quadros(4), "completed")
	_conferir(current_scene.name == "TelaCampanha" and campanha.espaco == 2 and campanha.perfil.classe == "mago", "teclado não criou o jogo no espaço 2")
	yield(_teclar(KEY_3), "completed") # Loja
	yield(_teclar(KEY_ENTER), "completed")
	_conferir(campanha.perfil.moedas == 70, "Enter não comprou")
	yield(_teclar(KEY_4), "completed") # Pronto
	yield(_teclar(KEY_ENTER), "completed")
	yield(_quadros(4), "completed")
	_conferir(current_scene.name == "Carregamento", "Enter não iniciou")
	yield(_ir("campanha"), "completed")
	yield(_teclar(KEY_ESCAPE), "completed")
	yield(_quadros(4), "completed")
	_conferir(current_scene.name == "Menu", "Esc não voltou ao menu")
	_anotar("novo jogo no espaço 2, Mago, uma compra e início da batalha só com teclas; Esc voltou ao menu")


func _salvamentos_reais() -> void:
	_conferir(_impressao_dos_reais() == _reais, "os testes tocaram nos arquivos reais")
	_anotar("pasta do jogo idêntica antes e depois")
	yield(self, "idle_frame")
