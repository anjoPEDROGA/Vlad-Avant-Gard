extends Reference
# IA de soldados e inimigos, independente do jogador.
# Escolhe o alvo e a fileira algumas vezes por segundo; anda a cada quadro.

const INTERVALO_DECISAO := 0.2 # segundos

var alvo: Node2D
var _tempo_ate_decidir := 0.0
var _bloqueada := false


# O atraso inicial espalha as decisões das unidades entre os quadros.
func _init(atraso := 0.0) -> void:
	_tempo_ate_decidir = atraso


func decidir(unidade: Node2D, delta: float) -> void:
	_tempo_ate_decidir -= delta
	if _tempo_ate_decidir <= 0.0 or (alvo != null and not _alvo_valido()):
		_tempo_ate_decidir = INTERVALO_DECISAO
		_escolher_alvo(unidade)
		_verificar_caminho(unidade)

	if alvo != null and unidade.alcanca(alvo):
		if unidade.atacar(alvo):
			return
		# No cerco, entre um golpe e outro, encosta na fortaleza e abre
		# lugar para quem vem atrás.
		if not _bloqueada and unidade.distancia_ate(alvo) > unidade.dados.alcance:
			unidade.mover(_direcao_desejada(unidade), delta)
		else:
			unidade.parar()
	elif _bloqueada:
		unidade.parar()
	else:
		unidade.mover(_direcao_desejada(unidade), delta)


func _alvo_valido() -> bool:
	return is_instance_valid(alvo) and alvo.vivo


# Oponentes detectados vêm primeiro. A fortaleza só vira alvo sem eles.
func _escolher_alvo(unidade: Node2D) -> void:
	alvo = unidade.registro.oponente_mais_proximo(unidade, unidade.dados.alcance_deteccao)
	if alvo == null:
		var fortaleza: Node2D = unidade.registro.fortaleza_adversaria(unidade.lado)
		if fortaleza.vivo and unidade.alcanca(fortaleza):
			alvo = fortaleza


func _direcao_desejada(unidade: Node2D) -> float:
	if alvo != null and alvo.position.x != unidade.position.x:
		return alvo.position.x - unidade.position.x
	return unidade.registro.fortaleza_adversaria(unidade.lado).position.x - unidade.position.x


# Se um aliado ocupa o caminho, tenta uma fileira vizinha antes de esperar.
func _verificar_caminho(unidade: Node2D) -> void:
	_bloqueada = false
	if alvo != null and unidade.distancia_ate(alvo) <= unidade.dados.alcance:
		return
	unidade.virar(_direcao_desejada(unidade))
	if not unidade.registro.bloqueado(unidade, unidade.fileira):
		return
	for vizinha in [unidade.fileira + 1, unidade.fileira - 1]:
		if vizinha >= 0 and vizinha < unidade.registro.FILEIRAS \
				and unidade.registro.fileira_livre(unidade, vizinha):
			unidade.fileira = vizinha
			return
	_bloqueada = true
