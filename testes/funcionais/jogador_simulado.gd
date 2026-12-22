extends Reference
# Jogador simples para testar a batalha inteira. Usa só o que uma pessoa usa:
# ações do Input Map e pedido de recrutamento. Só decide a cada `reacao` segundos.

var reacao := 0.25
var recrutados := 0
var _espera := 0.0


func jogar(batalha: Node2D, delta: float) -> void:
	_espera -= delta
	if _espera > 0.0:
		return
	_espera = reacao
	if batalha.recrutar(0) == 0:
		recrutados += 1

	var heroi: Node2D = batalha.heroi
	var frente: float = heroi.limite_esquerdo + 200.0
	for aliado in batalha.registro.unidades[0]:
		if aliado != heroi:
			frente = max(frente, aliado.position.x)
	# Ferido e com tropa em campo, fica atrás dela. Sem tropa, luta.
	var ferido: bool = heroi.vida < heroi.vida_maxima * 0.5 and batalha.registro.unidades[0].size() > 2
	var destino := frente - 260.0 if ferido else frente + 10.0
	var alvo: Node2D = batalha.registro.oponente_mais_proximo(heroi, 260.0)
	var fortaleza: Node2D = batalha.registro.fortalezas[1]
	if alvo != null and not ferido and alvo.position.x < frente + 120.0:
		destino = alvo.position.x - 60.0
	var perto: bool = (alvo != null and heroi.distancia_ate(alvo) <= heroi.dados.alcance) or heroi.alcanca(fortaleza)
	var diferenca: float = destino - heroi.position.x
	# Vira para o alvo antes de bater: o golpe só acerta quem está à frente.
	if alvo != null and heroi.distancia_ate(alvo) <= heroi.dados.alcance \
			and (not ferido or heroi.position.x <= destino + 25.0):
		_pressionar("heroi_atacar", true)
		_pressionar("heroi_direita", alvo.position.x > heroi.position.x)
		_pressionar("heroi_esquerda", alvo.position.x < heroi.position.x)
		return
	_pressionar("heroi_atacar", perto)
	_pressionar("heroi_direita", diferenca > 25.0 and not perto)
	_pressionar("heroi_esquerda", diferenca < -25.0 and (ferido or not perto))


func _pressionar(acao: String, ligado: bool) -> void:
	if ligado:
		Input.action_press(acao)
	else:
		Input.action_release(acao)
