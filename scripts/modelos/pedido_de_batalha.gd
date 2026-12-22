extends Reference
# Tudo o que a batalha precisa receber de quem a inicia.

var estagio: Resource # DadosEstagio


func _init(dados_do_estagio: Resource) -> void:
	estagio = dados_do_estagio
