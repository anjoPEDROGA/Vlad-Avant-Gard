extends Reference
# Transforma ataques à distância e habilidades em efeitos nos alvos.
# Não decide quando usar: isso é do controle de cada unidade.

const Habilidade := preload("res://scripts/modelos/dados_habilidade.gd")
const Efeito := preload("res://scripts/modelos/dados_efeito.gd")
const REGRAS := preload("res://dados/regras.tres")
const FOLGA_DO_TIRO := 130.0 # o projétil comum vai um pouco além do alcance
const Y_DA_AREA := 40.0
const COR_DA_CURA := Color(0.45, 1.0, 0.55)
const COR_DA_EXPLOSAO := Color(1.0, 0.5, 0.15)

var _registro: Reference
var _projeteis: Node2D
var _visuais: Node2D
var _ondas := [] # repetições que ainda vão acontecer


func _init(registro: Reference, projeteis: Node2D, visuais: Node2D) -> void:
	_registro = registro
	_projeteis = projeteis
	_visuais = visuais


func avancar(delta: float) -> void:
	for onda in _ondas.duplicate():
		onda.restante -= delta
		if onda.restante <= 0.0:
			_ondas.erase(onda)
			_atingir_area(onda.origem, onda.habilidade, onda.centro)


func limpar() -> void:
	_ondas.clear()


# Falso quando não há projétil livre; quem chamou tenta de novo em seguida.
func atirar(unidade: Node2D, alvo: Node2D) -> bool:
	return _avisar(_projeteis.disparar(unidade, alvo, unidade.dados.projetil,
		unidade.alcance + unidade.meia_largura + FOLGA_DO_TIRO, unidade.origem(), 1.0, [], 0.0), "disparo", unidade)


func curar_aliado(unidade: Node2D, aliado: Node2D) -> void:
	if aliado.curar(unidade.ataque_atual()) > 0.0:
		_visuais.area(Vector2(aliado.position.x, aliado.position.y + Y_DA_AREA), 34.0, COR_DA_CURA)
		_avisar(true, "curar", aliado)


# A aura chega aos aliados em volta, menos a quem a emite.
func irradiar(unidade: Node2D) -> void:
	var origem: Reference = unidade.origem()
	for aliado in _registro.combatentes_na_area(unidade.lado, unidade.position.x, _px(unidade.dados.aura_raio)):
		if aliado != unidade:
			aliado.aplicar_efeito(unidade.dados.aura, origem)


# Só tropas e heróis: a fortaleza não sente.
func explodir(unidade: Node2D) -> void:
	var raio := _px(unidade.dados.explosao_raio)
	var origem: Reference = unidade.origem()
	_visuais.area(Vector2(unidade.position.x, unidade.position.y + Y_DA_AREA), raio, COR_DA_EXPLOSAO)
	_avisar(true, "explosao", unidade)
	for alvo in _registro.combatentes_na_area(1 - unidade.lado, unidade.position.x, raio):
		alvo.receber_golpe(origem, unidade.dados.explosao)


# Mostra e faz soar o trajeto de uma investida que ainda vai acontecer.
func anunciar_investida(unidade: Node2D, sentido: float) -> void:
	var inicio: float = unidade.position.x + sentido * unidade.meia_largura
	_visuais.trajeto(unidade, inicio, inicio + sentido * _px(unidade.dados.investida_distancia), unidade.dados.investida_aviso)
	_avisar(true, "aviso", unidade)


