extends Reference
# Ouro da batalha. Não conhece unidades nem interface. Fontes e custos novos
# só precisam chamar ganhar() e gastar() com um motivo próprio.

signal ouro_alterado(ouro, variacao, motivo)

var ouro := 0


func ganhar(quantia: int, motivo: String) -> void:
	if quantia <= 0:
		return
	ouro += quantia
	emit_signal("ouro_alterado", ouro, quantia, motivo)


func pode_pagar(quantia: int) -> bool:
	return quantia >= 0 and ouro >= quantia


func gastar(quantia: int, motivo: String) -> bool:
	if not pode_pagar(quantia):
		return false
	ouro -= quantia
	emit_signal("ouro_alterado", ouro, -quantia, motivo)
	return true
