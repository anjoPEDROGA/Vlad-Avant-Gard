extends Node2D
# Diretor da batalha: monta o campo, avança a simulação e decide o fim.
# Recebe um PedidoDeBatalha e devolve um ResultadoDaBatalha por sinal.
# Não conhece telas nem HUD. Para reiniciar, crie outra instância da cena.

signal encerrada(resultado)
signal chefe_entrou(unidade)
signal elite_visto(dados) # só o primeiro de cada característica

enum Estado { AGUARDANDO, EM_ANDAMENTO, VITORIA, DERROTA }
enum RespostaHabilidade { OK, ENCERRADA, INDISPONIVEL, HEROI_MORTO, RECARGA, SEM_MANA, SEM_CARGA, SEM_ALVO, BLOQUEADA }

const Resultado := preload("res://scripts/modelos/resultado_da_batalha.gd")
const Registro := preload("res://scripts/batalha/registro_combatentes.gd")
const Economia := preload("res://scripts/batalha/economia.gd")
const Recrutamento := preload("res://scripts/batalha/recrutamento.gd")
const Comandante := preload("res://scripts/batalha/comandante_inimigo.gd")
const Habilidades := preload("res://scripts/batalha/habilidades.gd")
const REGRAS := preload("res://dados/regras.tres")
const Combatente := preload("res://scripts/batalha/combatente.gd")
const Pocoes := preload("res://scripts/batalha/pocoes.gd")
const Executor := preload("res://scripts/batalha/executor.gd")
const Fortaleza := preload("res://scripts/batalha/fortaleza.gd")
const Unidade := preload("res://scripts/batalha/unidade.gd")
const ControleIA := preload("res://scripts/batalha/controle_ia.gd")
const ControleCurandeiro := preload("res://scripts/batalha/controle_curandeiro.gd")
const ControleChefe := preload("res://scripts/batalha/controle_chefe.gd")
const EntradaDoChefe := preload("res://scripts/batalha/entrada_do_chefe.gd")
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
var comandante: Reference
var pocoes: Reference
var executor: Reference
var heroi: Node2D
var entrada_do_chefe: Reference
var chefe: Node2D # nulo até entrar em campo
var resultado: Reference

var _tempo := 0.0
var _tudo_liberado := false
var _criadas := 0
var _abates := 0
var _elites_vistos := []
var _caidas := [] # unidades mortas, ainda na animação de morte

onready var _unidades := $Unidades
onready var projeteis := $Projeteis
onready var _visuais := $Visuais
onready var _camera := $Camera


func iniciar(pedido: Reference) -> void:
	estagio = pedido.estagio
	registro = Registro.new()
	economia = Economia.new()
	economia.renda = REGRAS.ouro_por_segundo
	_tudo_liberado = pedido.tudo_liberado
	recrutamento = Recrutamento.new(estagio, economia, registro, pedido.tropas, pedido.aliados)
	recrutamento.connect("tropa_recrutada", self, "_criar_com_ia", [Combatente.JOGADOR])
	recrutamento.connect("heroi_recrutado", self, "_criar_heroi_aliado")
	pocoes = Pocoes.new(estagio.pocoes, economia)
	_visuais.configurar(ATLAS)
	$Ceu/Imagem.modulate = estagio.cor_ceu
	$Fundo/Morros/Imagem.modulate = estagio.cor_morros
	$Fundo/Chao/Imagem.modulate = estagio.cor_chao
	projeteis.configurar(estagio.limite_projeteis, ATLAS, registro, _visuais, estagio.largura_campo)
	executor = Executor.new(registro, projeteis, _visuais)
	comandante = Comandante.new(estagio.inimigos, estagio.renda_inimiga(), estagio.elites_prontos(), estagio.elite_a_cada)
	comandante.connect("inimigo_pedido", self, "_criar_com_ia", [Combatente.INIMIGO])
	_criar_fortaleza(Combatente.JOGADOR, MARGEM_FORTALEZA, estagio.vida_da_fortaleza(false))
	_criar_fortaleza(Combatente.INIMIGO, estagio.largura_campo - MARGEM_FORTALEZA, estagio.vida_da_fortaleza(true))
	entrada_do_chefe = EntradaDoChefe.new(estagio.chefe, registro.fortalezas[Combatente.INIMIGO], REGRAS.chefe_entra_com)
	_criar_heroi(pedido.protagonista)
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
		economia.avancar(delta)
		comandante.avancar(delta, _vagas_inimigas(), REGRAS.renda_com_chefe if entrada_do_chefe.em_luta() else 1.0)
		recrutamento.avancar(delta)
		pocoes.avancar(delta)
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
		if estado == Estado.EM_ANDAMENTO:
			executor.avancar(delta)
		if estado == Estado.EM_ANDAMENTO and entrada_do_chefe.entrar(estagio.limite_unidades - registro.total()):
			_criar_chefe()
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
	match heroi.habilidades.situacao(indice, heroi.mana_reservada()):
		Habilidades.Situacao.INEXISTENTE:
			return RespostaHabilidade.INDISPONIVEL
		Habilidades.Situacao.BLOQUEADA:
			return RespostaHabilidade.BLOQUEADA
		Habilidades.Situacao.RECARGA:
			return RespostaHabilidade.RECARGA
		Habilidades.Situacao.SEM_MANA:
			return RespostaHabilidade.SEM_MANA
		Habilidades.Situacao.SEM_CARGA:
			return RespostaHabilidade.SEM_CARGA
	var habilidade: Resource = heroi.habilidades.lista[indice]
	if habilidade.exige_alvo and not executor.tem_alvo(heroi, habilidade):
		return RespostaHabilidade.SEM_ALVO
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
	heroi = _criar_unidade(classe, Combatente.JOGADOR, ControleHeroi.new(), Unidade.FILEIRA_HEROI, classe.nivel)
	heroi.habilidades.tudo_liberado = _tudo_liberado
	heroi.velocidade = classe.movimento_protagonista * REGRAS.pixels_por_movimento
	heroi.position.x += 60.0
	heroi.destacar(COR_DO_JOGADOR)


