extends CanvasLayer
# HUD provisório. Só lê a batalha e emite pedidos: não altera nada.
# Os botões são criados conforme os dados: tropas, heróis aliados,
# habilidades e poções podem ter qualquer quantidade.

signal recrutamento_pedido(indice)
signal heroi_pedido(indice)
signal habilidade_pedida(indice)
signal pocao_pedida(indice)
signal reinicio_pedido
signal troca_de_classe_pedida

const Batalha := preload("res://scripts/batalha/batalha.gd")
const Resultado := preload("res://scripts/modelos/resultado_da_batalha.gd")
const Recrutamento := preload("res://scripts/batalha/recrutamento.gd")
const Pocoes := preload("res://scripts/batalha/pocoes.gd")
const Habilidades := preload("res://scripts/batalha/habilidades.gd")
const INTERVALO_RECARGAS := 0.1 # segundos entre atualizações dos números
const TECLAS_HABILIDADES := ["Q", "E", "X", "C"]
const TECLAS_POCOES := ["F", "G"]
const PRIMEIRA_TECLA_HEROIS := 5
const LARGURA_DAS_TROPAS := 1332.0
const DURACAO_DO_ANUNCIO := 4.0
const Tropa := preload("res://scripts/modelos/dados_tropa.gd")
const MOTIVOS := {
	Resultado.FORTALEZA_INIMIGA_DESTRUIDA: "A fortaleza inimiga foi destruída.",
	Resultado.FORTALEZA_JOGADOR_DESTRUIDA: "A sua fortaleza foi destruída.",
	Resultado.HEROI_MORTO: "O herói morreu.",
	Resultado.ABANDONADA: "Você abandonou a batalha.",
}
const RECRUTAR := {
	Recrutamento.Resposta.OK: "",
	Recrutamento.Resposta.ENCERRADA: "A batalha terminou.",
	Recrutamento.Resposta.LIMITE: "Limite de unidades atingido.",
	Recrutamento.Resposta.SEM_OURO: "Ouro insuficiente.",
	Recrutamento.Resposta.INDISPONIVEL: "Unidade indisponível.",
	Recrutamento.Resposta.EM_CAMPO: "Este herói já está em campo.",
	Recrutamento.Resposta.LIMITE_HEROIS: "Limite de heróis aliados.",
	Recrutamento.Resposta.ESPERA: "Este herói ainda não pode voltar.",
}
const HABILIDADE := {
	Batalha.RespostaHabilidade.OK: "",
	Batalha.RespostaHabilidade.ENCERRADA: "A batalha terminou.",
	Batalha.RespostaHabilidade.INDISPONIVEL: "Habilidade indisponível.",
	Batalha.RespostaHabilidade.HEROI_MORTO: "O herói está morto.",
	Batalha.RespostaHabilidade.RECARGA: "Habilidade em recarga.",
	Batalha.RespostaHabilidade.SEM_MANA: "Mana insuficiente.",
	Batalha.RespostaHabilidade.SEM_CARGA: "A Ultimate ainda não carregou.",
	Batalha.RespostaHabilidade.SEM_ALVO: "Ninguém ao alcance.",
	Batalha.RespostaHabilidade.BLOQUEADA: "Exige um nível maior.",
}
const POCAO := {
	Pocoes.Resposta.OK: "",
	Pocoes.Resposta.ENCERRADA: "A batalha terminou.",
	Pocoes.Resposta.INDISPONIVEL: "Poção indisponível.",
	Pocoes.Resposta.ESGOTADA: "Você já usou o máximo desta poção.",
	Pocoes.Resposta.RECARGA: "Poção em recarga.",
	Pocoes.Resposta.SEM_OURO: "Ouro insuficiente.",
	Pocoes.Resposta.HEROI_MORTO: "O herói está morto.",
	Pocoes.Resposta.SEM_EFEITO: "A barra já está cheia.",
}

var _batalha: Node2D
var _tropas := []
var _anuncio := 0.0 # segundos que faltam
var _herois := []
var _habilidades := []
var _pocoes := []
var _tempo := 0.0
var _desatualizado := false
var _mostra_fim := true

onready var _fim := $Fim


func _ready() -> void:
	$Fim/Reiniciar.connect("pressed", self, "emit_signal", ["reinicio_pedido"])
	$Fim/TrocarClasse.connect("pressed", self, "emit_signal", ["troca_de_classe_pedida"])


