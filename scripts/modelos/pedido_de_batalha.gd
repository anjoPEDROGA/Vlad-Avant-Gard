extends Reference
# Tudo o que a batalha precisa receber de quem a inicia.

var estagio: Resource # DadosEstagio
var classe: Resource # DadosClasse do herói do jogador


# Sem classe, vale a sugerida pelo estágio.
func _init(dados_do_estagio: Resource, classe_escolhida: Resource = null) -> void:
	estagio = dados_do_estagio
	classe = classe_escolhida if classe_escolhida != null else dados_do_estagio.heroi
