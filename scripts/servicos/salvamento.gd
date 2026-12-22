extends Node
# Serviço global: grava e lê os espaços de salvamento.
#
# Gravação: escreve em um arquivo temporário, confere, guarda o anterior como
# cópia e só então troca. Em qualquer ponto de falha sobra um arquivo inteiro.
# Um arquivo ilegível ou de versão desconhecida nunca é apagado: ao gravar por
# cima, ele é renomeado e fica na pasta. O mesmo vale para o de uma versão
# antiga: ele é convertido ao ler, e o original fica guardado.

enum Estado { VAZIO, OK, RECUPERADO, ILEGIVEL, VERSAO_DESCONHECIDA }

const Perfil := preload("res://scripts/modelos/perfil.gd")
const Migracao := preload("res://scripts/modelos/migracao.gd")
const CAMPANHA := preload("res://dados/campanha.tres")
const VERSAO := 3
const ESPACOS := 3
# Usado pelos testes, para nunca tocar nos salvamentos de quem joga.
const ARGUMENTO_PASTA := "--pasta-dados="

var pasta_dados := "user://"


func _init() -> void:
	for argumento in OS.get_cmdline_args():
		if argumento.begins_with(ARGUMENTO_PASTA):
			pasta_dados = argumento.trim_prefix(ARGUMENTO_PASTA)
			if not pasta_dados.ends_with("/"):
				pasta_dados += "/"


func caminho(espaco: int, final := ".json") -> String:
	return "%ssaves/espaco_%d%s" % [pasta_dados, espaco, final]


# Devolve {"estado", "perfil"}. O perfil só existe em OK e RECUPERADO.
func ler(espaco: int) -> Dictionary:
	var principal := _ler_arquivo(caminho(espaco))
	if principal.estado == Estado.OK:
		return principal
	var estado: int = principal.estado
	# O temporário só sobra inteiro se a troca foi interrompida: é o mais novo.
	for final in [".tmp", ".bak"]:
		var reserva := _ler_arquivo(caminho(espaco, final))
		if reserva.estado == Estado.OK:
			return {"estado": Estado.RECUPERADO, "perfil": reserva.perfil}
		if estado == Estado.VAZIO:
			estado = reserva.estado
	return {"estado": estado, "perfil": null}


func gravar(espaco: int, perfil: Reference) -> bool:
	var pasta := Directory.new()
	if not pasta.dir_exists(pasta_dados + "saves") and pasta.make_dir_recursive(pasta_dados + "saves") != OK:
		return false
	var principal := caminho(espaco)
	# Se só restou um temporário inteiro, ele é o progresso atual: promove antes.
	if not pasta.file_exists(principal) and _ler_arquivo(caminho(espaco, ".tmp")).estado == Estado.OK:
		if pasta.rename(caminho(espaco, ".tmp"), principal) != OK:
			return false
	var arquivo := File.new()
	if arquivo.open(caminho(espaco, ".tmp"), File.WRITE) != OK:
		return false
	arquivo.store_string(JSON.print({"versao": VERSAO, "perfil": perfil.para_dicionario()}, "\t"))
	var erro := arquivo.get_error()
	arquivo.close()
	if erro != OK or _ler_arquivo(caminho(espaco, ".tmp")).estado != Estado.OK:
		return false
	if pasta.file_exists(principal):
		var destino := caminho(espaco, ".bak")
		var anterior := _ler_arquivo(principal)
		if anterior.estado != Estado.OK:
			destino = _nome_preservado(espaco, ".json")
		elif anterior.versao < VERSAO:
			destino = _nome_preservado(espaco, ".json", "versao%d" % anterior.versao)
		if pasta.rename(principal, destino) != OK:
			return false
	return pasta.rename(caminho(espaco, ".tmp"), principal) == OK


# Só depois da confirmação de quem joga. O que não dá para ler é preservado.
func apagar(espaco: int) -> void:
	var pasta := Directory.new()
	for final in [".json", ".tmp", ".bak"]:
		var nome := caminho(espaco, final)
		var estado: int = _ler_arquivo(nome).estado
		if estado == Estado.OK:
			pasta.remove(nome)
		elif estado != Estado.VAZIO:
			pasta.rename(nome, _nome_preservado(espaco, final))


func _nome_preservado(espaco: int, final: String, motivo := "preservado") -> String:
	return caminho(espaco, ".%s-%d-%d%s" % [motivo, OS.get_unix_time(), OS.get_ticks_msec(), final])


func existe_algum() -> bool:
	for espaco in range(1, ESPACOS + 1):
		if ler(espaco).estado != Estado.VAZIO:
			return true
	return false


func _ler_arquivo(nome: String) -> Dictionary:
	var arquivo := File.new()
	if not arquivo.file_exists(nome):
		return {"estado": Estado.VAZIO, "perfil": null}
	if arquivo.open(nome, File.READ) != OK:
		return {"estado": Estado.ILEGIVEL, "perfil": null}
	var texto := arquivo.get_as_text()
	arquivo.close()
	# validate_json não escreve erros no console, ao contrário de JSON.parse.
	if validate_json(texto) != "":
		return {"estado": Estado.ILEGIVEL, "perfil": null}
	var leitura := JSON.parse(texto)
	if not leitura.result is Dictionary:
		return {"estado": Estado.ILEGIVEL, "perfil": null}
	var versao = leitura.result.get("versao")
	if not versao is float:
		return {"estado": Estado.ILEGIVEL, "perfil": null}
	if versao < 1 or versao > VERSAO or versao != int(versao):
		return {"estado": Estado.VERSAO_DESCONHECIDA, "perfil": null}
	var dados = leitura.result.get("perfil")
	if versao < VERSAO:
		dados = Migracao.atualizar(dados, int(versao))
	var perfil: Reference = Perfil.ler(dados, CAMPANHA)
	return {"estado": Estado.OK if perfil != null else Estado.ILEGIVEL, "perfil": perfil, "versao": int(versao)}
