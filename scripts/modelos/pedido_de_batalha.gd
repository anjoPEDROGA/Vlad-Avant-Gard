extends Reference
# Tudo o que a batalha precisa receber de quem a inicia.

var estagio: Resource # DadosEstagio
var classe: Resource # DadosClasse do protagonista, já com melhorias
var nivel := 1 # dos heróis; os níveis de verdade chegam em outra etapa


# Sem classe, vale a sugerida pelo estágio.
func _init(dados_do_estagio: Resource, classe_escolhida: Resource = null) -> void:
	estagio = dados_do_estagio
	classe = classe_escolhida if classe_escolhida != null else dados_do_estagio.heroi
