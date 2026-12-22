extends Sprite
# Base de tudo o que tem lado e vida: unidades e fortalezas.

signal vida_alterada(vida, vida_maxima)
signal morreu(combatente)

const JOGADOR := 0
const INIMIGO := 1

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
	vida = max(0.0, vida - quantia)
	emit_signal("vida_alterada", vida, vida_maxima)
	if vida <= 0.0:
		vivo = false
		_ao_morrer()
		emit_signal("morreu", self)
	return true


func _ao_morrer() -> void:
	pass
