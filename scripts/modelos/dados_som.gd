extends Resource
# Um som e as regras para ele não se acumular.

export(String) var id := ""
export(AudioStream) var arquivo
export(float) var volume_db := -8.0
export(float) var intervalo := 0.06 # segundos entre dois inícios do mesmo som
export(int) var maximo_de_vozes := 2 # cópias simultâneas do mesmo som
export(int) var prioridade := 1 # com tudo ocupado, a maior toma a voz da menor