func usar(unidade: Node2D, habilidade: Resource) -> bool:
	var origem: Reference = unidade.origem(habilidade.ultimate)
	if habilidade.forma == Habilidade.Forma.PROJETIL and not _projeteis.disparar(unidade, null, habilidade.projetil,
			_px(habilidade.alcance), origem, 0.0, habilidade.efeitos, _px(habilidade.raio)):
		return false
	_avisar(true, habilidade.som, unidade)
	for efeito in habilidade.efeitos_proprios:
		unidade.aplicar_efeito(efeito, origem)
	match habilidade.forma:
		Habilidade.Forma.EM_VOLTA, Habilidade.Forma.A_DISTANCIA:
			_usar_area(unidade, habilidade, origem)
		Habilidade.Forma.PROPRIO:
			_visuais.area(Vector2(unidade.position.x, unidade.position.y + Y_DA_AREA), 60.0, habilidade.cor)
		Habilidade.Forma.INVESTIDA:
			_investir(unidade, habilidade, origem)
		Habilidade.Forma.MAIS_FERIDO:
			var atingidos := alvos(unidade, habilidade, true)
			for alvo in atingidos:
				_visuais.area(Vector2(alvo.position.x, alvo.position.y + Y_DA_AREA), 50.0, habilidade.cor)
			_aplicar(atingidos, habilidade, origem)
	if _cura(habilidade):
		origem.usou_cura()
	if habilidade.deslocamento != 0.0 and habilidade.forma != Habilidade.Forma.INVESTIDA:
		unidade.deslizar(unidade.direcao * _px(habilidade.deslocamento))
	return true


# Avança até encostar no primeiro inimigo, medido antes do empurrão: quem usa
# nunca passa dele. Se o alvo sumiu durante a conjuração, avança tudo.
func _investir(unidade: Node2D, habilidade: Resource, origem: Reference) -> void:
	var distancia := _px(habilidade.deslocamento)
	var atingidos := alvos(unidade, habilidade, true)
	for alvo in atingidos:
		distancia = clamp(unidade.distancia_ate(alvo), 0.0, distancia)
		_visuais.area(Vector2(alvo.position.x, alvo.position.y + Y_DA_AREA), 50.0, habilidade.cor)
	_aplicar(atingidos, habilidade, origem)
	unidade.deslizar(unidade.direcao * distancia)


func _usar_area(unidade: Node2D, habilidade: Resource, origem: Reference) -> void:
	var centro := Vector2(_centro(unidade, habilidade), unidade.position.y + Y_DA_AREA)
	_atingir_area(origem, habilidade, centro)
	for i in range(1, habilidade.ondas):
		_ondas.append({"restante": i * habilidade.intervalo_ondas, "origem": origem, "habilidade": habilidade, "centro": centro})


func _atingir_area(origem: Reference, habilidade: Resource, centro: Vector2) -> void:
	var raio := _px(habilidade.raio)
	_visuais.area(centro, raio, habilidade.cor)
	_aplicar(_registro.combatentes_na_area(_lado_dos_alvos(origem.lado, habilidade), centro.x, raio, true), habilidade, origem)


func _aplicar(atingidos: Array, habilidade: Resource, origem: Reference) -> void:
	if habilidade.alvo == Habilidade.Alvo.INIMIGOS:
		origem.atingiu_em_area(_registro.so_unidades(atingidos))
	for alvo in atingidos:
		for efeito in habilidade.efeitos:
			alvo.aplicar_efeito(efeito, origem)


func _avisar(aconteceu: bool, tipo: String, unidade: Node2D) -> bool:
	if aconteceu and tipo != "":
		_registro.emit_signal("acontecimento", tipo, unidade.position.x)
	return aconteceu


# --- alvos ---

