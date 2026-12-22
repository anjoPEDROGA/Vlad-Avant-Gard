extends "res://scripts/batalha/combatente.gd"
# Unidade móvel: herói, tropa, inimigo ou chefe. Executa movimento, ataque,
# habilidades e animação. Quem decide o que fazer é o controle (IA ou jogador).

enum Estado { PARADO, ANDANDO, ATACANDO, MORTO }

const EfeitosAtivos := preload("res://scripts/batalha/efeitos_ativos.gd")
const Habilidades := preload("res://scripts/batalha/habilidades.gd")
const BarraVida := preload("res://scripts/batalha/barra_vida.gd")
const DURACAO_ANIMACAO_ATAQUE := 0.4
const DURACAO_MORTE := 0.7
const TOLERANCIA_GOLPE := 24.0 # o alvo ainda é atingido se recuar só um pouco
const VELOCIDADE_TROCA_FILEIRA := 120.0
const FILEIRA_HEROI := -1
const LINHAS_DO_ATLAS := 28
const MAIOR_ESCALA_COMUM := 1.2 # acima dela, os pés descem para a mesma linha dos outros
const PES := 60.0 # do centro da célula do atlas
const INTERVALO_DA_AURA := 0.5
const COR_LENTIDAO := Color(0.6, 0.75, 1.3)
const COR_PROTEGIDA := Color(1.3, 1.05, 0.7)
const COR_FORTALECIDA := Color(1.3, 0.85, 1.25)
const COR_PROVOCADA := Color(1.35, 0.7, 0.65)
const VELOCIDADE_DO_SALTO := 900.0
const REGRAS := preload("res://dados/regras.tres")
const Origem := preload("res://scripts/batalha/origem.gd")
const Dados := preload("res://scripts/modelos/dados_unidade.gd")
# Estes só vêm do adversário; os outros, do próprio lado.
const HOSTIS := [Efeito.Tipo.DANO, Efeito.Tipo.LENTIDAO, Efeito.Tipo.PROVOCACAO, Efeito.Tipo.EMPURRAO]

var dados: Resource
var controle: Reference
var registro: Reference
var executor: Reference
var efeitos: Reference
var habilidades: Reference
# Atributos desta unidade, já com nível, escala do estágio e em pixels.
var ataque := 0.0
var k := 100.0
var alcance := 0.0
var deteccao := 0.0
var distancia_segura := 0.0
var velocidade := 0.0
var intervalo_ataque := 1.0
var estado: int = Estado.PARADO
var direcao := 1.0
var fileira := 0
var y_destino := 0.0
var limite_esquerdo := 0.0
var limite_direito := 0.0
var idade := 0.0 # segundos em campo

var _recarga := 0.0
var _salto := 0.0 # pixels que faltam deslizar, com sinal
var _tempo_estado := 0.0
var _golpe_pendente := false
var _alvo_golpe: Node2D
var _habilidade_em_uso: Resource
var _habilidades_pedidas := []
var _barra: Node2D
var _tempo_aura := 0.0


# `escala` é a do estágio: multiplica vida e ATK, nunca a DEF.
func configurar(novos_dados: Resource, novo_lado: int, nivel: int, escala: float, novo_registro: Reference, novo_controle: Reference, novo_executor: Reference) -> void:
	dados = novos_dados
	lado = novo_lado
	registro = novo_registro
	controle = novo_controle
	executor = novo_executor
	efeitos = EfeitosAtivos.new()
	efeitos.connect("alterados", self, "_ao_alterar_efeitos")
	habilidades = Habilidades.new(dados, nivel)
	direcao = 1.0 if lado == JOGADOR else -1.0
	meia_largura = dados.meia_largura
	definir_vida(dados.vida_no_nivel(nivel) * escala)
	ataque = dados.ataque_no_nivel(nivel) * escala
	defesa = REGRAS.defesa(dados.defesa, nivel)
	k = REGRAS.k(nivel)
	alcance = dados.alcance * REGRAS.pixels_por_alcance
	deteccao = dados.deteccao * REGRAS.pixels_por_alcance
	distancia_segura = dados.distancia_segura * REGRAS.pixels_por_alcance
	velocidade = dados.movimento * REGRAS.pixels_por_movimento
	intervalo_ataque = 1.0 / dados.ataques_por_segundo
	texture = dados.textura
	hframes = 8
	vframes = LINHAS_DO_ATLAS
	scale = Vector2(dados.escala, dados.escala)
	_barra = Node2D.new()
	_barra.set_script(BarraVida)
	_barra.configurar(texture, 44.0, 6.0, lado)
	if dados.escala > MAIOR_ESCALA_COMUM:
		offset.y = PES / dados.escala - PES
	_barra.position = Vector2(0, -60 + offset.y)
	_barra.marcar_elite(dados.caracteristica)
	add_child(_barra)
	connect("vida_alterada", _barra, "definir")
	_animar()


