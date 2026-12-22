extends "res://scripts/batalha/combatente.gd"
# Unidade móvel: herói, soldado ou inimigo. Executa movimento, ataque e
# animação. Quem decide o que fazer é o controle (IA ou jogador).

enum Estado { PARADO, ANDANDO, ATACANDO, MORTO }

const BarraVida := preload("res://scripts/batalha/barra_vida.gd")
const DURACAO_ANIMACAO_ATAQUE := 0.4
const DURACAO_MORTE := 0.7
const TOLERANCIA_GOLPE := 24.0 # o alvo ainda é atingido se recuar só um pouco
const VELOCIDADE_TROCA_FILEIRA := 120.0
const FILEIRA_HEROI := -1

var dados: Resource
var controle: Reference
var registro: Reference
var estado: int = Estado.PARADO
var direcao := 1.0
var fileira := 0
var y_destino := 0.0
var limite_esquerdo := 0.0
var limite_direito := 0.0

var _recarga := 0.0
var _tempo_estado := 0.0
var _golpe_pendente := false
var _alvo_golpe: Node2D
var _barra: Node2D


func configurar(novos_dados: Resource, novo_lado: int, novo_registro: Reference, novo_controle: Reference) -> void:
	dados = novos_dados
	lado = novo_lado
	registro = novo_registro
	controle = novo_controle
	direcao = 1.0 if lado == JOGADOR else -1.0
	meia_largura = dados.meia_largura
	definir_vida(dados.vida_maxima)
	texture = dados.textura
	hframes = 8
	vframes = 8
	scale = Vector2(dados.escala, dados.escala)
	_barra = Node2D.new()
	_barra.set_script(BarraVida)
	_barra.configurar(texture, 44.0, 6.0, lado)
	_barra.position = Vector2(0, -60)
	add_child(_barra)
	connect("vida_alterada", _barra, "definir")
	_animar()


# Um passo da simulação. É chamado pela batalha, nunca pelo próprio nó.
func avancar(delta: float) -> void:
	_tempo_estado += delta
	_recarga = max(0.0, _recarga - delta)
	position.y = move_toward(position.y, y_destino, VELOCIDADE_TROCA_FILEIRA * delta)
	if estado == Estado.ATACANDO:
		if _golpe_pendente and _tempo_estado >= dados.tempo_golpe:
			_golpe_pendente = false
			_aplicar_golpe()
		if _tempo_estado >= DURACAO_ANIMACAO_ATAQUE:
			_mudar_estado(Estado.PARADO)
	if estado != Estado.ATACANDO:
		controle.decidir(self, delta)
	_animar()


func mover(nova_direcao: float, delta: float) -> void:
	if estado == Estado.ATACANDO or not vivo:
		return
	virar(nova_direcao)
	position.x = clamp(position.x + direcao * dados.velocidade * delta, limite_esquerdo, limite_direito)
	_mudar_estado(Estado.ANDANDO)


func parar() -> void:
	if estado == Estado.ANDANDO:
		_mudar_estado(Estado.PARADO)


func virar(nova_direcao: float) -> void:
	direcao = 1.0 if nova_direcao > 0.0 else -1.0
	flip_h = direcao < 0.0


func distancia_ate(alvo: Node2D) -> float:
	return abs(alvo.position.x - position.x) - meia_largura - alvo.meia_largura


func alcanca(alvo: Node2D) -> bool:
	return distancia_ate(alvo) <= dados.alcance + alvo.folga_cerco


# alvo nulo é um golpe no vazio, possível só para o herói.
func atacar(alvo: Node2D) -> bool:
	if not vivo or estado == Estado.ATACANDO or _recarga > 0.0:
		return false
	if alvo != null and alvo.position.x != position.x:
		virar(alvo.position.x - position.x)
	_recarga = dados.intervalo_ataque
	_alvo_golpe = alvo
	_golpe_pendente = true
	_mudar_estado(Estado.ATACANDO)
	return true


func _aplicar_golpe() -> void:
	var alvo := _alvo_golpe
	_alvo_golpe = null
	if is_instance_valid(alvo) and alvo.vivo and distancia_ate(alvo) <= dados.alcance + alvo.folga_cerco + TOLERANCIA_GOLPE:
		alvo.receber_dano(dados.dano, lado)


func _ao_morrer() -> void:
	_golpe_pendente = false
	_alvo_golpe = null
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
