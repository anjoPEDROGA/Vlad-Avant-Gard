extends Node
# Serviço global: regras da campanha sobre o perfil ativo. As telas leem daqui,
# pedem alterações daqui e não guardam cópia. Toda alteração é gravada na hora.

signal alterada
signal comprado # aprimoramento ou desconto

enum Compra { OK, SEM_MOEDAS, NO_LIMITE, BLOQUEADA, INDISPONIVEL }
enum EstadoDoEstagio { BLOQUEADO, LIBERADO, VENCIDO }

const DADOS := preload("res://dados/campanha.tres")
const Perfil := preload("res://scripts/modelos/perfil.gd")
const Pedido := preload("res://scripts/modelos/pedido_de_batalha.gd")
const REGRAS := preload("res://dados/regras.tres")

var perfil: Reference # Perfil; nulo fora da campanha
var espaco := 0
var estagio_escolhido := 0
var falha_ao_gravar := false

var _pedido_aberto: Reference # o único que ainda pode render recompensa
var _ultima_mensagem := -1


func _process(delta: float) -> void:
	if perfil != null:
		perfil.tempo += delta


func _notification(aviso: int) -> void:
	if aviso == MainLoop.NOTIFICATION_WM_QUIT_REQUEST and perfil != null:
		_gravar()


# `heroi` é só o primeiro protagonista: os iniciais já vêm todos.
func novo_jogo(novo_espaco: int, heroi: Resource) -> void:
	perfil = Perfil.new()
	for inicial in DADOS.herois:
		if inicial.inicial:
			perfil.desbloquear(inicial)
	perfil.protagonista = heroi.id
	perfil.moedas = DADOS.moedas_iniciais
	_abrir(novo_espaco)
	_gravar()


# Devolve o estado da leitura. Só entra na campanha se houver perfil.
func continuar(novo_espaco: int) -> int:
	var leitura: Dictionary = Salvamento.ler(novo_espaco)
	if leitura.perfil != null:
		perfil = leitura.perfil
		_abrir(novo_espaco)
	return leitura.estado


func sair() -> void:
	if perfil != null:
		_gravar()
	perfil = null
	_pedido_aberto = null


func _abrir(novo_espaco: int) -> void:
	espaco = novo_espaco
	falha_ao_gravar = false
	_pedido_aberto = null
	estagio_escolhido = 0
	while estagio_escolhido < DADOS.estagios.size() - 1 and DADOS.estagios[estagio_escolhido].id in perfil.vencidos:
		estagio_escolhido += 1


func _gravar() -> void:
	falha_ao_gravar = not Salvamento.gravar(espaco, perfil)


func _alterar() -> void:
	_gravar()
	emit_signal("alterada")


# --- mapa ---

func estado_do_estagio(indice: int) -> int:
	if DADOS.estagios[indice].id in perfil.vencidos:
		return EstadoDoEstagio.VENCIDO
	if indice == 0 or DADOS.estagios[indice - 1].id in perfil.vencidos:
		return EstadoDoEstagio.LIBERADO
	return EstadoDoEstagio.BLOQUEADO


# Vencido em uma versão anterior, quando ainda não havia chefe ali.
func chefe_pendente(indice: int) -> bool:
	var chefe: Resource = DADOS.estagios[indice].chefe
	return chefe != null and DADOS.estagios[indice].id in perfil.vencidos and not chefe.id in perfil.chefes


# Moedas que a próxima vitória rende.
func moedas_a_ganhar(indice: int) -> int:
	if chefe_pendente(indice):
		return DADOS.estagios[indice].diferenca_do_chefe()
	return DADOS.estagios[indice].moedas(not DADOS.estagios[indice].id in perfil.vencidos)


func escolher_estagio(indice: int) -> bool:
	if indice < 0 or indice >= DADOS.estagios.size() or estado_do_estagio(indice) == EstadoDoEstagio.BLOQUEADO:
		return false
	estagio_escolhido = indice
	emit_signal("alterada")
	return true


func estagio() -> Resource:
	return DADOS.estagios[estagio_escolhido]


# --- heróis ---

# Os desbloqueados, na ordem da campanha.
func herois() -> Array:
	var lista := []
	for heroi in DADOS.herois:
		if perfil.herois.has(heroi.id):
			lista.append(heroi)
	return lista


func protagonista() -> Resource:
	return DADOS.buscar(DADOS.herois, perfil.protagonista)


func escolher_protagonista(id: String) -> bool:
	if not perfil.herois.has(id):
		return false
	if id != perfil.protagonista:
		perfil.protagonista = id
		_alterar()
	return true


# O herói como ele entra em batalha hoje: cópia, com nível e aprimoramentos.
func ficha(id: String) -> Resource:
	return DADOS.buscar(DADOS.herois, id).em_batalha(perfil.nivel(id), perfil.herois[id].habilidades)


func verificar_aprimoramento(id: String, indice: int) -> int:
	if not perfil.herois.has(id) or indice < 0 or indice >= perfil.herois[id].habilidades.size():
		return Compra.INDISPONIVEL
	if perfil.nivel(id) < DADOS.buscar(DADOS.herois, id).classe.habilidades[indice].nivel_desbloqueio:
		return Compra.BLOQUEADA
	var preco := preco_do_aprimoramento(id, indice)
	if preco == 0:
		return Compra.NO_LIMITE
	return Compra.OK if perfil.moedas >= preco else Compra.SEM_MOEDAS


