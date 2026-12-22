extends Reference
# Ritmo das ondas. Só pede unidades; quem as cria é a batalha.

signal inimigo_pedido(dados)

var ondas := 0
var _estagio: Resource
var _tempo_ate_onda := 0.0
var _proximo_tipo := 0


func _init(estagio: Resource) -> void:
	_estagio = estagio
	_tempo_ate_onda = estagio.primeira_onda


func avancar(delta: float) -> void:
	if _estagio.inimigos.empty():
		return
	_tempo_ate_onda -= delta
	if _tempo_ate_onda > 0.0:
		return
	_tempo_ate_onda += max(0.1, _estagio.intervalo_ondas)
	var quantidade: int = _estagio.inimigos_por_onda + ondas / int(max(1, _estagio.ondas_para_crescer))
	ondas += 1
	for _i in quantidade:
		emit_signal("inimigo_pedido", _estagio.inimigos[_proximo_tipo % _estagio.inimigos.size()])
		_proximo_tipo += 1
