extends Node
# Serviço global: alterna janela e tela cheia em qualquer tela.


func _input(evento: InputEvent) -> void:
	if evento.is_action_pressed("tela_cheia"):
		OS.window_fullscreen = not OS.window_fullscreen
