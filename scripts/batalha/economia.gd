extends Reference
# Ouro de um lado da batalha. Não conhece unidades nem interface. Fontes e
# custos novos só precisam chamar ganhar() e gastar() com um motivo próprio.

signal ouro_alterado(ouro, variacao, motivo)

var ouro := 0
var renda := 0.0 # por segundo
var _fracao := 0.0


func avancar(delta: float) -> void:
	_fracao += renda * delta
	if _fracao >= 1.0:
		var inteiro := int(_fracao)
		_fracao -= inteiro
		ganhar(inteiro, "renda")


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
