extends Node
# Serviço global: regras da campanha sobre o perfil ativo. As telas leem daqui,
# pedem alterações daqui e não guardam cópia. Toda alteração é gravada na hora.

signal alterada
signal comprado # item ou melhoria

enum Compra { OK, SEM_MOEDAS, NO_LIMITE, INDISPONIVEL }
enum EstadoDoEstagio { BLOQUEADO, LIBERADO, VENCIDO }

const DADOS := preload("res://dados/campanha.tres")
const Perfil := preload("res://scripts/modelos/perfil.gd")
const Pedido := preload("res://scripts/modelos/pedido_de_batalha.gd")
const Efeito := preload("res://scripts/modelos/dados_efeito.gd")
const Melhoria := preload("res://scripts/modelos/dados_melhoria.gd")

var perfil: Reference # Perfil; nulo fora da campanha
var espaco := 0
var estagio_escolhido := 0
var falha_ao_gravar := false

var _levar := {} # id do item: quantidade para a próxima batalha
var _pedido_aberto: Reference # o único que ainda pode render recompensa
var _ultima_mensagem := -1


func _process(delta: float) -> void:
	if perfil != null:
		perfil.tempo += delta


func _notification(aviso: int) -> void:
	if aviso == MainLoop.NOTIFICATION_WM_QUIT_REQUEST and perfil != null:
		_gravar()


func novo_jogo(novo_espaco: int, classe: Resource) -> void:
	perfil = Perfil.new()
	perfil.classe = classe.id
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
	_levar = {}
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


func escolher_estagio(indice: int) -> bool:
	if indice < 0 or indice >= DADOS.estagios.size() or estado_do_estagio(indice) == EstadoDoEstagio.BLOQUEADO:
		return false
	estagio_escolhido = indice
	emit_signal("alterada")
	return true


func estagio() -> Resource:
	return DADOS.estagios[estagio_escolhido]


# --- loja ---

func estoque(item: Resource) -> int:
	return perfil.pocoes.get(item.id, 0)


func verificar_compra(item: Resource) -> int:
	if not item in DADOS.itens:
		return Compra.INDISPONIVEL
	if estoque(item) >= item.maximo_no_estoque:
		return Compra.NO_LIMITE
	return Compra.OK if perfil.moedas >= item.preco else Compra.SEM_MOEDAS


func comprar(item: Resource) -> int:
	var resposta := verificar_compra(item)
	if resposta == Compra.OK:
		perfil.moedas -= item.preco
		perfil.pocoes[item.id] = estoque(item) + 1
		_alterar()
		emit_signal("comprado")
	return resposta


# --- herói ---

func nivel(melhoria: Resource) -> int:
	return perfil.melhorias.get(melhoria.id, 0)


func verificar_melhoria(melhoria: Resource) -> int:
	if not melhoria in DADOS.melhorias:
		return Compra.INDISPONIVEL
	if nivel(melhoria) >= melhoria.custos.size():
		return Compra.NO_LIMITE
	return Compra.OK if perfil.moedas >= melhoria.custos[nivel(melhoria)] else Compra.SEM_MOEDAS


func melhorar(melhoria: Resource) -> int:
	var resposta := verificar_melhoria(melhoria)
	if resposta == Compra.OK:
		perfil.moedas -= melhoria.custos[nivel(melhoria)]
		perfil.melhorias[melhoria.id] = nivel(melhoria) + 1
		_alterar()
		emit_signal("comprado")
	return resposta


func classe_original() -> Resource:
	return DADOS.buscar(DADOS.classes, perfil.classe)


# Cópia da classe com as melhorias do perfil. Os dados originais não mudam.
# Com `previa`, mostra como ficaria com mais um nível daquela melhoria.
func classe_melhorada(previa: Resource = null) -> Resource:
	var classe: Resource = classe_original().duplicate()
	var habilidades := []
	for original in classe.habilidades:
		habilidades.append(original.duplicate())
	for melhoria in DADOS.melhorias:
		var fator: float = melhoria.fator(nivel(melhoria) + int(melhoria == previa))
		match melhoria.atributo:
			Melhoria.Atributo.VIDA:
				classe.vida_maxima = round(classe.vida_maxima * fator)
			Melhoria.Atributo.DANO:
				classe.dano *= fator
				for habilidade in habilidades:
					habilidade.efeitos = _com_dano(habilidade.efeitos, fator)
			Melhoria.Atributo.RECARGA:
				for habilidade in habilidades:
					habilidade.recarga *= fator
	classe.habilidades = habilidades
	return classe


func _com_dano(efeitos: Array, fator: float) -> Array:
	var novos := []
	for efeito in efeitos:
		if efeito.tipo == Efeito.Tipo.DANO:
			efeito = efeito.duplicate()
			efeito.valor *= fator
		novos.append(efeito)
	return novos


# --- batalha ---

func maximo_a_levar(item: Resource) -> int:
	return int(min(estoque(item), item.maximo_por_batalha))


# Por padrão leva o máximo possível.
func quantidade_a_levar(item: Resource) -> int:
	return int(min(_levar.get(item.id, item.maximo_por_batalha), maximo_a_levar(item)))


func levar(item: Resource, quantidade: int) -> void:
	_levar[item.id] = int(clamp(quantidade, 0, maximo_a_levar(item)))
	emit_signal("alterada")


func montar_pedido() -> Reference:
	var quantidades := []
	for item in DADOS.itens:
		quantidades.append(quantidade_a_levar(item))
	_pedido_aberto = Pedido.new(estagio(), classe_melhorada(), DADOS.itens, quantidades)
	return _pedido_aberto


# Aplica e grava o resultado antes de qualquer tela mostrá-lo. Só vale uma vez
# por pedido: repetir a chamada não rende nada.
func aplicar_resultado(pedido: Reference, resultado: Reference) -> Dictionary:
	var recompensa := {"moedas": 0, "primeira_vitoria": false, "liberado": ""}
	if pedido == null or pedido != _pedido_aberto:
		return recompensa
	_pedido_aberto = null
	for item in DADOS.itens:
		perfil.pocoes[item.id] = int(max(0, estoque(item) - resultado.pocoes_usadas.get(item.id, 0)))
	if resultado.vitoria:
		var id: String = pedido.estagio.id
		recompensa.primeira_vitoria = not id in perfil.vencidos
		recompensa.moedas = pedido.estagio.recompensa_primeira if recompensa.primeira_vitoria else pedido.estagio.recompensa_repetida
		perfil.moedas = int(min(perfil.moedas + recompensa.moedas, Perfil.MAXIMO_DE_MOEDAS))
		if recompensa.primeira_vitoria:
			perfil.vencidos.append(id)
			var seguinte: int = DADOS.estagios.find(pedido.estagio) + 1
			if seguinte < DADOS.estagios.size():
				recompensa.liberado = DADOS.estagios[seguinte].nome
				estagio_escolhido = seguinte
	_alterar()
	return recompensa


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
