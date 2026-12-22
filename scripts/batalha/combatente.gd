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
var vivo := true
var meia_largura := 0.0
var folga_cerco := 0.0 # distância extra em que pode ser atacado


func definir_vida(maxima: float) -> void:
	vida_maxima = max(1.0, maxima)
	vida = vida_maxima
	vivo = true


# Devolve falso quando o dano é recusado: alvo morto ou atacante do mesmo lado.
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
func aplicar_efeito(efeito: Resource, lado_de_origem: int, poder := 1.0) -> bool:
	return efeito.tipo == Efeito.Tipo.DANO and receber_dano(efeito.valor * poder, lado_de_origem)


# Dano que sobra depois das proteções.
func _absorver(quantia: float) -> float:
	return quantia


func _ao_morrer() -> void:
	pass
