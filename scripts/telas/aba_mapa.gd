extends Control
# Os estágios em sequência e os detalhes do escolhido.

signal preparar

const SITUACAO := {
	Campanha.EstadoDoEstagio.BLOQUEADO: "Bloqueado",
	Campanha.EstadoDoEstagio.LIBERADO: "Liberado",
	Campanha.EstadoDoEstagio.VENCIDO: "Vencido",
}
const CEU := Color("8f9bb0")
const MORROS := Color("7389a0")
const CHAO := Color("8fa663")
const TAMANHO := Vector2(200, 76)


func _ready() -> void:
	for i in Campanha.DADOS.estagios.size():
		var botao := Button.new()
		botao.name = "Estagio%d" % (i + 1)
		botao.toggle_mode = true
		botao.rect_position = Vector2(60 + i * 261, 290 - i * 32 + (i % 2) * 36)
		botao.rect_size = TAMANHO
		botao.connect("pressed", self, "_escolher", [i])
		$Estagios.add_child(botao)
		$Caminho.add_point(botao.rect_position + TAMANHO / 2.0)
	$Detalhes/Preparar.connect("pressed", self, "emit_signal", ["preparar"])


func atualizar() -> void:
	for i in Campanha.DADOS.estagios.size():
		var botao: Button = $Estagios.get_child(i)
		var estado: int = Campanha.estado_do_estagio(i)
		botao.text = "%d. %s\n%s" % [i + 1, Campanha.DADOS.estagios[i].nome, SITUACAO[estado]]
		botao.disabled = estado == Campanha.EstadoDoEstagio.BLOQUEADO
		botao.pressed = i == Campanha.estagio_escolhido
	var estagio: Resource = Campanha.estagio()
	var vencido: bool = Campanha.estado_do_estagio(Campanha.estagio_escolhido) == Campanha.EstadoDoEstagio.VENCIDO
	$Detalhes/Ceu.color = CEU * estagio.cor_ceu
	$Detalhes/Morros.color = MORROS * estagio.cor_morros
	$Detalhes/Chao.color = CHAO * estagio.cor_chao
	var pendente: bool = Campanha.chefe_pendente(Campanha.estagio_escolhido)
	$Detalhes/Nome.text = "%s, área %s (%s%s)" % [estagio.nome, estagio.area, SITUACAO[Campanha.estado_do_estagio(Campanha.estagio_escolhido)].to_lower(),
		", mas o chefe não" if pendente else ""]
	$Detalhes/Descricao.text = estagio.descricao
	$Detalhes/Dados.text = "Fortaleza inimiga: %d de vida\nSua fortaleza: %d de vida\nOuro no início da batalha: %d\nTropas de nível %d\nRecompensa: %d moedas%s e %d de XP%s%s" % [
		estagio.vida_da_fortaleza(true), estagio.vida_da_fortaleza(false), estagio.ouro_inicial, estagio.nivel(),
		Campanha.moedas_a_ganhar(Campanha.estagio_escolhido),
		", 1 estrela para as tropas" if estagio.chefe != null and not estagio.chefe.id in Campanha.perfil.chefes else "", estagio.xp(not vencido),
		" ao vencer o chefe" if pendente else " (já vencido)" if vencido else " na primeira vitória",
		"\nChefe: %s" % estagio.chefe.nome_completo() if estagio.chefe != null else ""]


func focar() -> void:
	$Estagios.get_child(Campanha.estagio_escolhido).grab_focus()


func _escolher(indice: int) -> void:
	if not Campanha.escolher_estagio(indice):
		atualizar()