# 0 no nível máximo.
func preco_do_aprimoramento(id: String, indice: int) -> int:
	var atual: int = perfil.herois[id].habilidades[indice]
	return REGRAS.custos_do_aprimoramento[atual - 1] if atual < REGRAS.nivel_maximo_da_habilidade() else 0


func aprimorar(id: String, indice: int) -> int:
	var resposta := verificar_aprimoramento(id, indice)
	if resposta == Compra.OK:
		perfil.moedas -= preco_do_aprimoramento(id, indice)
		perfil.herois[id].habilidades[indice] += 1
		_alterar()
		emit_signal("comprado")
	return resposta


# --- tropas ---

# Como a tropa entra em batalha hoje, com estrelas e desconto.
func tropa(base: Resource) -> Resource:
	return base.evoluida(perfil.tropas[base.categoria].estrelas, desconto(base.categoria))


# Em porcentagem.
func desconto(categoria: String) -> int:
	var comprados: int = perfil.tropas[categoria].descontos
	return REGRAS.descontos_de_tropa[comprados - 1] if comprados > 0 else 0


# 0 no máximo.
func preco_do_desconto(categoria: String) -> int:
	var comprados: int = perfil.tropas[categoria].descontos
	return REGRAS.custos_dos_descontos[comprados] if comprados < REGRAS.custos_dos_descontos.size() else 0


func verificar_desconto(categoria: String) -> int:
	if not perfil.tropas.has(categoria):
		return Compra.INDISPONIVEL
	var preco := preco_do_desconto(categoria)
	if preco == 0:
		return Compra.NO_LIMITE
	return Compra.OK if perfil.moedas >= preco else Compra.SEM_MOEDAS


func comprar_desconto(categoria: String) -> int:
	var resposta := verificar_desconto(categoria)
	if resposta == Compra.OK:
		perfil.moedas -= preco_do_desconto(categoria)
		perfil.tropas[categoria].descontos += 1
		_alterar()
		emit_signal("comprado")
	return resposta


# --- batalha ---

func montar_pedido() -> Reference:
	var aliados := []
	for heroi in herois():
		if heroi.id != perfil.protagonista:
			aliados.append(ficha(heroi.id))
	_pedido_aberto = Pedido.new(estagio(), ficha(perfil.protagonista), aliados)
	_pedido_aberto.tropas = []
	for base in estagio().recrutaveis:
		_pedido_aberto.tropas.append(tropa(base))
	return _pedido_aberto


# Aplica e grava o resultado antes de qualquer tela mostrá-lo. Só vale uma vez
# por pedido: repetir a chamada não rende nada.
func aplicar_resultado(pedido: Reference, resultado: Reference) -> Dictionary:
	var recompensa := {"moedas": 0, "primeira_vitoria": false, "liberado": "", "herois": [], "chefe": ""}
	if pedido == null or pedido != _pedido_aberto:
		return recompensa
	_pedido_aberto = null
	if resultado.vitoria:
		var id: String = pedido.estagio.id
		recompensa.primeira_vitoria = not id in perfil.vencidos
		recompensa.moedas = moedas_a_ganhar(DADOS.estagios.find(pedido.estagio))
		_receber_do_chefe(pedido.estagio.chefe, resultado, recompensa)
		perfil.moedas = int(min(perfil.moedas + recompensa.moedas, Perfil.MAXIMO_DE_MOEDAS))
		recompensa.herois = _dar_xp(pedido, resultado, pedido.estagio.xp(recompensa.primeira_vitoria))
		perfil.registrar_vitoria(id, pedido.protagonista.id)
		if recompensa.primeira_vitoria:
			perfil.vencidos.append(id)
			var seguinte: int = DADOS.estagios.find(pedido.estagio) + 1
			if seguinte < DADOS.estagios.size():
				recompensa.liberado = DADOS.estagios[seguinte].nome
				estagio_escolhido = seguinte
	_alterar()
	return recompensa


# A estrela vem uma única vez por chefe, em qualquer salvamento.
func _receber_do_chefe(chefe: Resource, resultado: Reference, recompensa: Dictionary) -> void:
	if chefe != null and resultado.chefe_vencido and not chefe.id in perfil.chefes:
		perfil.chefes.append(chefe.id)
		perfil.dar_estrela()
		recompensa.chefe = chefe.nome


# Todos os participantes recebem a XP inteira. Quem começou a batalha abaixo do
# protagonista ganha mais, até chegar ao nível com que ele entrou.
func _dar_xp(pedido: Reference, resultado: Reference, xp: int) -> Array:
	var lista := []
	var alvo: int = pedido.protagonista.nivel
	for id in [pedido.protagonista.heroi.id] + resultado.aliados_comprados:
		var antes: int = perfil.herois[id].xp
		var ganho: int = REGRAS.xp_de_quem_alcanca(xp, antes, alvo)
		perfil.herois[id].xp = int(min(antes + ganho, REGRAS.xp_maxima()))
		lista.append({"id": id, "antes": antes, "depois": perfil.herois[id].xp, "com_bonus": ganho > xp})
	return lista


# --- lore ---

# Sorteia uma mensagem diferente da anterior.
func sortear_mensagem() -> String:
	var mensagens: Array = DADOS.lore.mensagens
	var sorteada := randi() % mensagens.size()
	if sorteada == _ultima_mensagem:
		sorteada = (sorteada + 1 + randi() % (mensagens.size() - 1)) % mensagens.size()
	_ultima_mensagem = sorteada
	return mensagens[sorteada]


func _ready() -> void:
	randomize()