# Na campanha, quem mostra o fim é o painel de resultado.
func preparar_para_campanha() -> void:
	_mostra_fim = false
	$Ajuda.text += "   Esc: pausar"


# Os sinais da batalha anterior somem junto com ela.
func acompanhar(batalha: Node2D) -> void:
	_batalha = batalha
	_fim.visible = false
	$Base/Mensagem.text = ""
	_acompanhar_vida(batalha.registro.fortalezas[0], $Topo/FortalezaJogador)
	_acompanhar_vida(batalha.registro.fortalezas[1], $Topo/FortalezaInimiga)
	_acompanhar_vida(batalha.heroi, $Topo/Heroi)
	$Topo/Heroi/Rotulo.text = batalha.heroi.dados.nome
	var tropas: int = batalha.recrutamento.tropas.size() + batalha.recrutamento.herois.size()
	var largura := min(170.0, LARGURA_DAS_TROPAS / tropas - 6.0)
	batalha.economia.connect("ouro_alterado", self, "_ao_alterar_ouro")
	batalha.registro.connect("quantidade_alterada", self, "_ao_alterar_quantidade")
	batalha.pocoes.connect("quantidade_alterada", self, "_ao_alterar_pocoes")
	batalha.connect("encerrada", self, "_ao_encerrar")
	$Topo/Estado.text = "Batalha em andamento"
	$Chefe.visible = false
	$Anuncio.visible = false
	_anuncio = 0.0
	batalha.connect("chefe_entrou", self, "_ao_entrar_chefe")
	batalha.connect("elite_visto", self, "_ao_ver_elite")
	batalha.registro.connect("acontecimento", self, "_ao_acontecer")
	batalha.registro.fortalezas[1].connect("protecao_alterada", self, "_ao_proteger_fortaleza")
	_ao_proteger_fortaleza(false)
	_tropas = _criar_botoes($Tropas, "Tropa", batalha.recrutamento.tropas.size(), "recrutamento_pedido", largura)
	_herois = _criar_botoes($Tropas, "Heroi", batalha.recrutamento.herois.size(), "heroi_pedido", largura)
	_habilidades = _criar_botoes($Base/Acoes, "Habilidade", batalha.heroi.habilidades.lista.size(), "habilidade_pedida", 156)
	_pocoes = _criar_botoes($Base/Acoes, "Pocao", batalha.pocoes.lista.size(), "pocao_pedida", 156)
	_atualizar()


func mostrar_recrutamento(resposta: int) -> void:
	$Base/Mensagem.text = RECRUTAR[resposta]


func mostrar_habilidade(resposta: int) -> void:
	$Base/Mensagem.text = HABILIDADE[resposta]


func mostrar_pocao(resposta: int) -> void:
	$Base/Mensagem.text = POCAO[resposta]


func _process(delta: float) -> void:
	_tempo += delta
	if _anuncio > 0.0:
		_anuncio -= delta
		$Anuncio.visible = _anuncio > 0.0
	atualizar_pendentes()
	if _tempo >= INTERVALO_RECARGAS and is_instance_valid(_batalha):
		_tempo = 0.0
		_atualizar_recargas()


# Muitas mortes no mesmo quadro geram muitos sinais, mas uma só atualização.
func atualizar_pendentes() -> void:
	if _desatualizado and is_instance_valid(_batalha):
		_atualizar()


func _criar_botoes(pai: Node, prefixo: String, quantidade: int, sinal: String, largura: float) -> Array:
	for antigo in pai.get_children():
		if antigo.name.begins_with(prefixo):
			pai.remove_child(antigo)
			antigo.queue_free()
	var botoes := []
	for i in quantidade:
		var botao: Button = $Modelo.duplicate()
		botao.name = "%s%d" % [prefixo, i + 1]
		botao.visible = true
		botao.rect_min_size = Vector2(largura, 44)
		botao.connect("pressed", self, "emit_signal", [sinal, i])
		pai.add_child(botao)
		botoes.append(botao)
	return botoes


func _acompanhar_vida(combatente: Node2D, barra: ProgressBar) -> void:
	combatente.connect("vida_alterada", self, "_ao_alterar_vida", [barra])
	_ao_alterar_vida(combatente.vida, combatente.vida_maxima, barra)


