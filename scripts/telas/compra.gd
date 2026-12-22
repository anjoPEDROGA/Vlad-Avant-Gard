extends Reference
# Textos de compra e proteção contra clique duplo, comuns à loja e ao herói.

const INTERVALO := 300 # milissegundos entre duas compras
const RESPOSTAS := {
	Campanha.Compra.OK: "",
	Campanha.Compra.SEM_MOEDAS: "Moedas insuficientes.",
	Campanha.Compra.NO_LIMITE: "Você já chegou ao máximo.",
	Campanha.Compra.INDISPONIVEL: "Indisponível.",
}

var _ultima := -INTERVALO


# Falso no segundo clique de um clique duplo.
func liberada() -> bool:
	var agora := OS.get_ticks_msec()
	if agora - _ultima < INTERVALO:
		return false
	_ultima = agora
	return true
