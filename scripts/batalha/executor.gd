extends Reference
# Transforma ataques à distância, habilidades e poções em efeitos nos alvos.
# Não decide quando usar: isso é do controle de cada unidade.

const Habilidade := preload("res://scripts/modelos/dados_habilidade.gd")
const FOLGA_DO_TIRO := 130.0 # o projétil comum vai um pouco além do alcance

var _registro: Reference
var _projeteis: Node2D
var _visuais: Node2D


func _init(registro: Reference, projeteis: Node2D, visuais: Node2D) -> void:
	_registro = registro
	_projeteis = projeteis
	_visuais = visuais


# Falso quando não há projétil livre; quem chamou tenta de novo em seguida.
func atirar(unidade: Node2D, alvo: Node2D) -> bool:
	return _avisar(_projeteis.disparar(unidade, alvo, unidade.dados.projetil,
		unidade.dados.alcance + unidade.meia_largura + FOLGA_DO_TIRO,
		unidade.dano_atual(), [], unidade.efeitos.multiplicador_dano), "disparo", unidade)


func usar(unidade: Node2D, habilidade: Resource) -> bool:
	if habilidade.forma == Habilidade.Forma.PROJETIL:
		return _avisar(_projeteis.disparar(unidade, null, habilidade.projetil, habilidade.alcance,
			0.0, habilidade.efeitos, unidade.efeitos.multiplicador_dano), habilidade.som, unidade)
	var poder: float = unidade.efeitos.multiplicador_dano
	_visuais.area(Vector2(_centro(unidade, habilidade), unidade.position.y + 40.0), habilidade.raio, habilidade.cor)
	for alvo in alvos(unidade, habilidade, true):
		for efeito in habilidade.efeitos:
			alvo.aplicar_efeito(efeito, unidade.lado, poder)
	return _avisar(true, habilidade.som, unidade)


func _avisar(aconteceu: bool, tipo: String, unidade: Node2D) -> bool:
	if aconteceu and tipo != "":
		_registro.emit_signal("acontecimento", tipo, unidade.position.x)
	return aconteceu


# Quem seria atingido agora. A IA usa a mesma conta para decidir.
func alvos(unidade: Node2D, habilidade: Resource, com_fortaleza := false) -> Array:
	var lado: int = unidade.lado if habilidade.alvo == Habilidade.Alvo.ALIADOS else 1 - unidade.lado
	if habilidade.forma == Habilidade.Forma.PROJETIL:
		var meio: float = habilidade.alcance / 2.0
		return _registro.combatentes_na_area(lado, unidade.position.x + unidade.direcao * meio, meio, com_fortaleza)
	return _registro.combatentes_na_area(lado, _centro(unidade, habilidade), habilidade.raio, com_fortaleza)


func _centro(unidade: Node2D, habilidade: Resource) -> float:
	if habilidade.forma == Habilidade.Forma.AREA_A_FRENTE:
		return unidade.position.x + unidade.direcao * habilidade.alcance
	return unidade.position.x
