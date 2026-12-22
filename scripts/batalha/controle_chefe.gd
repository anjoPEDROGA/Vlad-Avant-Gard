extends "res://scripts/batalha/controle_ia.gd"
# Chefe da área 1-1: luta como os outros e, de tempos em tempos, para, avisa e
# investe em linha reta. O sentido fica decidido no aviso: sair da frente evita.

enum Fase { NORMAL, AVISO, INVESTIDA }

var fase: int = Fase.NORMAL
var sentido := 1.0

var _proximo_aviso := -1.0 # na idade da unidade
var _tempo := 0.0
var _restante := 0.0
var _origem: Reference
var _atingidos := []

func _init(atraso := 0.0).(atraso) -> void:
	pass


func decidir(unidade: Node2D, delta: float) -> void:
	if _proximo_aviso < 0.0:
		_proximo_aviso = unidade.dados.investida_intervalo
	match fase:
		Fase.NORMAL:
			if unidade.idade >= _proximo_aviso and _anunciar(unidade):
				return
			.decidir(unidade, delta)
		Fase.AVISO:
			_tempo -= delta
			if _tempo <= 0.0:
				_partir(unidade)
		Fase.INVESTIDA:
			_correr(unidade, delta)


# Espera haver alguém no trajeto: não investe no vazio.
func _anunciar(unidade: Node2D) -> bool:
	var distancia: float = unidade.dados.investida_distancia * unidade.REGRAS.pixels_por_alcance
	var perto: Node2D = unidade.registro.oponente_mais_proximo(unidade, distancia)
	if perto == null:
		return false
	sentido = 1.0 if perto.position.x > unidade.position.x else -1.0
	unidade.parar()
	unidade.virar(sentido)
	unidade.alertar(true)
	unidade.executor.anunciar_investida(unidade, sentido)
	_proximo_aviso = unidade.idade + unidade.dados.investida_intervalo
	_tempo = unidade.dados.investida_aviso
	fase = Fase.AVISO
	return true


func _partir(unidade: Node2D) -> void:
	fase = Fase.INVESTIDA
	_restante = unidade.dados.investida_distancia * unidade.REGRAS.pixels_por_alcance
	_origem = unidade.origem()
	_atingidos.clear()
	unidade.alertar(false)
	unidade.registro.emit_signal("acontecimento", "investida", unidade.position.x)
	_atropelar(unidade, unidade.position.x)


func _correr(unidade: Node2D, delta: float) -> void:
	var antes: float = unidade.position.x
	var passo: float = min(_restante, unidade.dados.investida_velocidade * delta)
	_restante -= passo
	if unidade.arrancar(sentido, passo) < passo - 0.01: # chegou ao limite do campo
		_restante = 0.0
	_atropelar(unidade, antes)
	if _restante <= 0.0:
		fase = Fase.NORMAL
		unidade.parar()


# Uma vez cada um. Quem ficou às costas do chefe no início não é atingido.
func _atropelar(unidade: Node2D, antes: float) -> void:
	var agora: float = unidade.position.x
	var ponta: float = agora + sentido * unidade.meia_largura
	for alvo_da_vez in unidade.registro.combatentes_na_area(1 - unidade.lado, (antes + ponta) / 2.0, abs(ponta - antes) / 2.0):
		if alvo_da_vez in _atingidos or (alvo_da_vez.position.x - antes) * sentido < 0.0:
			continue
		_atingidos.append(alvo_da_vez)
		alvo_da_vez.receber_golpe(_origem, unidade.dados.investida_dano)
		unidade.registro.emit_signal("acontecimento", "impacto", alvo_da_vez.position.x)
