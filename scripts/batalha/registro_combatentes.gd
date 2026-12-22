extends Reference
# Combatentes vivos, separados por lado, e buscas por distância horizontal.
# As fileiras de profundidade são só visuais: não entram nas distâncias.

signal quantidade_alterada(total)

const FILEIRAS := 6
const ESPACO_ENTRE_ALIADOS := 34.0

var unidades := [[], []] # índice: lado
var fortalezas := [null, null] # índice: lado


func adicionar(unidade: Node2D) -> void:
	unidades[unidade.lado].append(unidade)
	emit_signal("quantidade_alterada", total())


func remover(unidade: Node2D) -> void:
	unidades[unidade.lado].erase(unidade)
	emit_signal("quantidade_alterada", total())


func total() -> int:
	return unidades[0].size() + unidades[1].size()


func fortaleza_adversaria(lado: int) -> Node2D:
	return fortalezas[1 - lado]


# Oponente vivo mais próximo. Com direcao != 0, só considera quem está à frente.
func oponente_mais_proximo(de: Node2D, alcance: float, direcao := 0.0) -> Node2D:
	var melhor: Node2D = null
	var melhor_distancia := alcance
	var x: float = de.position.x
	for outro in unidades[1 - de.lado]:
		if not outro.vivo:
			continue
		if direcao != 0.0 and (outro.position.x - x) * direcao < -de.meia_largura:
			continue
		var distancia: float = abs(outro.position.x - x) - de.meia_largura - outro.meia_largura
		if distancia <= melhor_distancia:
			melhor_distancia = distancia
			melhor = outro
	return melhor


# Verdadeiro se um aliado que segue na mesma direção está logo à frente.
# Aliados em sentido contrário não bloqueiam: assim não existe espera circular.
func bloqueado(unidade: Node2D, fileira: int) -> bool:
	for outro in unidades[unidade.lado]:
		if outro == unidade or outro.fileira != fileira or outro.direcao != unidade.direcao:
			continue
		var a_frente: float = (outro.position.x - unidade.position.x) * unidade.direcao
		if a_frente > 0.0 and a_frente < ESPACO_ENTRE_ALIADOS:
			return true
		if a_frente == 0.0 and outro.get_instance_id() < unidade.get_instance_id():
			return true
	return false


# Verdadeiro se há lugar para entrar em outra fileira sem encostar em ninguém.
func fileira_livre(unidade: Node2D, fileira: int) -> bool:
	for outro in unidades[unidade.lado]:
		if outro.fileira == fileira and outro != unidade \
				and abs(outro.position.x - unidade.position.x) < ESPACO_ENTRE_ALIADOS:
			return false
	return true


# Fileira com mais espaço livre ao redor de x, para unidades que entram em campo.
func fileira_mais_livre(lado: int, x: float) -> int:
	var melhor := 0
	var maior_folga := -1.0
	for fileira in FILEIRAS:
		var folga := INF
		for outro in unidades[lado]:
			if outro.fileira == fileira:
				folga = min(folga, abs(outro.position.x - x))
		if folga > maior_folga:
			maior_folga = folga
			melhor = fileira
	return melhor