# Um passo da simulação. É chamado pela batalha, nunca pelo próprio nó.
func avancar(delta: float) -> void:
	idade += delta
	_tempo_estado += delta
	_recarga = max(0.0, _recarga - delta)
	efeitos.avancar(delta)
	habilidades.avancar(delta)
	if dados.aura != null:
		_avancar_aura(delta)
	position.y = move_toward(position.y, y_destino, VELOCIDADE_TROCA_FILEIRA * delta)
	if estado == Estado.ATACANDO:
		if _golpe_pendente and _tempo_estado >= _tempo_do_golpe():
			_golpe_pendente = not _aplicar_golpe()
		_avancar_salto(delta)
		if _tempo_estado >= DURACAO_ANIMACAO_ATAQUE and not _golpe_pendente and _salto == 0.0:
			_mudar_estado(Estado.PARADO)
	if estado != Estado.ATACANDO and not _habilidades_pedidas.empty():
		usar_habilidade(_habilidades_pedidas.pop_front())
	if estado != Estado.ATACANDO:
		controle.decidir(self, delta)
	_animar()


func mover(nova_direcao: float, delta: float) -> void:
	if estado == Estado.ATACANDO or not vivo:
		return
	virar(nova_direcao)
	position.x = clamp(position.x + direcao * velocidade * (1.0 - efeitos.lentidao) * delta, limite_esquerdo, limite_direito)
	_mudar_estado(Estado.ANDANDO)


# Avanço ou salto de uma habilidade: rápido, sem virar o corpo.
func deslizar(distancia: float) -> void:
	_salto = distancia


func _avancar_aura(delta: float) -> void:
	_tempo_aura -= delta
	if _tempo_aura <= 0.0:
		_tempo_aura = INTERVALO_DA_AURA
		executor.irradiar(self)


# Anda sem virar nem respeitar a velocidade comum. Devolve o trecho percorrido.
func arrancar(sentido: float, distancia: float) -> float:
	var antes := position.x
	position.x = clamp(position.x + sentido * distancia, limite_esquerdo, limite_direito)
	_mudar_estado(Estado.ANDANDO)
	return abs(position.x - antes)


func alertar(sim: bool) -> void:
	_barra.alertar(sim)


func _avancar_salto(delta: float) -> void:
	if _salto != 0.0:
		var passo: float = sign(_salto) * min(abs(_salto), VELOCIDADE_DO_SALTO * delta)
		position.x = clamp(position.x + passo, limite_esquerdo, limite_direito)
		_salto -= passo


func parar() -> void:
	if estado == Estado.ANDANDO:
		_mudar_estado(Estado.PARADO)


func virar(nova_direcao: float) -> void:
	direcao = 1.0 if nova_direcao > 0.0 else -1.0
	flip_h = direcao < 0.0


# Move só o desenho, em pixels de tela. A simulação usa `position`.
func desviar_desenho(x: float) -> void:
	x = round(x / scale.x)
	if offset.x != x:
		offset.x = x
		_barra.position.x = x


func distancia_ate(alvo: Node2D) -> float:
	return abs(alvo.position.x - position.x) - meia_largura - alvo.meia_largura


func alcanca(alvo: Node2D) -> bool:
	return distancia_ate(alvo) <= alcance + alvo.folga_cerco


# alvo nulo é um golpe no vazio, possível só para o herói.
func atacar(alvo: Node2D) -> bool:
	if not vivo or estado == Estado.ATACANDO or _recarga > 0.0:
		return false
	if alvo != null and alvo.position.x != position.x:
		virar(alvo.position.x - position.x)
	_recarga = intervalo_ataque
	_alvo_golpe = alvo
	_golpe_pendente = true
	_mudar_estado(Estado.ATACANDO)
	return true


# Guarda os pedidos do jogador, em ordem, até o ataque atual terminar.
func pedir_habilidade(indice: int) -> void:
	if not indice in _habilidades_pedidas:
		_habilidades_pedidas.append(indice)


# Mana dos pedidos que ainda esperam a vez.
func mana_reservada() -> float:
	var total := 0.0
	for indice in _habilidades_pedidas:
		total += habilidades.lista[indice].mana
	return total


func usar_habilidade(indice: int) -> bool:
	if not vivo or estado == Estado.ATACANDO or not habilidades.pronta(indice):
		return false
	habilidades.gastar(indice)
	_habilidade_em_uso = habilidades.lista[indice]
	_golpe_pendente = true
	_mudar_estado(Estado.ATACANDO)
	return true


func origem(da_ultimate := false) -> Reference:
	return Origem.new(self, da_ultimate)


func ataque_atual() -> float:
	return ataque * (1.0 + efeitos.bonus_ataque)


func defesa_atual() -> float:
	return defesa * (1.0 + efeitos.bonus_defesa)


func _tempo_do_golpe() -> float:
	return _habilidade_em_uso.tempo_conjuracao if _habilidade_em_uso != null else dados.tempo_golpe


