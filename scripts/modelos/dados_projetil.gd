extends Resource
# Aparência e comportamento de um projétil.

export(float) var velocidade := 600.0 # pixels por segundo
export(bool) var atravessa := false # atinge todos no caminho, uma vez cada
export(float) var raio_explosao := 0.0 # pixels; 0 atinge só um alvo
export(Rect2) var regiao := Rect2(544, 768, 48, 10) # área no atlas
export(Color) var cor := Color.white
export(float) var escala := 1.0
