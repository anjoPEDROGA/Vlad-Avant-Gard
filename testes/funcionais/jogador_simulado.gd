extends Reference
# Jogador simples para testar a batalha inteira. Usa só o que uma pessoa usa:
# ações do Input Map e pedido de recrutamento. Só decide a cada `reacao` segundos.

var reacao := 0.25
var recua := true # ferido, fica atrás da tropa
var vida_para_pocao := 0.4
var completo := true # usa também habilidades, poções e heróis aliados
var recrutados := 0
var herois := 0
var habilidades := 0
var pocoes := 0
var _espera := 0.0


func jogar(batalha: Node2D, delta: float) -> void:
	_espera -= delta
	if _espera > 0.0:
		return
	_espera = reacao
	_recrutar(batalha)

	var heroi: Node2D = batalha.heroi
	var frente: float = heroi.limite_esquerdo + 200.0
	for aliado in batalha.registro.unidades[0]:
		if aliado != heroi:
			frente = max(frente, aliado.position.x)
	# Ferido e com tropa em campo, fica atrás dela. Sem tropa, luta.
	var ferido: bool = recua and heroi.vida < heroi.vida_maxima * 0.5 and batalha.registro.unidades[0].size() > 2
	var destino := frente - 260.0 if ferido else frente + 10.0
	var alvo: Node2D = batalha.registro.oponente_mais_proximo(heroi, max(260.0, heroi.alcance))
	if completo:
		_usar_recursos(batalha, alvo)
	var fortaleza: Node2D = batalha.registro.fortalezas[1]
	if alvo != null and not ferido and alvo.position.x < frente + 120.0:
		destino = alvo.position.x - max(60.0, heroi.alcance * 0.8)
	var perto: bool = (alvo != null and heroi.distancia_ate(alvo) <= heroi.alcance) or heroi.alcanca(fortaleza)
	var diferenca: float = destino - heroi.position.x
	# Vira para o alvo antes de bater: o golpe só acerta quem está à frente.
	if alvo != null and heroi.distancia_ate(alvo) <= heroi.alcance \
			and (not ferido or heroi.position.x <= destino + 25.0):
		_pressionar("heroi_atacar", true)
		_pressionar("heroi_direita", alvo.position.x > heroi.position.x)
		_pressionar("heroi_esquerda", alvo.position.x < heroi.position.x)
		return
	_pressionar("heroi_atacar", perto)
	_pressionar("heroi_direita", diferenca > 25.0 and not perto)
	_pressionar("heroi_esquerda", diferenca < -25.0 and (ferido or not perto))


# Mantém alguns soldados, chama os heróis aliados quando pode e gasta a sobra.
func _recrutar(batalha: Node2D) -> void:
	var tropa: int = batalha.registro.unidades[0].size()
	if tropa >= 4 and completo:
		var falta_heroi := false
		for i in batalha.recrutamento.herois.size():
			var resposta: int = batalha.recrutar_heroi(i)
			if resposta == 0:
				herois += 1
			elif resposta == batalha.recrutamento.Resposta.SEM_OURO:
				falta_heroi = true
		if falta_heroi and tropa >= 6:
			return # guarda ouro
	var indice := 1 if completo and recrutados % 3 == 2 else 0
	if batalha.recrutar(indice) == 0:
		recrutados += 1


# Usa o que a batalha aceitar: ela mesma recusa sem Mana, sem carga ou sem alvo.
func _usar_recursos(batalha: Node2D, alvo: Node2D) -> void:
	var heroi: Node2D = batalha.heroi
	if heroi.vida < heroi.vida_maxima * vida_para_pocao and batalha.usar_pocao(0) == 0:
		pocoes += 1
	for i in range(heroi.habilidades.lista.size() - 1, -1, -1):
		if heroi.habilidades.pronta(i) and _vale_a_pena(batalha, heroi.habilidades.lista[i], alvo) and batalha.usar_habilidade(i) == 0:
			habilidades += 1
			break


func _vale_a_pena(batalha: Node2D, habilidade: Resource, alvo: Node2D) -> bool:
	var heroi: Node2D = batalha.heroi
	if habilidade.alvo == habilidade.Alvo.ALIADOS and habilidade.exige_alvo: # curas
		for aliado in batalha.executor.alvos(heroi, habilidade):
			if aliado.vida < aliado.vida_maxima * 0.7:
				return true
		return false
	if habilidade.exige_alvo:
		return true
	# Proteções e movimentos: só com o inimigo por perto.
	return alvo != null and heroi.distancia_ate(alvo) < 180.0


func _pressionar(acao: String, ligado: bool) -> void:
	if ligado:
		Input.action_press(acao)
	else:
		Input.action_release(acao)
