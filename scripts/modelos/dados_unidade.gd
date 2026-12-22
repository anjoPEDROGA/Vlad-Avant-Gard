extends Resource
# Atributos de um tipo de unidade, nas unidades das regras: alcance 1 e
# movimento 1 viram pixels em dados/regras.tres. Somente leitura na batalha.

# O que torna um elite diferente do comum. Cada uma tem um símbolo sobre a barra.
enum Caracteristica { NENHUMA, BLINDADO, VELOZ, EXPLOSIVO, FORTALECEDOR }
enum Carga { NENHUMA, GOLPE_RECEBIDO, INIMIGO_EXTRA, ABATE, CURA_USADA }

export(String) var nome := "Unidade"
export(float) var vida_maxima := 100.0
export(float) var ataque := 10.0
export(float) var defesa := 0.0
export(float) var ataques_por_segundo := 1.0
export(float) var alcance := 1.0 # de borda a borda
export(float) var movimento := 1.0
export(float) var deteccao := 4.0 # de borda a borda
export(float) var distancia_segura := 0.0 # a IA recua se o oponente chegar mais perto
export(float) var tempo_golpe := 0.2 # segundos entre o início do ataque e o dano
export(Resource) var projetil # DadosProjetil; vazio luta corpo a corpo
export(int) var custo := 0 # ouro para recrutar
export(int) var ouro_ao_morrer := -1 # negativo: a fração comum do custo
export(bool) var curandeiro := false # o ataque cura o aliado mais ferido e não fere ninguém

# Só elites.
export(Caracteristica) var caracteristica := Caracteristica.NENHUMA
export(float) var explosao := 0.0 # ao morrer, multiplicador do ATK
export(float) var explosao_raio := 0.0
export(Resource) var aura # DadosEfeito que os aliados próximos recebem
export(float) var aura_raio := 0.0

# Resistências, pensadas para chefes.
export(bool) var imune_a_empurrao := false
export(float) var resistencia_a_controle := 0.0 # 0.5 = metade da lentidão e da provocação

# Só para quem tem habilidades.
export(Array, Resource) var habilidades := [] # DadosHabilidade, sem quantidade fixa
export(float) var regeneracao_mana := 0.0 # por segundo
export(float) var reducao_recarga := 0.0 # CDR: 0.1 = 10% a menos
export(float) var teto_reducao_recarga := 0.3
var reducao_da_campanha := 0.0 # à parte do CDR e do teto dele
export(Carga) var carga_por := Carga.NENHUMA # o que dá carga extra à Ultimate
export(float) var carga_extra := 0.0 # %
export(float) var penetracao := 0.0 # fração da DEF ignorada

export(float) var meia_largura := 22.0 # pixels
export(Texture) var textura
export(int) var linha_atlas := 0 # primeira das duas linhas do tipo no atlas
export(float) var escala := 1.0 # do desenho


# Tropas não crescem com o nível nestes atributos: seguem a escala do estágio.
func vida_no_nivel(_qual: int) -> float:
	return vida_maxima


func ataque_no_nivel(_qual: int) -> float:
	return ataque


func regeneracao_no_nivel(_qual: int) -> float:
	return regeneracao_mana
