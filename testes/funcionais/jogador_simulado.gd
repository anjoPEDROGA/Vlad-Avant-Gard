extends Reference
# Jogador simples para testar a batalha inteira. Usa só o que uma pessoa usa:
# ações do Input Map e pedido de recrutamento. Só decide a cada `reacao` segundos.

var reacao := 0.25
var recua := true # ferido, fica atrás da tropa
var vida_para_pocao := 0.4
var afasta_do_chefe := true # quem atira não luta colado nele
var esquiva := true # sai da frente quando o chefe anuncia a investida
var completo := true # usa também habilidades, poções e heróis aliados
var recrutados := 0
var herois := 0
var habilidades := 0
var pocoes := 0
var _espera := 0.0
const COMPRAS := [0, 0, 2, 0, 1, 0, 3] # as quatro tropas, a leve mais vezes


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
	if (esquiva and _fugir_da_investida(batalha)) or (afasta_do_chefe and _manter_distancia(batalha)):
		return
	var ferido: bool = recua and heroi.vida < heroi.vida_maxima * 0.5 and batalha.registro.unidades[0].size() > 2
	var destino := frente - 260.0 if ferido else frente + 10.0
	var alvo: Node2D = batalha.registro.oponente_mais_proximo(heroi, max(260.0, heroi.alcance))
	if completo:
		_usar_recursos(batalha, alvo)
	var fortaleza: Node2D = batalha.registro.fortalezas[1]
	if alvo != null and not ferido and alvo.position.x < frente + 120.0:
		destino = alvo.position.x - max(60.0, heroi.alcance * 0.8)
	# Protegida, ela não perde vida: vai atrás do chefe, onde ele estiver.
	if fortaleza.protegida and is_instance_valid(batalha.chefe) and alvo == null:
		var lado := 1.0 if heroi.position.x > batalha.chefe.position.x else -1.0
		destino = batalha.chefe.position.x + lado * max(60.0, heroi.alcance * 0.8)
	var perto: bool = (alvo != null and heroi.distancia_ate(alvo) <= heroi.alcance) or (heroi.alcanca(fortaleza) and not fortaleza.protegida)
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


# Recua, ou passa para trás dele quando já está mais perto disso.
func _fugir_da_investida(batalha: Node2D) -> bool:
	var chefe = batalha.chefe
	if not is_instance_valid(chefe) or not chefe.vivo or chefe.controle.fase == chefe.controle.Fase.NORMAL:
		return false
	var heroi: Node2D = batalha.heroi
	var a_frente: float = (heroi.position.x - chefe.position.x) * chefe.controle.sentido
	if a_frente < 0.0 or a_frente > 420.0:
		return false
	var para_tras: bool = a_frente < 60.0
	_pressionar("heroi_atacar", false)
	_pressionar("heroi_direita", (chefe.controle.sentido > 0.0) != para_tras)
	_pressionar("heroi_esquerda", (chefe.controle.sentido < 0.0) != para_tras)
	return true


# Só enquanto o chefe estiver perto demais; depois volta a atirar.
func _manter_distancia(batalha: Node2D) -> bool:
	var chefe = batalha.chefe
	var heroi: Node2D = batalha.heroi
	if heroi.alcance <= 60.0 or not is_instance_valid(chefe) or not chefe.vivo or heroi.distancia_ate(chefe) > heroi.alcance * 0.5 \
			or heroi.position.x < heroi.limite_esquerdo + 60.0:
		return false
	_pressionar("heroi_atacar", false)
	_pressionar("heroi_direita", heroi.position.x > chefe.position.x)
	_pressionar("heroi_esquerda", heroi.position.x <= chefe.position.x)
	return true


# Mantém alguma tropa, chama os heróis aliados quando pode e gasta a sobra.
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
	var indice: int = COMPRAS[recrutados % COMPRAS.size()] if completo else 0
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