func _criar_heroi_aliado(classe: Resource) -> void:
	_criar_com_ia(classe, Combatente.JOGADOR, classe.nivel).habilidades.tudo_liberado = _tudo_liberado


# Heróis usam o próprio nível. Tropas dos dois lados usam o nível do estágio; a escala é só dos inimigos.
func _criar_com_ia(dados: Resource, lado: int, nivel: int = estagio.nivel()) -> Node2D:
	if dados.caracteristica != dados.Caracteristica.NENHUMA and not dados.caracteristica in _elites_vistos:
		_elites_vistos.append(dados.caracteristica)
		emit_signal("elite_visto", dados)
	return _por_em_campo(dados, lado, nivel, ControleCurandeiro if dados.curandeiro else ControleIA)


func _criar_chefe() -> void:
	chefe = _por_em_campo(estagio.chefe, Combatente.INIMIGO, estagio.nivel(), ControleChefe)
	registro.emit_signal("acontecimento", "chefe", heroi.position.x) # soa inteiro onde quer que a câmera esteja
	emit_signal("chefe_entrou", chefe)


func _por_em_campo(dados: Resource, lado: int, nivel: int, controle: Script) -> Node2D:
	# Oito instantes diferentes de decisão, espalhados dentro do intervalo.
	var atraso := (_criadas % 8) / 8.0 * ControleIA.INTERVALO_DECISAO
	var x: float = _x_de_entrada(lado, dados.meia_largura)
	var fileira: int = registro.fileira_mais_livre(lado, x)
	var unidade := _criar_unidade(dados, lado, controle.new(atraso), fileira, nivel)
	unidade.position.x -= unidade.direcao * fileira * RECUO_POR_FILEIRA
	return unidade


func _x_de_entrada(lado: int, meia_largura: float) -> float:
	var fortaleza: Node2D = registro.fortalezas[lado]
	var sentido := 1.0 if lado == Combatente.JOGADOR else -1.0
	return fortaleza.position.x + sentido * (fortaleza.meia_largura + meia_largura)


func _criar_unidade(dados: Resource, lado: int, controle: Reference, fileira: int, nivel: int) -> Node2D:
	var unidade := Sprite.new()
	unidade.set_script(Unidade)
	unidade.configurar(dados, lado, nivel, estagio.escala() if lado == Combatente.INIMIGO else 1.0, registro, controle, executor)
	if lado == Combatente.INIMIGO:
		unidade.ataque *= estagio.dificuldade_ataque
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


# O máximo próprio dos inimigos existe para que eles nunca ocupem todas as
# vagas do jogador.
func _vagas_inimigas() -> int:
	if entrada_do_chefe.etapa == EntradaDoChefe.Etapa.CHAMADO:
		return 0 # a próxima vaga é do chefe
	return int(min(estagio.maximo_inimigos - registro.unidades[Combatente.INIMIGO].size(), estagio.limite_unidades - registro.total()))


func _ao_ferir_fortaleza(_vida: float, _vida_maxima: float, x: float) -> void:
	registro.emit_signal("acontecimento", "fortaleza", x)


func _ao_morrer_unidade(unidade: Node2D) -> void:
	registro.emit_signal("acontecimento", "morte", unidade.position.x)
	registro.remover(unidade)
	_caidas.append(unidade)
	if unidade.lado == Combatente.INIMIGO:
		_abates += 1
		economia.ganhar(REGRAS.ouro_do_abate(unidade.dados), "abate")
		if unidade == chefe:
			entrada_do_chefe.morreu()
	elif unidade == heroi:
		if estagio.morte_do_heroi_derrota:
			_encerrar(false, Resultado.HEROI_MORTO)
	else:
		recrutamento.heroi_morreu(unidade.dados)
	if unidade.dados.explosao > 0.0 and estado == Estado.EM_ANDAMENTO:
		executor.explodir(unidade)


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
	executor.limpar()
	resultado = Resultado.new()
	resultado.vitoria = vitoria
	resultado.motivo = motivo
	resultado.duracao = _tempo
	resultado.inimigos_eliminados = _abates
	resultado.chefe_vencido = entrada_do_chefe.etapa == EntradaDoChefe.Etapa.VENCIDO
	resultado.pocoes_usadas = pocoes.usadas.duplicate()
	for classe in recrutamento.comprados:
		if classe.heroi != null:
			resultado.aliados_comprados.append(classe.heroi.id)
	for i in heroi.habilidades.lista.size():
		if heroi.habilidades.lista[i].ultimate:
			resultado.ultimates_usadas += heroi.habilidades.usos[i]
	emit_signal("encerrada", resultado)
