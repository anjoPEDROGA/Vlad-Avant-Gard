extends Reference
# IA de tropas, inimigos e heróis aliados, independente do jogador.
# As diferenças entre eles vêm só dos dados: projétil, distância e habilidades.
# Escolhe o alvo e a fileira algumas vezes por segundo; anda a cada quadro.

const Efeito := preload("res://scripts/modelos/dados_efeito.gd")
const Habilidade := preload("res://scripts/modelos/dados_habilidade.gd")
const INTERVALO_DECISAO := 0.2 # segundos
const VIDA_PARA_CURAR := 0.7 # cura se alguém estiver abaixo desta fração

var alvo: Node2D
var _tempo_ate_decidir := 0.0
var _bloqueada := false
var _recuando := false


# O atraso inicial espalha as decisões das unidades entre os quadros.
func _init(atraso := 0.0) -> void:
	_tempo_ate_decidir = atraso


func decidir(unidade: Node2D, delta: float) -> void:
	_tempo_ate_decidir -= delta
	if _tempo_ate_decidir <= 0.0 or (alvo != null and not _alvo_valido()):
		_tempo_ate_decidir = INTERVALO_DECISAO
		_escolher_alvo(unidade)
		_verificar_caminho(unidade)
		_recuando = _deve_recuar(unidade)
		if _usar_habilidade(unidade):
			return

	if alvo != null and unidade.alcanca(alvo):
		if unidade.atacar(alvo):
			return
		if _recuando:
			unidade.mover(-_direcao_desejada(unidade), delta)
			return
		# No cerco, entre um golpe e outro, encosta na fortaleza e abre
		# lugar para quem vem atrás.
		if not _bloqueada and unidade.distancia_ate(alvo) > unidade.alcance:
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
# Quem foi provocado só enxerga o provocador.
func _escolher_alvo(unidade: Node2D) -> void:
	var provocador = unidade.efeitos.provocador
	if is_instance_valid(provocador) and provocador.vivo:
		alvo = provocador
		return
	alvo = unidade.registro.oponente_mais_proximo(unidade, unidade.deteccao)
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
	if alvo != null and unidade.distancia_ate(alvo) <= unidade.alcance:
		return
	unidade.virar(_direcao_desejada(unidade))
	_procurar_passagem(unidade)


func _procurar_passagem(unidade: Node2D) -> void:
	if not unidade.registro.bloqueado(unidade, unidade.fileira):
		return
	for vizinha in [unidade.fileira + 1, unidade.fileira - 1]:
		if vizinha >= 0 and vizinha < unidade.registro.FILEIRAS \
				and unidade.registro.fileira_livre(unidade, vizinha):
			unidade.fileira = vizinha
			return
	_bloqueada = true


# Quem luta de longe recua entre um tiro e outro se o oponente encostar.
func _deve_recuar(unidade: Node2D) -> bool:
	if unidade.distancia_segura <= 0.0 or alvo == null or alvo == unidade.registro.fortaleza_adversaria(unidade.lado):
		return false
	return unidade.distancia_ate(alvo) < unidade.distancia_segura \
		and unidade.registro.recuo_livre(unidade, -sign(_direcao_desejada(unidade)))


# A última da lista, a Ultimate, tem preferência.
func _usar_habilidade(unidade: Node2D) -> bool:
	for i in range(unidade.habilidades.lista.size() - 1, -1, -1):
		if not unidade.habilidades.pronta(i):
			continue
		var habilidade: Resource = unidade.habilidades.lista[i]
		if habilidade.alvo == Habilidade.Alvo.INIMIGOS and alvo != null and unidade.estado != unidade.Estado.ATACANDO:
			unidade.virar(_direcao_desejada(unidade))
		if _vale_a_pena(unidade, habilidade):
			return unidade.usar_habilidade(i)
	return false


func _vale_a_pena(unidade: Node2D, habilidade: Resource) -> bool:
	if habilidade.forma == Habilidade.Forma.PROPRIO:
		return alvo != null and unidade.habilidades.em_combate() and unidade.vida < unidade.vida_maxima
	var alvos: Array = unidade.executor.alvos(unidade, habilidade)
	if habilidade.alvo == Habilidade.Alvo.INIMIGOS:
		return alvos.size() >= habilidade.minimo_alvos_ia
	for efeito in habilidade.efeitos:
		if efeito.tipo == Efeito.Tipo.CURA:
			var feridos := 0
			for aliado in alvos:
				feridos += int(aliado.vida < aliado.vida_maxima * VIDA_PARA_CURAR)
			return feridos >= habilidade.minimo_alvos_ia
	# Defesa e escudo: só com luta por perto.
	return alvo != null and alvos.size() >= habilidade.minimo_alvos_ia
