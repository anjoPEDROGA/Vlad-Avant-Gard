extends Sprite
# Base de tudo o que tem lado e vida: unidades e fortalezas.

signal vida_alterada(vida, vida_maxima)
signal morreu(combatente)

const JOGADOR := 0
const INIMIGO := 1
const Efeito := preload("res://scripts/modelos/dados_efeito.gd")

var lado := JOGADOR
var vida := 1.0
var vida_maxima := 1.0
var defesa := 0.0 # base; fortalezas não têm
var vivo := true
var meia_largura := 0.0
var folga_cerco := 0.0 # distância extra em que pode ser atacado


func definir_vida(maxima: float) -> void:
	vida_maxima = max(1.0, maxima)
	vida = vida_maxima
	vivo = true


# Golpe de uma unidade: passa pela DEF do alvo.
func receber_golpe(origem: Reference, multiplicador: float) -> bool:
	if not receber_dano(origem.dano(multiplicador, defesa_atual()), origem.lado):
		return false
	origem.acertou(not vivo)
	return true


func defesa_atual() -> float:
	return defesa


# Dano já calculado. Falso quando é recusado: alvo morto ou atacante do mesmo lado.
func receber_dano(quantia: float, lado_do_atacante: int) -> bool:
	if not vivo or lado_do_atacante == lado or quantia <= 0.0:
		return false
	quantia = _absorver(quantia)
	vida = max(0.0, vida - quantia)
	emit_signal("vida_alterada", vida, vida_maxima)
	if vida <= 0.0:
		vivo = false
		_ao_morrer()
		emit_signal("morreu", self)
	return true


# Fortalezas só aceitam dano. As unidades ampliam esta regra.
func aplicar_efeito(efeito: Resource, origem: Reference) -> bool:
	return efeito.tipo == Efeito.Tipo.DANO and receber_golpe(origem, efeito.valor)


# Dano que sobra depois das proteções.
func _absorver(quantia: float) -> float:
	return quantia


func _ao_morrer() -> void:
	pass
