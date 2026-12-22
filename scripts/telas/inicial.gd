extends Control
# Tela técnica mínima: mostra nome do projeto, versão da engine e renderizador,
# e abre a batalha de teste. Não é o menu do jogo.

const TELA_BATALHA := "res://cenas/telas/tela_batalha.tscn"


func _ready() -> void:
	var renderizador := "GLES3"
	if OS.get_current_video_driver() == OS.VIDEO_DRIVER_GLES2:
		renderizador = "GLES2"
	$Texto.text = "%s\nGodot %s\n%s - %s" % [
		ProjectSettings.get_setting("application/config/name"),
		Engine.get_version_info()["string"],
		renderizador,
		VisualServer.get_video_adapter_name()
	]
	$Iniciar.connect("pressed", self, "_ao_iniciar")
	$Iniciar.grab_focus()


func _ao_iniciar() -> void:
	var erro := get_tree().change_scene(TELA_BATALHA)
	if erro != OK:
		push_error("Não foi possível abrir a batalha (erro %d)" % erro)
