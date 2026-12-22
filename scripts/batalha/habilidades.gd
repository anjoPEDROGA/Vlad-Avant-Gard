extends Reference
# Habilidades de uma unidade e a recarga de cada uma. Aceita qualquer quantidade.

var lista := [] # DadosHabilidade
var _recargas := []


func _init(habilidades: Array) -> void:
	lista = habilidades
	for _h in lista:
		_recargas.append(0.0)


func avancar(delta: float) -> void:
	for i in _recargas.size():
		if _recargas[i] > 0.0:
			_recargas[i] = max(0.0, _recargas[i] - delta)


func existe(indice: int) -> bool:
	return indice >= 0 and indice < lista.size()


func pronta(indice: int) -> bool:
	return existe(indice) and _recargas[indice] <= 0.0


func recarga(indice: int) -> float:
	return _recargas[indice] if existe(indice) else 0.0


func gastar(indice: int) -> void:
	_recargas[indice] = lista[indice].recarga
