extends Control
# Tela técnica mínima: mostra nome do projeto, versão da engine e renderizador.
# Não é o menu do jogo. F11 alterna entre janela e tela cheia.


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


func _input(evento: InputEvent) -> void:
	if evento is InputEventKey and evento.pressed and not evento.echo and evento.scancode == KEY_F11:
		OS.window_fullscreen = not OS.window_fullscreen