# Falso quando precisa tentar de novo no próximo passo, por falta de projétil.
func _aplicar_golpe() -> bool:
	if _habilidade_em_uso != null:
		if not executor.usar(self, _habilidade_em_uso):
			return false
		_habilidade_em_uso = null
		return true
	var alvo: Node2D = _alvo_golpe if is_instance_valid(_alvo_golpe) else null
	if dados.curandeiro:
		_alvo_golpe = null
		if alvo != null and distancia_ate(alvo) <= alcance + TOLERANCIA_GOLPE:
			executor.curar_aliado(self, alvo)
		return true
	if dados.projetil != null:
		return executor.atirar(self, alvo)
	_alvo_golpe = null
	if alvo != null and alvo.vivo and distancia_ate(alvo) <= alcance + alvo.folga_cerco + TOLERANCIA_GOLPE:
		if alvo.receber_golpe(origem(), 1.0):
			registro.emit_signal("acontecimento", "golpe", alvo.position.x)
	return true


# Devolve quanto foi curado. Não revive nem passa do máximo.
func curar(quantia: float) -> float:
	if not vivo or quantia <= 0.0:
		return 0.0
	var antes := vida
	vida = min(vida_maxima, vida + quantia)
	if vida != antes:
		emit_signal("vida_alterada", vida, vida_maxima)
	return vida - antes


func receber_golpe(origem: Reference, multiplicador: float) -> bool:
	if not .receber_golpe(origem, multiplicador):
		return false
	if vivo:
		habilidades.marcar_combate()
		habilidades.carregar_por(Dados.Carga.GOLPE_RECEBIDO)
	return true


func aplicar_efeito(efeito: Resource, origem: Reference) -> bool:
	if not vivo or (efeito.tipo in HOSTIS) == (origem.lado == lado):
		return false
	var valor: float = efeito.valor
	var duracao: float = efeito.duracao
	match efeito.tipo:
		Efeito.Tipo.DANO:
			return receber_golpe(origem, valor)
		Efeito.Tipo.CURA:
			return curar(origem.ataque * valor) > 0.0
		Efeito.Tipo.CURA_DO_MAXIMO:
			return curar(vida_maxima * valor) > 0.0
		Efeito.Tipo.MANA:
			return habilidades.recuperar_mana(valor)
		Efeito.Tipo.EMPURRAO:
			return _ser_empurrado(origem.direcao * valor * REGRAS.pixels_por_alcance)
		Efeito.Tipo.ESCUDO:
			valor *= origem.ataque
		Efeito.Tipo.LENTIDAO:
			valor *= 1.0 - dados.resistencia_a_controle
		Efeito.Tipo.PROVOCACAO:
			if not origem.autor_vivo():
				return false
			duracao *= 1.0 - dados.resistencia_a_controle
	efeitos.aplicar(efeito, valor, duracao, origem.autor)
	return true


func _ser_empurrado(distancia: float) -> bool:
	if dados.imune_a_empurrao:
		return false
	position.x = clamp(position.x + distancia, limite_esquerdo, limite_direito)
	return true


func _absorver(quantia: float) -> float:
	return efeitos.absorver(quantia)


func destacar(cor: Color) -> void:
	_barra.destacar(cor)


func _ao_alterar_efeitos() -> void:
	_barra.definir_escudo(efeitos.escudo / vida_maxima)
	if efeitos.lentidao > 0.0:
		self_modulate = COR_LENTIDAO
	elif efeitos.provocador != null:
		self_modulate = COR_PROVOCADA
	elif efeitos.bonus_ataque > 0.0:
		self_modulate = COR_FORTALECIDA
	elif efeitos.protecao > 0.0 or efeitos.bonus_defesa > 0.0:
		self_modulate = COR_PROTEGIDA
	else:
		self_modulate = Color.white


func _ao_morrer() -> void:
	_golpe_pendente = false
	_salto = 0.0
	_alvo_golpe = null
	_habilidade_em_uso = null
	_habilidades_pedidas.clear()
	efeitos.limpar()
	_barra.visible = false
	_mudar_estado(Estado.MORTO)
	_animar()


# Só a animação de quem já morreu. Devolve verdadeiro quando ela termina.
func avancar_morte(delta: float) -> bool:
	_tempo_estado += delta
	_animar()
	modulate.a = clamp(2.0 - 2.0 * _tempo_estado / DURACAO_MORTE, 0.0, 1.0)
	return _tempo_estado >= DURACAO_MORTE


func _mudar_estado(novo: int) -> void:
	if estado != novo:
		estado = novo
		_tempo_estado = 0.0


# Cada tipo usa duas linhas do atlas: 8 quadros de caminhada; depois
# 4 de ataque, 2 parado e 2 de morte.
func _animar() -> void:
	var quadro := 0
	match estado:
		Estado.ANDANDO:
			quadro = int(_tempo_estado * 10.0) % 8
		Estado.ATACANDO:
			quadro = 8 + int(min(3.0, _tempo_estado / DURACAO_ANIMACAO_ATAQUE * 4.0))
		Estado.PARADO:
			quadro = 12 + int(_tempo_estado * 2.0) % 2
		Estado.MORTO:
			quadro = 14 + int(min(1.0, _tempo_estado / DURACAO_MORTE * 4.0))
	quadro += dados.linha_atlas * 8
	if frame != quadro:
		frame = quadro
