extends Node2D
# Diretor da batalha: monta o campo, avança a simulação e decide o fim.
# Recebe um PedidoDeBatalha e devolve um ResultadoDaBatalha por sinal.
# Não conhece telas nem HUD. Para reiniciar, crie outra instância da cena.

signal encerrada(resultado)

enum Estado { AGUARDANDO, EM_ANDAMENTO, VITORIA, DERROTA }
enum RespostaHabilidade { OK, ENCERRADA, INDISPONIVEL, HEROI_MORTO, RECARGA }

const Resultado := preload("res://scripts/modelos/resultado_da_batalha.gd")
const Registro := preload("res://scripts/batalha/registro_combatentes.gd")
const Economia := preload("res://scripts/batalha/economia.gd")
const Recrutamento := preload("res://scripts/batalha/recrutamento.gd")
const Gerador := preload("res://scripts/batalha/gerador_inimigos.gd")
const Combatente := preload("res://scripts/batalha/combatente.gd")
const Pocoes := preload("res://scripts/batalha/pocoes.gd")
const Executor := preload("res://scripts/batalha/executor.gd")
const Fortaleza := preload("res://scripts/batalha/fortaleza.gd")
const Unidade := preload("res://scripts/batalha/unidade.gd")
const ControleIA := preload("res://scripts/batalha/controle_ia.gd")
const ControleHeroi := preload("res://scripts/batalha/controle_heroi.gd")
const ATLAS := preload("res://imagens/personagens/atlas_provisorio.png")

const COR_DO_JOGADOR := Color(0.35, 0.6, 1.0)
const DELTA_MAXIMO := 0.1 # evita saltos se o computador engasgar
const MARGEM_FORTALEZA := 150.0
const LARGURA_DA_TELA := 1366.0
const Y_FORTALEZA := 470.0
const Y_PRIMEIRA_FILEIRA := 446.0
const ESPACO_FILEIRAS := 32.0
const Y_HEROI := 638.0
# Perto das fortalezas, cada fileira é desenhada um pouco mais à frente que a de
# trás, para os corpos não se cobrirem. É só aparência: a posição não muda.
const DESVIO_POR_FILEIRA := 36.0
const FILEIRA_SEM_DESVIO := 1.0
const DESVIO_INTEIRO_ATE := 230.0 # distância da fortaleza
const DESVIO_NENHUM_DESDE := 390.0
const RECUO_POR_FILEIRA := 12.0 # as colunas entram em diagonal, não empilhadas

var estado: int = Estado.AGUARDANDO
var estagio: Resource
var registro: Reference
var economia: Reference
var recrutamento: Reference
var gerador: Reference
var pocoes: Reference
var executor: Reference
var heroi: Node2D
var resultado: Reference

var _tempo := 0.0
var _criadas := 0
var _abates := 0
var _caidas := [] # unidades mortas, ainda na animação de morte

onready var _unidades := $Unidades
onready var projeteis := $Projeteis
onready var _visuais := $Visuais
onready var _camera := $Camera


func iniciar(pedido: Reference) -> void:
	estagio = pedido.estagio
	registro = Registro.new()
	economia = Economia.new()
	recrutamento = Recrutamento.new(estagio, economia, registro, pedido.classe)
	recrutamento.connect("soldado_recrutado", self, "_criar_com_ia", [Combatente.JOGADOR])
	recrutamento.connect("heroi_recrutado", self, "_criar_heroi_aliado")
	pocoes = Pocoes.new(pedido.pocoes, pedido.quantidades)
	_visuais.configurar(ATLAS)
	$Ceu/Imagem.modulate = estagio.cor_ceu
	$Fundo/Morros/Imagem.modulate = estagio.cor_morros
	$Fundo/Chao/Imagem.modulate = estagio.cor_chao
	projeteis.configurar(estagio.limite_projeteis, ATLAS, registro, _visuais, estagio.largura_campo)
	executor = Executor.new(registro, projeteis, _visuais)
	gerador = Gerador.new(estagio)
	gerador.connect("inimigo_pedido", self, "_ao_pedir_inimigo")
	_criar_fortaleza(Combatente.JOGADOR, MARGEM_FORTALEZA, estagio.vida_fortaleza_jogador)
	_criar_fortaleza(Combatente.INIMIGO, estagio.largura_campo - MARGEM_FORTALEZA, estagio.vida_fortaleza_inimiga)
	_criar_heroi(pedido.classe)
	economia.ganhar(estagio.ouro_inicial, "inicial")
	_camera.largura_campo = estagio.largura_campo
	_camera.heroi = heroi
	_camera.avancar(0.0)
	estado = Estado.EM_ANDAMENTO