func _ao_alterar_vida(vida: float, vida_maxima: float, barra: ProgressBar) -> void:
	barra.max_value = vida_maxima
	barra.value = vida
	barra.get_node("Valor").text = "%d / %d" % [ceil(vida - 0.001), ceil(vida_maxima - 0.001)] # sem a sobra das contas


func _ao_alterar_ouro(_ouro: int, _variacao: int, _motivo: String) -> void:
	_desatualizado = true


func _ao_alterar_quantidade(_total: int) -> void:
	_desatualizado = true


func _ao_alterar_pocoes(_indice: int, _quantidade: int) -> void:
	_desatualizado = true


func _atualizar() -> void:
	_desatualizado = false
	$Base/Ouro.text = "Ouro: %d" % _batalha.economia.ouro
	$Topo/Unidades.text = "Unidades: %d / %d" % [_batalha.registro.total(), _batalha.estagio.limite_unidades]
	for i in _tropas.size():
		var dados: Resource = _batalha.recrutamento.tropas[i]
		var resposta: int = _batalha.recrutamento.verificar(i)
		_definir(_tropas[i], "[%d] %s" % [i + 1, dados.nome], _situacao(resposta, dados.custo, 0.0), resposta == Recrutamento.Resposta.OK)
	_atualizar_recargas()


# O que muda com o tempo: Mana, Ultimate, recargas e espera dos heróis.
func _atualizar_recargas() -> void:
	var heroi: Node2D = _batalha.heroi
	_mostrar_barra($Topo/Mana, heroi.habilidades.mana, heroi.habilidades.mana_maxima, "%d / %d" % [heroi.habilidades.mana, heroi.habilidades.mana_maxima])
	_mostrar_barra($Topo/Ultimate, heroi.habilidades.carga, 100.0, _texto_da_ultimate(heroi.habilidades))
	for i in _habilidades.size():
		var habilidade: Resource = heroi.habilidades.lista[i]
		var custo := "" if habilidade.ultimate else " (%d)" % habilidade.mana
		_definir(_habilidades[i], "[%s] %s%s" % [_tecla(TECLAS_HABILIDADES, i), habilidade.nome, custo], _situacao_da_habilidade(i),
			heroi.habilidades.pronta(i) and _batalha.resultado == null and heroi.vivo)
	for i in _pocoes.size():
		var item: Resource = _batalha.pocoes.lista[i]
		var resposta: int = _batalha.pocoes.verificar(i, heroi)
		_definir(_pocoes[i], "[%s] %s (%d)" % [_tecla(TECLAS_POCOES, i), item.nome, item.ouro],
			_situacao_da_pocao(i, resposta), resposta == Pocoes.Resposta.OK)
	for i in _herois.size():
		var classe: Resource = _batalha.recrutamento.herois[i]
		var resposta: int = _batalha.recrutamento.verificar_heroi(i)
		var titulo: String = classe.nome
		var prefixo := ""
		if classe.heroi != null:
			titulo += ", " + classe.heroi.classe.nome
			prefixo = "Nível %d. " % classe.nivel
		_definir(_herois[i], "[%d] %s" % [PRIMEIRA_TECLA_HEROIS + i, titulo],
			prefixo + _situacao(resposta, classe.custo, _batalha.recrutamento.espera(i)), resposta == Recrutamento.Resposta.OK)


func _mostrar_barra(barra: ProgressBar, valor: float, maximo: float, texto: String) -> void:
	barra.max_value = maximo
	barra.value = valor
	if barra.get_node("Valor").text != texto:
		barra.get_node("Valor").text = texto


func _texto_da_ultimate(habilidades: Reference) -> String:
	for i in habilidades.lista.size():
		if habilidades.lista[i].ultimate and not habilidades.liberada(i):
			return "Libera no nível %d" % habilidades.lista[i].nivel_desbloqueio
	return "%d%%" % habilidades.carga


func _situacao_da_habilidade(indice: int) -> String:
	var habilidades: Reference = _batalha.heroi.habilidades
	match habilidades.situacao(indice):
		Habilidades.Situacao.BLOQUEADA:
			return "Libera no nível %d" % habilidades.lista[indice].nivel_desbloqueio
		Habilidades.Situacao.RECARGA:
			return "%.1f s" % habilidades.recarga(indice)
		Habilidades.Situacao.SEM_MANA:
			return "Falta Mana"
		Habilidades.Situacao.SEM_CARGA:
			return "Carregando %d%%" % habilidades.carga
	return "Pronta"


