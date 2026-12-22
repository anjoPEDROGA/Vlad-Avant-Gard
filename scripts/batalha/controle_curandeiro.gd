extends "res://scripts/batalha/controle_ia.gd"
# Curandeiro: não ataca. Cura o aliado mais ferido ao alcance e acompanha a
# linha de frente a uma distância fixa, recuando se um oponente se aproximar.

const DISTANCIA_DA_LINHA := 160.0
const ENTRE_CURANDEIROS := 44.0 # cada um tem o seu lugar, em até três colunas
const COLUNAS := 3
const FOLGA := 20.0 # não corrige diferenças menores que esta

var _posto := 0.0


func _init(atraso := 0.0).(atraso) -> void:
	pass


func decidir(unidade: Node2D, delta: float) -> void:
	_tempo_ate_decidir -= delta
	if _tempo_ate_decidir <= 0.0 or (alvo != null and (not _alvo_valido() or alvo.vida >= alvo.vida_maxima)):
		_tempo_ate_decidir = INTERVALO_DECISAO
		alvo = unidade.registro.mais_ferido(unidade, unidade.alcance)
		_posto = _onde_ficar(unidade)
		_bloqueada = false
		var falta := _posto - unidade.position.x
		if abs(falta) > FOLGA:
			unidade.virar(falta)
			_procurar_passagem(unidade)
	if alvo != null and unidade.distancia_ate(alvo) <= unidade.alcance and unidade.atacar(alvo):
		return
	if abs(_posto - unidade.position.x) > FOLGA and not _bloqueada:
		unidade.mover(_posto - unidade.position.x, delta)
	else:
		unidade.parar()


func _onde_ficar(unidade: Node2D) -> float:
	var frente := 1.0 if unidade.lado == unidade.JOGADOR else -1.0
	var x: float = unidade.position.x
	if unidade.registro.oponente_mais_proximo(unidade, unidade.distancia_segura) != null:
		return x - frente * DISTANCIA_DA_LINHA
	var primeiro: Node2D = unidade.registro.mais_avancado(unidade.lado)
	if primeiro == null: # sozinho, volta para casa
		return unidade.registro.fortalezas[unidade.lado].position.x + frente * DISTANCIA_DA_LINHA
	var coluna: int = unidade.registro.ordem_entre_curandeiros(unidade) % COLUNAS
	return primeiro.position.x - frente * (DISTANCIA_DA_LINHA + coluna * ENTRE_CURANDEIROS)
