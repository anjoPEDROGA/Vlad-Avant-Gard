extends Reference
# Retrato de quem ataca, no instante do ataque: um projétil no ar continua
# valendo mesmo que o atirador morra. Concentra a fórmula de dano.

const Dados := preload("res://scripts/modelos/dados_unidade.gd")

var lado := 0
var ataque := 0.0
var k := 100.0
var penetracao := 0.0
var direcao := 1.0
var autor: Node2D
var da_ultimate := false # a Ultimate não carrega a si mesma


func _init(unidade: Node2D, ultimate := false) -> void:
	autor = unidade
	lado = unidade.lado
	ataque = unidade.ataque_atual()
	k = unidade.k
	penetracao = unidade.dados.penetracao
	direcao = unidade.direcao
	da_ultimate = ultimate


func dano(multiplicador: float, defesa: float) -> float:
	return ataque * multiplicador * k / (k + defesa * (1.0 - penetracao))


# Avisado por quem recebeu o golpe.
func acertou(matou: bool) -> void:
	if autor_vivo():
		autor.habilidades.marcar_combate()
		if matou:
			_carregar(Dados.Carga.ABATE, 1)


func atingiu_em_area(unidades: int) -> void:
	if unidades > 1:
		_carregar(Dados.Carga.INIMIGO_EXTRA, unidades - 1)


func usou_cura() -> void:
	_carregar(Dados.Carga.CURA_USADA, 1)


func autor_vivo() -> bool:
	return is_instance_valid(autor) and autor.vivo


func _carregar(motivo: int, vezes: int) -> void:
	if autor_vivo() and not da_ultimate:
		autor.habilidades.carregar_por(motivo, vezes)
