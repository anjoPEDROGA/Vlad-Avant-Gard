extends Reference
# O chefe do estágio: espera a fortaleza inimiga chegar à parte da vida que o
# chama, aguarda uma vaga em campo e, quando ele cai, libera a fortaleza.

enum Etapa { SEM_CHEFE, ESPERANDO, CHAMADO, EM_CAMPO, VENCIDO }

var dados: Resource # DadosChefe
var etapa: int = Etapa.SEM_CHEFE
var _fortaleza: Node2D


func _init(chefe: Resource, fortaleza: Node2D, fracao: float) -> void:
	dados = chefe
	_fortaleza = fortaleza
	if dados != null:
		etapa = Etapa.ESPERANDO
		fortaleza.limiar = fortaleza.vida_maxima * fracao
		fortaleza.connect("protecao_alterada", self, "_ao_proteger")


# Verdadeiro uma única vez, quando ele pode ser posto em campo.
func entrar(vagas: int) -> bool:
	if etapa != Etapa.CHAMADO or vagas <= 0:
		return false
	etapa = Etapa.EM_CAMPO
	return true


func em_luta() -> bool:
	return etapa == Etapa.CHAMADO or etapa == Etapa.EM_CAMPO


func morreu() -> void:
	etapa = Etapa.VENCIDO
	_fortaleza.liberar()


func _ao_proteger(protegida: bool) -> void:
	if protegida and etapa == Etapa.ESPERANDO:
		etapa = Etapa.CHAMADO
