extends Control
# Os heróis desbloqueados: história, nível, atributos e habilidades. Daqui se
# escolhe quem é o protagonista; os aprimoramentos ficam na Loja.

const Textos := preload("res://scripts/telas/textos.gd")
const REGRAS := preload("res://dados/regras.tres")
const CARTAO := preload("res://cenas/interface/cartao_de_habilidade.tscn")
const ALTURA := 112
const APAGADO := Color(1, 1, 1, 0.55)

var _id := ""


func _ready() -> void:
	$Seletor.connect("escolhido", self, "_ver")
	$Ficha/Jogar.connect("pressed", self, "_jogar")


func atualizar() -> void:
	if not Campanha.perfil.herois.has(_id):
		_id = Campanha.perfil.protagonista
	$Seletor.atualizar(_id)
	var dados: Resource = Campanha.ficha(_id)
	Textos.mostrar_figura($Ficha/Figura, dados)
	$Ficha/Nome.text = dados.heroi.titulo()
	$Ficha/Historia.text = dados.heroi.historia
	$Ficha/Nivel.text = "Nível %d de %d" % [dados.nivel, REGRAS.nivel_maximo]
	Textos.mostrar_xp($Ficha/Xp, Campanha.perfil.herois[_id].xp)
	$Ficha/Atributos.text = Textos.atributos_e_proximo(dados)
	var protagonista: bool = _id == Campanha.perfil.protagonista
	$Ficha/Jogar.disabled = protagonista
	$Ficha/Jogar.text = "É o protagonista" if protagonista else "Jogar com este herói"
	_atualizar_habilidades(dados)


func focar() -> void:
	$Seletor.focar(_id)


func _atualizar_habilidades(dados: Resource) -> void:
	while $Habilidades.get_child_count() < dados.habilidades.size():
		var novo: Control = CARTAO.instance()
		novo.name = "Habilidade%d" % ($Habilidades.get_child_count() + 1)
		novo.rect_position.y = $Habilidades.get_child_count() * ALTURA
		novo.get_node("Comprar").visible = false
		novo.get_node("Detalhes").margin_right = 648.0
		$Habilidades.add_child(novo)
	for i in $Habilidades.get_child_count():
		var cartao: Control = $Habilidades.get_child(i)
		cartao.visible = i < dados.habilidades.size()
		if cartao.visible:
			var habilidade: Resource = dados.habilidades[i]
			var liberada: bool = dados.nivel >= habilidade.nivel_desbloqueio
			cartao.modulate = Color.white if liberada else APAGADO
			cartao.get_node("Nome").text = Textos.nome_e_estado(habilidade, dados.nivel, Campanha.perfil.herois[_id].habilidades[i])
			cartao.get_node("Detalhes").text = "%s\n%s" % [habilidade.texto(), Textos.custo(dados, i)]


func _ver(id: String) -> void:
	_id = id
	atualizar()


func _jogar() -> void:
	Campanha.escolher_protagonista(_id)
