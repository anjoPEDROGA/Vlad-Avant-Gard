extends Reference
# Combatentes vivos, separados por lado, e buscas por distância horizontal.
# As fileiras de profundidade são só visuais: não entram nas distâncias.

signal quantidade_alterada(total)
# Só para quem exibe ou toca som: nada na simulação depende dele.
signal acontecimento(tipo, x)

const FILEIRAS := 6
const ESPACO_ENTRE_ALIADOS := 50.0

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


# Vivos de um lado cujo corpo toca o trecho [x - raio, x + raio].
func combatentes_na_area(lado: int, x: float, raio: float, com_fortaleza := false) -> Array:
	var encontrados := []
	for unidade in unidades[lado]:
		if unidade.vivo and abs(unidade.position.x - x) <= raio + unidade.meia_largura:
			encontrados.append(unidade)
	if com_fortaleza:
		var fortaleza: Node2D = fortalezas[lado]
		if fortaleza.vivo and abs(fortaleza.position.x - x) <= raio + fortaleza.meia_largura:
			encontrados.append(fortaleza)
	return encontrados


# Quantos da lista não são fortalezas.
func so_unidades(lista: Array) -> int:
	var total := lista.size()
	for fortaleza in fortalezas:
		if fortaleza in lista:
			total -= 1
	return total


# Aliado com a menor fração de vida, entre os feridos ao alcance. Não conta
# quem procura nem as fortalezas.
func mais_ferido(de: Node2D, alcance: float) -> Node2D:
	var melhor: Node2D = null
	var menor := 1.0
	for outro in unidades[de.lado]:
		if outro != de and outro.vivo and outro.vida / outro.vida_maxima < menor and de.distancia_ate(outro) <= alcance:
			menor = outro.vida / outro.vida_maxima
			melhor = outro
	return melhor


# Quem luta mais à frente de um lado; nulo se só restaram curandeiros.
func mais_avancado(lado: int) -> Node2D:
	var melhor: Node2D = null
	var sentido := 1.0 if lado == 0 else -1.0
	for unidade in unidades[lado]:
		if unidade.vivo and not unidade.dados.curandeiro \
				and (melhor == null or (unidade.position.x - melhor.position.x) * sentido > 0.0):
			melhor = unidade
	return melhor


# Quantos curandeiros do mesmo lado chegaram antes dele.
func ordem_entre_curandeiros(unidade: Node2D) -> int:
	var antes := 0
	for outro in unidades[unidade.lado]:
		if outro == unidade:
			break
		if outro.dados.curandeiro:
			antes += 1
	return antes


# Verdadeiro se um aliado que segue na mesma direção está logo à frente.
# Aliados em sentido contrário não bloqueiam: assim não existe espera circular.
# Quem luta de perto também passa por quem atira parado, e todos passam pelos
# curandeiros, para chegar à frente.
func bloqueado(unidade: Node2D, fileira: int) -> bool:
	for outro in unidades[unidade.lado]:
		if outro == unidade or outro.fileira != fileira or outro.direcao != unidade.direcao:
			continue
		if outro.dados.curandeiro and not unidade.dados.curandeiro:
			continue
		if outro.dados.projetil != null and unidade.dados.projetil == null:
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


# Verdadeiro se dá para recuar sem entrar em um aliado.
func recuo_livre(unidade: Node2D, sentido: float) -> bool:
	for outro in unidades[unidade.lado]:
		if outro.fileira == unidade.fileira and outro != unidade:
			var atras: float = (outro.position.x - unidade.position.x) * sentido
			if atras > 0.0 and atras < ESPACO_ENTRE_ALIADOS:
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
