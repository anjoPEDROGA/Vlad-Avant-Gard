extends Reference
# Textos de compra e proteção contra clique duplo, para as telas que vendem.

const INTERVALO := 300 # milissegundos entre duas compras
const Servico := preload("res://scripts/servicos/campanha.gd")
const RESPOSTAS := {
	Servico.Compra.OK: "",
	Servico.Compra.SEM_MOEDAS: "Moedas insuficientes.",
	Servico.Compra.NO_LIMITE: "Você já chegou ao máximo.",
	Servico.Compra.BLOQUEADA: "O herói ainda não tem nível para esta habilidade.",
	Servico.Compra.INDISPONIVEL: "Indisponível.",
}

var _ultima := -INTERVALO


# Falso no segundo clique de um clique duplo.
func liberada() -> bool:
	var agora := OS.get_ticks_msec()
	if agora - _ultima < INTERVALO:
		return false
	_ultima = agora
	return true
