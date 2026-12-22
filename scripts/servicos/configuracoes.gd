extends Node
# Serviço global: preferências do computador, separadas dos salvamentos.

signal alteradas

const PADRAO := {"tela_cheia": false, "vsync": true, "volume_geral": 80, "volume_efeitos": 80, "mudo": false}
const SECOES := {"tela_cheia": "video", "vsync": "video", "volume_geral": "audio", "volume_efeitos": "audio", "mudo": "audio"}

var valores := PADRAO.duplicate()


func _ready() -> void:
	var arquivo := ConfigFile.new()
	if arquivo.load(_caminho()) == OK:
		for chave in PADRAO:
			# Ausente (arquivo antigo) ou de tipo errado: usa o padrão.
			valores[chave] = _validar(chave, arquivo.get_value(SECOES[chave], chave, PADRAO[chave]))
		_aplicar()


func definir(chave: String, valor) -> void:
	valores[chave] = _validar(chave, valor)
	_aplicar()
	_gravar()
	emit_signal("alteradas")


func restaurar_padrao() -> void:
	valores = PADRAO.duplicate()
	_aplicar()
	_gravar()
	emit_signal("alteradas")


func _validar(chave: String, valor):
	if typeof(valor) != typeof(PADRAO[chave]):
		return PADRAO[chave]
	return int(clamp(valor, 0, 100)) if valor is int else valor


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
		arquivo.set_value(SECOES[chave], chave, valores[chave])
	if arquivo.save(_caminho()) != OK:
		push_warning("Não foi possível gravar as configurações.")
