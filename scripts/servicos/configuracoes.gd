extends Node
# Serviço global: preferências do computador, separadas dos salvamentos.
# O volume fica pendente até existir áudio.

signal alteradas

const PADRAO := {"tela_cheia": false, "vsync": true}
const SECAO := "video"

var valores := PADRAO.duplicate()


func _ready() -> void:
	var arquivo := ConfigFile.new()
	if arquivo.load(_caminho()) == OK:
		for chave in PADRAO:
			var valor = arquivo.get_value(SECAO, chave, PADRAO[chave])
			valores[chave] = valor if valor is bool else PADRAO[chave]
		_aplicar()


func definir(chave: String, valor: bool) -> void:
	valores[chave] = valor
	_aplicar()
	_gravar()
	emit_signal("alteradas")


func restaurar_padrao() -> void:
	valores = PADRAO.duplicate()
	_aplicar()
	_gravar()
	emit_signal("alteradas")


func _caminho() -> String:
	return Salvamento.pasta_dados + "config.cfg"


func _aplicar() -> void:
	if OS.window_fullscreen != valores.tela_cheia:
		OS.window_fullscreen = valores.tela_cheia
	if OS.vsync_enabled != valores.vsync:
		OS.vsync_enabled = valores.vsync


func _gravar() -> void:
	var pasta := Directory.new()
	if not pasta.dir_exists(Salvamento.pasta_dados):
		pasta.make_dir_recursive(Salvamento.pasta_dados)
	var arquivo := ConfigFile.new()
	for chave in valores:
		arquivo.set_value(SECAO, chave, valores[chave])
	if arquivo.save(_caminho()) != OK:
		push_warning("Não foi possível gravar as configurações.")
