extends Resource
# Um herói: quem ele é e no que difere do padrão da classe. O nível, a XP e as
# habilidades aprimoradas são progresso e ficam no perfil, não aqui.

const REGRAS := preload("res://dados/regras.tres")

export(String) var id := "" # gravado nos salvamentos: não mude sem migração
export(String) var nome := "Herói"
export(Resource) var classe # DadosClasse: o padrão que ele segue
export(String) var estilo := ""
export(String, MULTILINE) var historia := ""
export(bool) var inicial := false # já vem com o jogo, de graça

# Diferença para o padrão da classe: 0.1 = 10% a mais. Até 10%, compensando
# em outro atributo.
export(float) var variacao_vida := 0.0
export(float) var variacao_ataque := 0.0
export(float) var variacao_defesa := 0.0
export(float) var variacao_regeneracao := 0.0


func titulo() -> String:
	return "%s, %s %s" % [nome, classe.nome, estilo]


# Os dados que vão para a batalha e para as telas: cópia da classe com o que é
# deste herói. `aprimoramentos` tem o nível de cada habilidade.
func em_batalha(nivel: int, aprimoramentos := [], mapas_concluidos := 0) -> Resource:
	var dados: Resource = classe.duplicate()
	dados.heroi = self
	dados.nivel = nivel
	dados.nome = nome
	dados.vida_maxima *= 1.0 + variacao_vida
	dados.ataque *= 1.0 + variacao_ataque
	dados.defesa *= 1.0 + variacao_defesa
	dados.regeneracao_mana *= 1.0 + variacao_regeneracao
	dados.reducao_da_campanha = REGRAS.reducao_por_mapa * mapas_concluidos
	var habilidades := []
	for i in classe.habilidades.size():
		habilidades.append(classe.habilidades[i].aprimorada(aprimoramentos[i] if i < aprimoramentos.size() else 1))
	dados.habilidades = habilidades
	return dados