func _process(delta: float) -> void:
	avancar(min(delta, DELTA_MAXIMO))


# Um passo da simulação. Os testes chamam direto, com delta fixo.
func avancar(delta: float) -> void:
	if estado == Estado.AGUARDANDO:
		return
	if estado == Estado.EM_ANDAMENTO:
		_tempo += delta
		gerador.avancar(delta)
		recrutamento.avancar(delta)
		for lado in registro.unidades:
			for unidade in lado.duplicate():
				if estado != Estado.EM_ANDAMENTO:
					break
				if unidade.vivo:
					unidade.y_destino = _y_da_fileira(unidade.fileira)
					unidade.z_index = unidade.fileira if unidade != heroi else registro.FILEIRAS
					unidade.avancar(delta)
					if unidade != heroi:
						unidade.desviar_desenho(_desvio(unidade.position))
		if estado == Estado.EM_ANDAMENTO:
			projeteis.avancar(delta)
	for caida in _caidas.duplicate():
		if caida.avancar_morte(delta):
			_caidas.erase(caida)
			# O nó do herói fica até o fim: HUD, poções e câmera o consultam.
			if caida == heroi:
				caida.visible = false
			else:
				caida.queue_free()
	_visuais.avancar(delta)
	_camera.avancar(delta)


func recrutar(indice := 0) -> int:
	return recrutamento.recrutar(indice)


func recrutar_heroi(indice: int) -> int:
	return recrutamento.recrutar_heroi(indice)


func usar_habilidade(indice: int) -> int:
	if estado != Estado.EM_ANDAMENTO:
		return RespostaHabilidade.ENCERRADA
	if not heroi.vivo:
		return RespostaHabilidade.HEROI_MORTO
	if not heroi.habilidades.existe(indice):
		return RespostaHabilidade.INDISPONIVEL
	if not heroi.habilidades.pronta(indice):
		return RespostaHabilidade.RECARGA
	heroi.pedir_habilidade(indice)
	return RespostaHabilidade.OK


func usar_pocao(indice: int) -> int:
	return pocoes.usar(indice, heroi)


func abandonar() -> void:
	_encerrar(false, Resultado.ABANDONADA)


func _desvio(posicao: Vector2) -> float:
	var ate_o_inimigo: float = registro.fortalezas[Combatente.INIMIGO].position.x - posicao.x
	var ate_o_jogador: float = posicao.x - registro.fortalezas[Combatente.JOGADOR].position.x
	var distancia := min(ate_o_inimigo, ate_o_jogador)
	if distancia >= DESVIO_NENHUM_DESDE:
		return 0.0
	var forca := clamp(inverse_lerp(DESVIO_NENHUM_DESDE, DESVIO_INTEIRO_ATE, distancia), 0.0, 1.0)
	var sentido := 1.0 if ate_o_inimigo < ate_o_jogador else -1.0
	return sentido * forca * DESVIO_POR_FILEIRA * ((posicao.y - Y_PRIMEIRA_FILEIRA) / ESPACO_FILEIRAS - FILEIRA_SEM_DESVIO)


func na_tela(x: float, margem := 0.0) -> bool:
	return abs(x - _camera.position.x) <= LARGURA_DA_TELA / 2.0 + margem


func _y_da_fileira(fileira: int) -> float:
	return Y_HEROI if fileira == Unidade.FILEIRA_HEROI else Y_PRIMEIRA_FILEIRA + fileira * ESPACO_FILEIRAS


func _criar_fortaleza(lado: int, x: float, vida: float) -> void:
	var fortaleza := Sprite.new()
	fortaleza.set_script(Fortaleza)
	fortaleza.configurar(lado, vida, ATLAS)
	fortaleza.position = Vector2(x, Y_FORTALEZA)
	fortaleza.connect("morreu", self, "_ao_destruir_fortaleza")
	fortaleza.connect("vida_alterada", self, "_ao_ferir_fortaleza", [x])
	$Fortalezas.add_child(fortaleza)
	registro.fortalezas[lado] = fortaleza


