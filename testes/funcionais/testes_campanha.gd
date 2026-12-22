extends "res://testes/funcionais/testes_batalha.gd"
# Testes da Fase 4: salvamento, perfil, telas da campanha, loja e recompensas.
# Exige --pasta-dados: nunca lê nem grava os salvamentos de quem joga.

const EstadoSave := {"VAZIO": 0, "OK": 1, "RECUPERADO": 2, "ILEGIVEL": 3, "VERSAO": 4}
const CLASSES_IDS := ["guerreiro", "mago", "arqueiro", "clerigo"]
const HEROIS_IDS := ["guerreiro_defensor", "mago_de_fogo", "arqueiro_atirador", "clerigo_curandeiro"]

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
		["45", "Loja: aprimoramentos por herói", "_loja"],
		["46", "Aprimorar: preço, limite e efeito na batalha", "_aprimorar"],
		["47", "Salvamentos das versões 1 e 2 convertidos", "_migracao"],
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
	campanha.novo_jogo(1, _heroi(classe))
	campanha.perfil.moedas = moedas


func _heroi(classe: String) -> Resource:
	return campanha.DADOS.herois[CLASSES_IDS.find(classe)]


func _abrir_batalha() -> void:
	yield(_ir("batalha"), "completed")
	batalha = current_scene.batalha
	batalha.set_process(false)


func _vencer() -> void:
	_derrubar_chefe()
	batalha.registro.fortalezas[INIMIGO].receber_dano(1e9, JOGADOR)


# Só com chefe no estágio: meia fortaleza, ele entra e cai.
func _derrubar_chefe() -> void:
	if batalha.estagio.chefe != null:
		batalha.registro.fortalezas[INIMIGO].receber_dano(1e9, JOGADOR)
		batalha.avancar(DT)
		batalha.chefe.receber_dano(1e9, JOGADOR)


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
		_conferir(lido.estado == EstadoSave.OK and lido.perfil.protagonista == HEROIS_IDS[espaco - 1] and lido.perfil.herois.size() == 4 and lido.perfil.moedas == 100, "espaço %d errado" % espaco)
		_apertar("Abas/Menu")
		yield(_quadros(4), "completed")
	_apertar("Opcoes/Carregar")
	_conferir("Mago" in current_scene.get_node("Espacos/Espaco2/Texto").text, "resumo do espaço 2")
	_apertar("Espacos/Espaco3/Usar")
	yield(_quadros(4), "completed")
	_conferir(current_scene.name == "TelaCampanha" and campanha.perfil.protagonista == "arqueiro_atirador" and campanha.espaco == 3, "Carregar abriu outro jogo")
	_anotar("3 espaços com protagonistas diferentes, os 4 heróis e 100 moedas em cada; Carregar abriu o espaço 3 certo")


func _reabrir() -> void:
	_limpar()
	var gravou := _auxiliar("gravar")
	_conferir("GRAVOU True" in gravou.saida, "processo 1: " + gravou.saida)
	var saida: String = _auxiliar("ler").saida
	_conferir("PERFIL " in saida, "processo 2 não leu")
	var lido = JSON.parse(saida.split("PERFIL ")[1].split("\n")[0]).result
	var novo := {"xp": 0.0, "habilidades": [1.0, 1.0, 1.0, 1.0]}
	var esperado := {"protagonista": "arqueiro_atirador", "moedas": 777.0, "tempo": 3723.5, "vencidos": ["vau_do_moinho", "bosque_dos_sussurros"],
		"vitorias": {"vau_do_moinho": {"arqueiro": 2.0, "mago": 1.0}},
		"herois": {"arqueiro_atirador": {"xp": 650.0, "habilidades": [3.0, 2.0, 1.0, 1.0]}, "mago_de_fogo": {"xp": 78.0, "habilidades": [1.0, 1.0, 1.0, 1.0]},
			"guerreiro_defensor": novo, "clerigo_curandeiro": novo}}
	for campo in esperado:
		_conferir(JSON.print(lido[campo], "", true) == JSON.print(esperado[campo], "", true), "%s: %s" % [campo, lido[campo]])
	_anotar("um processo gravou e fechou; outro leu os 6 campos iguais (777 moedas, 2 estágios, 650 XP, habilidades 3/2/1/1)")


