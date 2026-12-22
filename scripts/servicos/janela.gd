extends Node
# Serviço global: F11 alterna janela e tela cheia em qualquer tela.


func _init() -> void:
	pause_mode = PAUSE_MODE_PROCESS # também com a batalha pausada


func _input(evento: InputEvent) -> void:
	if evento.is_action_pressed("tela_cheia") and not evento.is_echo():
		Configuracoes.definir("tela_cheia", not OS.window_fullscreen)