func _situacao_da_pocao(indice: int, resposta: int) -> String:
	match resposta:
		Pocoes.Resposta.ESGOTADA:
			return "Esgotada"
		Pocoes.Resposta.RECARGA:
			return "%d s" % ceil(_batalha.pocoes.recarga(indice))
		Pocoes.Resposta.SEM_OURO:
			return "Falta ouro"
		Pocoes.Resposta.SEM_EFEITO:
			return "Barra cheia"
	var restantes: int = _batalha.pocoes.quantidades[indice]
	return "%d usos" % restantes if restantes != 1 else "1 uso"


func _situacao(resposta: int, custo: int, espera: float) -> String:
	match resposta:
		Recrutamento.Resposta.EM_CAMPO:
			return "Em campo"
		Recrutamento.Resposta.ESPERA:
			return "Volta em %d s" % ceil(espera)
		Recrutamento.Resposta.LIMITE, Recrutamento.Resposta.LIMITE_HEROIS:
			return "Limite atingido"
		Recrutamento.Resposta.SEM_OURO:
			return "Falta ouro (%d)" % custo
	return "%d de ouro" % custo


func _tecla(teclas: Array, indice: int) -> String:
	return teclas[indice] if indice < teclas.size() else "-"


func _definir(botao: Button, titulo: String, detalhe: String, habilitado: bool) -> void:
	var texto := titulo + "\n" + detalhe
	if botao.text != texto:
		botao.text = texto
	if botao.disabled == habilitado:
		botao.disabled = not habilitado


# --- chefe e elites ---

func _anunciar(titulo: String, detalhe: String, duracao := DURACAO_DO_ANUNCIO) -> void:
	$Anuncio/Titulo.text = titulo
	$Anuncio/Detalhe.text = detalhe
	$Anuncio.visible = true
	_anuncio = duracao


func _ao_entrar_chefe(chefe: Node2D) -> void:
	$Chefe.visible = true
	$Chefe/Rotulo.text = chefe.dados.nome_completo()
	_acompanhar_vida(chefe, $Chefe/Vida)
	chefe.connect("morreu", self, "_ao_cair_chefe")
	_anunciar(chefe.dados.nome_completo(), "A fortaleza inimiga fica protegida enquanto ele viver.")


func _ao_cair_chefe(chefe: Node2D) -> void:
	$Chefe.visible = false
	_anunciar("%s caiu" % chefe.dados.nome, "A fortaleza inimiga está aberta. Destrua-a!")


func _ao_ver_elite(dados: Resource) -> void:
	_anunciar(dados.nome, Tropa.EXPLICACAO[dados.caracteristica])


func _ao_acontecer(tipo: String, _x: float) -> void:
	if tipo == "aviso":
		_anunciar("INVESTIDA!", "Saia da faixa vermelha ou defenda-se.", _batalha.chefe.dados.investida_aviso)


func _ao_proteger_fortaleza(protegida: bool) -> void:
	$Topo/FortalezaInimiga/Rotulo.text = "Fortaleza inimiga: PROTEGIDA pelo chefe" if protegida else "Fortaleza inimiga"
	$Topo/FortalezaInimiga.self_modulate = Color(0.55, 0.75, 1.6) if protegida else Color.white


func _ao_encerrar(resultado: Reference) -> void:
	_atualizar()
	$Anuncio.visible = false
	_anuncio = 0.0
	$Topo/Estado.text = "Vitória" if resultado.vitoria else "Derrota"
	$Fim/Titulo.text = "VITÓRIA" if resultado.vitoria else "DERROTA"
	$Fim/Titulo.modulate = Color(1.0, 0.85, 0.35) if resultado.vitoria else Color(1.0, 0.45, 0.4)
	$Fim/Detalhes.text = "%s\nTempo: %d:%02d   Inimigos eliminados: %d" % [
		MOTIVOS[resultado.motivo], int(resultado.duracao) / 60, int(resultado.duracao) % 60, resultado.inimigos_eliminados]
	_fim.visible = _mostra_fim