func _criar_heroi(classe: Resource) -> void:
	heroi = _criar_unidade(classe, Combatente.JOGADOR, ControleHeroi.new(), Unidade.FILEIRA_HEROI)
	heroi.position.x += 60.0
	heroi.destacar(COR_DO_JOGADOR)


func _criar_heroi_aliado(classe: Resource) -> void:
	var aliado := _criar_com_ia(classe, Combatente.JOGADOR)
	aliado.definir_vida(classe.vida_maxima * estagio.fator_vida_heroi_aliado)


func _criar_com_ia(dados: Resource, lado: int) -> Node2D:
	# Oito instantes diferentes de decisão, espalhados dentro do intervalo.
	var atraso := (_criadas % 8) / 8.0 * ControleIA.INTERVALO_DECISAO
	var x: float = _x_de_entrada(lado, dados.meia_largura)
	var fileira: int = registro.fileira_mais_livre(lado, x)
	var unidade := _criar_unidade(dados, lado, ControleIA.new(atraso), fileira)
	unidade.position.x -= unidade.direcao * fileira * RECUO_POR_FILEIRA
	return unidade


func _x_de_entrada(lado: int, meia_largura: float) -> float:
	var fortaleza: Node2D = registro.fortalezas[lado]
	var sentido := 1.0 if lado == Combatente.JOGADOR else -1.0
	return fortaleza.position.x + sentido * (fortaleza.meia_largura + meia_largura)


func _criar_unidade(dados: Resource, lado: int, controle: Reference, fileira: int) -> Node2D:
	var unidade := Sprite.new()
	unidade.set_script(Unidade)
	unidade.configurar(dados, lado, registro, controle, executor)
	unidade.fileira = fileira
	unidade.limite_esquerdo = MARGEM_FORTALEZA
	unidade.limite_direito = estagio.largura_campo - MARGEM_FORTALEZA
	unidade.position = Vector2(_x_de_entrada(lado, dados.meia_largura), _y_da_fileira(fileira))
	unidade.virar(unidade.direcao)
	unidade.connect("morreu", self, "_ao_morrer_unidade")
	_unidades.add_child(unidade)
	registro.adicionar(unidade)
	_criadas += 1
	return unidade


func _ao_pedir_inimigo(dados: Resource) -> void:
	# Sem vaga, o inimigo é descartado. O máximo próprio dos inimigos existe
	# para que eles nunca ocupem todas as vagas do jogador.
	if registro.unidades[Combatente.INIMIGO].size() < estagio.maximo_inimigos \
			and registro.total() < estagio.limite_unidades:
		_criar_com_ia(dados, Combatente.INIMIGO)


func _ao_ferir_fortaleza(_vida: float, _vida_maxima: float, x: float) -> void:
	registro.emit_signal("acontecimento", "fortaleza", x)


func _ao_morrer_unidade(unidade: Node2D) -> void:
	registro.emit_signal("acontecimento", "morte", unidade.position.x)
	registro.remover(unidade)
	_caidas.append(unidade)
	if unidade.lado == Combatente.INIMIGO:
		_abates += 1
		economia.ganhar(unidade.dados.recompensa, "abate")
	elif unidade == heroi:
		if estagio.morte_do_heroi_derrota:
			_encerrar(false, Resultado.HEROI_MORTO)
	else:
		recrutamento.heroi_morreu(unidade.dados)


func _ao_destruir_fortaleza(fortaleza: Node2D) -> void:
	if fortaleza.lado == Combatente.INIMIGO:
		_encerrar(true, Resultado.FORTALEZA_INIMIGA_DESTRUIDA)
	else:
		_encerrar(false, Resultado.FORTALEZA_JOGADOR_DESTRUIDA)


func _encerrar(vitoria: bool, motivo: String) -> void:
	if estado != Estado.EM_ANDAMENTO:
		return
	estado = Estado.VITORIA if vitoria else Estado.DERROTA
	recrutamento.aberto = false
	pocoes.aberto = false
	projeteis.limpar()
	resultado = Resultado.new()
	resultado.vitoria = vitoria
	resultado.motivo = motivo
	resultado.duracao = _tempo
	resultado.inimigos_eliminados = _abates
	resultado.pocoes_usadas = pocoes.usadas.duplicate()
	emit_signal("encerrada", resultado)
