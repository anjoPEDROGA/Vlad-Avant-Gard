extends Reference
# Tudo o que a batalha precisa receber de quem a inicia.

var estagio: Resource # DadosEstagio
var classe: Resource # DadosClasse do herói do jogador, já com melhorias
var pocoes := [] # DadosItem
var quantidades := [] # na mesma ordem de pocoes


# Sem classe ou poções, valem as sugeridas pelo estágio.
func _init(dados_do_estagio: Resource, classe_escolhida: Resource = null, pocoes_levadas = null, quantidades_levadas := []) -> void:
	estagio = dados_do_estagio
	classe = classe_escolhida if classe_escolhida != null else dados_do_estagio.heroi
	pocoes = pocoes_levadas if pocoes_levadas != null else estagio.pocoes
	quantidades = quantidades_levadas if pocoes_levadas != null else estagio.quantidade_pocoes
