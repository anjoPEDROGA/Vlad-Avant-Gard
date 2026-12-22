extends Resource
# Atributos de um tipo de unidade. Somente leitura durante a batalha.

export(String) var nome := "Unidade"
export(float) var vida_maxima := 100.0
export(float) var dano := 10.0
export(float) var velocidade := 70.0 # pixels por segundo
export(float) var alcance := 16.0 # pixels, de borda a borda
export(float) var alcance_deteccao := 220.0 # pixels, de borda a borda
export(float) var intervalo_ataque := 1.0 # segundos entre o início de dois ataques
export(float) var tempo_golpe := 0.2 # segundos entre o início do ataque e o dano
export(Resource) var projetil # DadosProjetil; vazio luta corpo a corpo
export(float) var distancia_segura := 0.0 # a IA recua se o oponente chegar mais perto
export(Array, Resource) var habilidades := [] # DadosHabilidade, sem quantidade fixa
export(float) var meia_largura := 22.0 # pixels
export(int) var custo := 0 # ouro para recrutar
export(int) var recompensa := 0 # ouro para quem elimina
export(Texture) var textura
export(int) var linha_atlas := 0 # primeira das duas linhas do tipo no atlas
export(float) var escala := 1.0