# Quem seria atingido agora. A IA usa a mesma conta para decidir.
func alvos(unidade: Node2D, habilidade: Resource, com_fortaleza := false) -> Array:
	var lado := _lado_dos_alvos(unidade.lado, habilidade)
	var x: float = unidade.position.x
	match habilidade.forma:
		Habilidade.Forma.PROPRIO:
			return []
		Habilidade.Forma.MAIS_FERIDO:
			return _mais_ferido(lado, x, _px(habilidade.alcance))
		Habilidade.Forma.INVESTIDA:
			return _primeiro_no_caminho(unidade, _a_frente(lado, x, unidade.direcao, _px(habilidade.alcance), com_fortaleza))
		Habilidade.Forma.PROJETIL:
			var no_caminho := _a_frente(lado, x, unidade.direcao, _px(habilidade.alcance), com_fortaleza)
			if habilidade.projetil.atravessa or no_caminho.empty():
				return no_caminho
			var primeiro := _mais_proximo(no_caminho, x)
			if habilidade.raio <= 0.0:
				return [primeiro]
			return _registro.combatentes_na_area(lado, primeiro.position.x - unidade.direcao * primeiro.meia_largura, _px(habilidade.raio), com_fortaleza)
	if habilidade.forma == Habilidade.Forma.A_DISTANCIA and _alvo_da_mira(unidade, habilidade, com_fortaleza) == null:
		return []
	return _registro.combatentes_na_area(lado, _centro(unidade, habilidade), _px(habilidade.raio), com_fortaleza)


# Verdadeiro se usar agora faria efeito em alguém.
func tem_alvo(unidade: Node2D, habilidade: Resource) -> bool:
	for alvo in alvos(unidade, habilidade, true):
		if not _cura(habilidade) or alvo.vida < alvo.vida_maxima:
			return true
	return false


func _px(alcances: float) -> float:
	return alcances * REGRAS.pixels_por_alcance


func _lado_dos_alvos(lado: int, habilidade: Resource) -> int:
	return lado if habilidade.alvo == Habilidade.Alvo.ALIADOS else 1 - lado


func _cura(habilidade: Resource) -> bool:
	for efeito in habilidade.efeitos:
		if efeito.tipo == Efeito.Tipo.CURA:
			return true
	return false


# A área cai no inimigo mais próximo à frente, sem passar do alcance.
func _centro(unidade: Node2D, habilidade: Resource) -> float:
	if habilidade.forma != Habilidade.Forma.A_DISTANCIA:
		return unidade.position.x
	var distancia := _px(habilidade.alcance)
	var alvo := _alvo_da_mira(unidade, habilidade, true)
	if alvo != null:
		distancia = min(distancia, abs(alvo.position.x - unidade.position.x))
	return unidade.position.x + unidade.direcao * distancia


func _alvo_da_mira(unidade: Node2D, habilidade: Resource, com_fortaleza: bool) -> Node2D:
	var a_frente := _a_frente(1 - unidade.lado, unidade.position.x, unidade.direcao, _px(habilidade.alcance), com_fortaleza)
	return _mais_proximo(a_frente, unidade.position.x)


func _a_frente(lado: int, x: float, direcao: float, distancia: float, com_fortaleza: bool) -> Array:
	return _registro.combatentes_na_area(lado, x + direcao * distancia / 2.0, distancia / 2.0, com_fortaleza)


# Unidades vêm antes da fortaleza, que só é mirada quando está sozinha.
func _mais_proximo(lista: Array, x: float) -> Node2D:
	var melhor: Node2D = null
	for combatente in lista:
		if melhor == null or (combatente != _registro.fortalezas[combatente.lado] \
				and abs(combatente.position.x - x) < abs(melhor.position.x - x)):
			melhor = combatente
	return melhor


# O primeiro em que o corpo encosta. Quem já ficou para trás não conta.
func _primeiro_no_caminho(unidade: Node2D, lista: Array) -> Array:
	var melhor: Node2D = null
	for combatente in lista:
		if (combatente.position.x - unidade.position.x) * unidade.direcao >= 0.0 \
				and (melhor == null or unidade.distancia_ate(combatente) < unidade.distancia_ate(melhor)):
			melhor = combatente
	return [melhor] if melhor != null else []


func _mais_ferido(lado: int, x: float, distancia: float) -> Array:
	var melhor: Node2D = null
	for aliado in _registro.combatentes_na_area(lado, x, distancia):
		if melhor == null or aliado.vida / aliado.vida_maxima < melhor.vida / melhor.vida_maxima:
			melhor = aliado
	return [melhor] if melhor != null else []