func _danificados() -> void:
	var casos := {
		"lixo": "isto nao e json {{{", "vazio": "", "lista": "[1, 2]", "sem versão": "{\"perfil\": {}}",
		"classe inexistente": "{\"versao\": 1, \"perfil\": {\"classe\": \"ladrao\"}}",
		"herói inexistente": "{\"versao\": 3, \"perfil\": {\"protagonista\": \"ladrao\"}}",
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
		_conferir(lido.perfil != null and lido.perfil.herois.arqueiro_atirador.xp == 650, "morte %d deixou o espaço ilegível" % i)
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
	_conferir(salvamento.ler(1).perfil.protagonista == "clerigo_curandeiro" and salvamento.ler(1).perfil.moedas == 100, "não substituiu")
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
	# 9 poções de 30 e 5 níveis de Vida, que somam 830.
	_conferir(perfil.moedas == 270 + 830 and perfil.tempo == 0.0, "moedas %d ou tempo inválidos" % perfil.moedas)
	_conferir(perfil.vencidos == ["vau_do_moinho"], "estágios: %s" % [perfil.vencidos])
	_escrever(salvamento.caminho(1), "{\"versao\": 1, \"perfil\": {\"classe\": \"mago\", \"moedas\": [], \"pocoes\": 3, \"melhorias\": \"x\", \"vencidos\": {}}}")
	_conferir(salvamento.ler(1).perfil != null and salvamento.ler(1).perfil.moedas == 0, "tipos trocados derrubaram a leitura")
	_escrever(salvamento.caminho(1), JSON.print({"versao": 3, "perfil": {"protagonista": "mago_de_fogo", "moedas": 5e9,
		"herois": {"mago_de_fogo": {"xp": 1e9, "habilidades": [99, -1, "x"]}, "guerreiro_defensor": 3, "dragao": {"xp": 5}},
		"vitorias": {"vau_do_moinho": {"mago": -2, "ladrao": 4, "clerigo": 3}, "nada": {"mago": 1}}}}))
	perfil = salvamento.ler(1).perfil
	_conferir(perfil.moedas == 999999 and perfil.herois.size() == 4 and perfil.nivel("mago_de_fogo") == 30, "versão 3: limites")
	_conferir(perfil.herois.mago_de_fogo.habilidades == [3, 1, 1, 1] and perfil.herois.guerreiro_defensor.xp == 0, "habilidades: %s" % [perfil.herois.mago_de_fogo.habilidades])
	_conferir(_iguais(perfil.vitorias, {"vau_do_moinho": {"clerigo": 3}}), "vitórias: %s" % perfil.vitorias)
	_anotar("-500 moedas viraram 0; 9999 poções, 9, devolvidas como 270 moedas; melhoria 80 valeu 5; XP sem fim parou no nível 30; o que não existe foi ignorado")


func _loja() -> void:
	_jogo("mago", 1000)
	yield(_ir("campanha"), "completed")
	_apertar("Abas/Loja")
	var item := "Paginas/Loja/Itens/Item%d"
	_conferir("180% do ATK" in _texto(item % 1 + "/Detalhes") and "198% do ATK" in _texto(item % 1 + "/Detalhes"), _texto(item % 1 + "/Detalhes"))
	for i in [2, 3, 4]:
		_conferir(current_scene.get_node(item % i + "/Comprar").disabled and "nível %d" % [3, 7, 10][i - 2] in _texto(item % i + "/Comprar"), "item %d devia estar bloqueado" % i)
	_apertar(item % 1 + "/Comprar")
	current_scene.get_node(item % 1 + "/Comprar").emit_signal("pressed")
	_conferir(campanha.perfil.moedas == 600 and campanha.perfil.herois.mago_de_fogo.habilidades == [2, 1, 1, 1], "clique duplo ou preço: %d moedas" % campanha.perfil.moedas)
	_conferir(current_scene.get_node(item % 1 + "/Comprar").disabled and "800" in _texto(item % 1 + "/Comprar"), "nível 3 sem saldo")
	# Outro herói não herda o que este comprou.
	_apertar("Paginas/Loja/Seletor/Heroi1")
	_conferir("Investida: nível 1 de 3" in _texto(item % 1 + "/Nome") and campanha.perfil.protagonista == "mago_de_fogo", "outro herói: " + _texto(item % 1 + "/Nome"))
	_anotar("mostra 180% e 198%; clique duplo compra uma vez por 400; as três bloqueadas dizem o nível; cada herói tem a sua")


func _texto(caminho: String) -> String:
	return current_scene.get_node(caminho).text


func _aprimorar() -> void:
	_jogo("guerreiro", 0)
	var id := "guerreiro_defensor"
	var C: Dictionary = campanha.Compra
	_conferir(campanha.aprimorar(id, 0) == C.SEM_MOEDAS and campanha.aprimorar(id, 1) == C.BLOQUEADA, "vendeu sem saldo ou sem nível")
	campanha.perfil.moedas = 9000
	_conferir(campanha.aprimorar(id, 9) == C.INDISPONIVEL and campanha.aprimorar("dragao", 0) == C.INDISPONIVEL, "índice ou herói inexistente")
	campanha.perfil.herois[id].xp = load("res://dados/regras.tres").xp_do_nivel(10)
	for i in 4:
		_conferir(campanha.aprimorar(id, i) == C.OK and campanha.aprimorar(id, i) == C.OK and campanha.aprimorar(id, i) == C.NO_LIMITE, "habilidade %d" % i)
	_conferir(campanha.perfil.moedas == 9000 - 4 * 1200, "gastou %d" % (9000 - campanha.perfil.moedas))
	_conferir(salvamento.ler(1).perfil.herois[id].habilidades == [3, 3, 3, 3], "não gravou")
	# Na batalha de verdade: nível 10 e habilidades no 3.
	yield(_abrir_batalha(), "completed")
	var heroi: Node2D = batalha.heroi
	_conferir(heroi.vida == 2064.0 and abs(heroi.ataque - 97.8) < 0.01, "vida %.0f, ATK %.2f" % [heroi.vida, heroi.ataque])
	heroi.position.x = 1000.0
	var alvo := _inimigo(1070.0)
	alvo.velocidade = 0.0
	alvo.ataque = 0.0
	alvo.defesa = 0.0
	alvo.definir_vida(1e5)
	batalha.usar_habilidade(0)
	_avancar(0.5)
	_conferir(abs(1e5 - alvo.vida - 97.8 * 1.8) < 0.1, "Investida: %.1f" % (1e5 - alvo.vida))
	batalha.usar_habilidade(1)
	_avancar(0.5)
	_conferir(abs(heroi.efeitos.protecao - 0.48) < 0.001, "Muralha: %.3f" % heroi.efeitos.protecao)
	heroi.habilidades.carga = 100.0
	batalha.usar_habilidade(3)
	_avancar(0.5)
	_conferir(abs(heroi.efeitos.bonus_defesa - 0.3) < 0.001, "Grito: %.3f" % heroi.efeitos.bonus_defesa)
	var original: Resource = load("res://dados/classes/guerreiro.tres")
	_conferir(original.vida_maxima == 1200.0 and abs(original.habilidades[0].efeitos[0].valor - 1.5) < 0.001 and original.heroi == null, "mudou os dados originais")
	_anotar("400 + 800 por habilidade; nível 3 dá 20%: Investida 150% para 180%, Muralha 40% para 48%, Grito 25% para 30%; originais intactos")


# Formatos exatos da versão 1, das Fases 4 e 5, e da 2, da Fase 6.
const VERSAO_1 := {"versao": 1, "perfil": {"classe": "sacerdote", "moedas": 640, "pocoes": {"pocao_de_vida": 5, "pocao_de_furia": 2},
	"melhorias": {"vida": 3, "dano": 2, "recarga": 1}, "vencidos": ["vau_do_moinho", "bosque_dos_sussurros"], "tempo": 3723.5}}
const VERSAO_2 := {"versao": 2, "perfil": {"classe": "guerreiro", "moedas": 1000, "melhorias": {"vida": 5, "dano": 0, "recarga": 1},
	"vencidos": ["vau_do_moinho", "bosque_dos_sussurros", "minas_de_sal_negro", "ponte_partida", "cidadela_do_eclipse"], "tempo": 60.0}}


func _migracao() -> void:
	# Da 1: poções 5 x 30 + 2 x 40 = 230; melhorias 310 + 160 + 60 = 530; XP 78 + 104.
	yield(_converter(1, VERSAO_1, "clerigo_curandeiro", 640 + 230 + 530, 182, 2), "completed")
	_conferir("760" in _avisado and "Odran" in _avisado, "aviso: " + _avisado)
	# Da 2: melhorias 830 + 60 = 890; os cinco estágios valem 650 XP, nível 5.
	yield(_converter(2, VERSAO_2, "guerreiro_defensor", 1000 + 890, 650, 5), "completed")
	_conferir("nível 5" in _avisado and "890" in _avisado, "aviso: " + _avisado)
	# Quem passou pela versão 2 já recebeu pelas poções: só as melhorias voltam.
	var pela_2 := {"versao": 2, "perfil": VERSAO_1.perfil.duplicate(true)}
	pela_2.perfil.classe = "clerigo"
	pela_2.perfil.moedas = 870
	pela_2.perfil.erase("pocoes")
	_limpar()
	_escrever(salvamento.caminho(1), JSON.print(pela_2))
	_conferir(salvamento.ler(1).perfil.moedas == 1400, "1 para 2 para 3 difere de 1 para 3")
	# Só a cópia de segurança é da versão antiga: também serve.
	_limpar()
	_escrever(salvamento.caminho(1), "{{{")
	_escrever(salvamento.caminho(1, ".bak"), JSON.print(VERSAO_1))
	_conferir(salvamento.ler(1).estado == EstadoSave.RECUPERADO and salvamento.ler(1).perfil.moedas == 1400, "cópia antiga não aproveitada")
	_anotar("versão 1: 640 para 1400 moedas, nível 2; versão 2: 1000 para 1890, nível 5; repetir não devolve de novo; originais guardados")


var _avisado := ""


func _converter(versao: int, antigo: Dictionary, heroi: String, moedas: int, xp: int, nivel_esperado: int) -> void:
	_limpar()
	var original := JSON.print(antigo)
	_escrever(salvamento.caminho(1), original)
	var perfil: Reference = salvamento.ler(1).perfil
	_conferir(perfil != null and perfil.protagonista == heroi and perfil.moedas == moedas, "versão %d: herói ou moedas erradas" % versao)
	_conferir(perfil.herois[heroi].xp == xp and perfil.nivel(heroi) == nivel_esperado, "versão %d: XP %d" % [versao, perfil.herois[heroi].xp])
	_conferir(perfil.vencidos == antigo.perfil.vencidos and perfil.vitorias.size() == perfil.vencidos.size() and perfil.tempo == antigo.perfil.tempo, "progresso perdido")
	for id in HEROIS_IDS:
		_conferir(perfil.herois.has(id) and (id == heroi or perfil.herois[id].xp == 0), id + " devia existir no nível 1")
	_conferir(_ler_texto(salvamento.caminho(1)) == original, "ler mudou o arquivo")
	yield(_ir("menu"), "completed")
	_apertar("Opcoes/Carregar")
	_conferir("nível %d" % nivel_esperado in _texto("Espacos/Espaco1/Texto"), "resumo no menu")
	_apertar("Espacos/Espaco1/Usar")
	yield(_quadros(4), "completed")
	_avisado = _texto("Aviso")
	campanha._gravar()
	var guardados := _arquivos("versao%d" % versao)
	_conferir(guardados.size() == 1 and _ler_texto(salvamento.pasta_dados + "saves/" + guardados[0]) == original, "original não preservado: %s" % [guardados])
	for _i in 2:
		campanha.sair()
		campanha.continuar(1)
		campanha._gravar()
	_conferir(campanha.perfil.moedas == moedas and campanha.perfil.herois[heroi].xp == xp and campanha.perfil.conversao.empty(), "devolveu de novo: %d" % campanha.perfil.moedas)
	_conferir(_arquivos("versao").size() == 1, "o original foi trocado")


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
	_conferir(campanha.perfil.moedas == 100, "primeira vitória: %d" % campanha.perfil.moedas)
	_conferir("+100 moedas" in current_scene.get_node("Resultado/Caixa/Detalhes").text and not current_scene.get_node("Resultado/Caixa/TentarDeNovo").visible, "painel de resultado")
	# Repetir a entrega, avançar a simulação e receber dano de novo não rendem nada.
	campanha.aplicar_resultado(pedido, batalha.resultado)
	_vencer()
	_avancar(1.0)
	_conferir(campanha.perfil.moedas == 100, "recompensa em dobro: %d" % campanha.perfil.moedas)
	# Fechar o jogo com o resultado na tela: o que vale é o arquivo.
	campanha.perfil = null
	change_scene("res://cenas/telas/menu.tscn")
	yield(_quadros(4), "completed")
	campanha.continuar(1)
	_conferir(campanha.perfil.moedas == 100 and campanha.perfil.vencidos == ["vau_do_moinho"], "fechar no resultado perdeu ou dobrou: %d" % campanha.perfil.moedas)
	campanha.escolher_estagio(0)
	yield(_abrir_batalha(), "completed")
	_vencer()
	_conferir(campanha.perfil.moedas == 125, "repetição: %d" % campanha.perfil.moedas)
	_apertar("Resultado/Caixa/Continuar")
	yield(_quadros(4), "completed")
	_conferir(current_scene.name == "TelaCampanha" and campanha.perfil.moedas == 125, "Continuar mudou as moedas")
	_anotar("derrota 0; primeira vitória 100; repetição 25; entregar de novo ou fechar no resultado não muda; %d de ouro não virou moeda" % (ouro + 5000))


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
	var partes := [batalha._tempo, batalha.economia.ouro, batalha.registro.total(), batalha.comandante.economia._fracao, batalha.heroi.habilidades.mana, batalha.projeteis.quantidade_ativa(), batalha.heroi.habilidades._recargas]
	for lado in batalha.registro.unidades:
		for u in lado:
			partes.append([u.position, u.vida, u.frame])
	return str(partes)


func _abandonar() -> void:
	_jogo("guerreiro", 10)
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
	_conferir(campanha.perfil.moedas == 10, "moedas erradas")
	yield(_teclar(KEY_ESCAPE), "completed")
	_conferir(not paused, "pausou depois do fim")
	_anotar("cancelar manteve a batalha; confirmar deu derrota, 0 moedas; Esc não pausa depois do fim")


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
		for campo in ["id", "nome", "descricao", "largura_campo", "numero", "inimigos", "cor_ceu", "cor_chao"]:
			var chave := "%s=%s" % [campo, e.get(campo)]
			_conferir(not vistos.has(chave), "repetido: " + chave)
			vistos[chave] = true
		_conferir(e.moedas(false) > 0 and e.moedas(false) < e.moedas(true) and e.xp(false) > 0 and e.xp(false) < e.xp(true), "recompensa parcial")
		_conferir(e.vida_da_fortaleza(true) > vida_anterior, "fortaleza não cresce")
		vida_anterior = e.vida_da_fortaleza(true)
		campanha.estagio_escolhido = i
		yield(_abrir_batalha(), "completed")
		_avancar(1.0)
		_conferir(batalha._camera.largura_campo == e.largura_campo and batalha.get_node("Ceu/Imagem").modulate == e.cor_ceu, "campo ou cor do estágio %d" % (i + 1))
		batalha.heroi.receber_dano(1e9, INIMIGO)
		_conferir(batalha.resultado != null and batalha.resultado.motivo == "heroi_morto", "estágio %d não encerrou" % (i + 1))
	_anotar("5 estágios sem valores repetidos em 8 campos; fortaleza cresce; morte do herói encerrou os 5")


func _teclado() -> void:
	_limpar()
	yield(_ir("menu"), "completed")
	yield(_teclar(KEY_ENTER), "completed") # Novo Jogo
	_conferir(current_scene.get_node("Espacos").visible, "Enter não abriu os espaços")
	yield(_teclar(KEY_DOWN), "completed")
	yield(_teclar(KEY_ENTER), "completed") # espaço 2
	yield(_teclar(KEY_2), "completed") # Mago
	yield(_quadros(4), "completed")
	_conferir(current_scene.name == "TelaCampanha" and campanha.espaco == 2 and campanha.perfil.protagonista == "mago_de_fogo", "teclado não criou o jogo no espaço 2")
	campanha.perfil.moedas = 450
	yield(_teclar(KEY_4), "completed") # Loja
	yield(_teclar(KEY_ENTER), "completed")
	_conferir(campanha.perfil.moedas == 50, "Enter não comprou o aprimoramento")
	yield(_teclar(KEY_5), "completed") # Pronto
	yield(_teclar(KEY_ENTER), "completed")
	yield(_quadros(4), "completed")
	_conferir(current_scene.name == "Carregamento", "Enter não iniciou")
	yield(_ir("campanha"), "completed")
	yield(_teclar(KEY_ESCAPE), "completed")
	yield(_quadros(4), "completed")
	_conferir(current_scene.name == "Menu", "Esc não voltou ao menu")
	_anotar("novo jogo no espaço 2, Mago, um aprimoramento e início da batalha só com teclas; Esc voltou ao menu")


func _salvamentos_reais() -> void:
	_conferir(_impressao_dos_reais() == _reais, "os testes tocaram nos arquivos reais")
	_anotar("pasta do jogo idêntica antes e depois")
	yield(self, "idle_frame")
