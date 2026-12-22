extends Reference
# Progresso permanente de um jogador: a única fonte da verdade da campanha.
# Guarda ids, nunca recursos, para continuar legível se os dados mudarem.

const DadosCampanha := preload("res://scripts/modelos/dados_campanha.gd")
const REGRAS := preload("res://dados/regras.tres")
const MAXIMO_DE_MOEDAS := 999999

var protagonista := "" # id do herói
# Só os desbloqueados. id: {"xp": total desde o nível 1, "habilidades": [níveis]}
var herois := {}
var moedas := 0
var vencidos := [] # ids de estágios
var vitorias := {} # id do estágio: {id da classe do protagonista: quantas}
var tempo := 0.0 # segundos de jogo
var conversao := {} # só ao ler um salvamento antigo, para avisar; não é gravado


func desbloquear(heroi: Resource) -> void:
	if not herois.has(heroi.id):
		herois[heroi.id] = _novo_heroi(heroi)


# O nível nunca é gravado: vem da XP, para os dois não se contradizerem.
func nivel(id: String) -> int:
	return REGRAS.nivel_com_xp(herois[id].xp)


func registrar_vitoria(estagio: String, classe: String) -> void:
	if not vitorias.has(estagio):
		vitorias[estagio] = {}
	vitorias[estagio][classe] = vitorias[estagio].get(classe, 0) + 1


func para_dicionario() -> Dictionary:
	return {
		"protagonista": protagonista, "herois": herois.duplicate(true), "moedas": moedas,
		"vencidos": vencidos.duplicate(), "vitorias": vitorias.duplicate(true), "tempo": tempo,
	}


# Nulo se os dados não formam um perfil. Valores fora do limite são corrigidos
# e o que não existe mais na campanha é ignorado.
static func ler(dados, campanha: Resource) -> Reference:
	if not dados is Dictionary or DadosCampanha.buscar(campanha.herois, dados.get("protagonista")) == null:
		return null
	var perfil: Reference = load("res://scripts/modelos/perfil.gd").new()
	perfil.moedas = _inteiro(dados.get("moedas"), MAXIMO_DE_MOEDAS)
	perfil.tempo = _numero(dados.get("tempo"))
	var herois_lidos = dados.get("herois")
	for heroi in campanha.herois:
		var lido = herois_lidos.get(heroi.id) if herois_lidos is Dictionary else null
		if lido is Dictionary:
			perfil.desbloquear(heroi)
			perfil.herois[heroi.id].xp = _inteiro(lido.get("xp"), REGRAS.xp_maxima())
			var niveis = lido.get("habilidades")
			for i in heroi.classe.habilidades.size():
				if niveis is Array and i < niveis.size():
					perfil.herois[heroi.id].habilidades[i] = int(max(1, _inteiro(niveis[i], REGRAS.nivel_maximo_da_habilidade())))
		elif heroi.inicial:
			perfil.desbloquear(heroi)
	if not perfil.herois.has(dados["protagonista"]):
		return null
	perfil.protagonista = dados["protagonista"]
	var vencidos_lidos = dados.get("vencidos")
	var vitorias_lidas = dados.get("vitorias")
	for estagio in campanha.estagios:
		if vencidos_lidos is Array and estagio.id in vencidos_lidos:
			perfil.vencidos.append(estagio.id)
		var por_classe = vitorias_lidas.get(estagio.id) if vitorias_lidas is Dictionary else null
		for classe in campanha.classes:
			var quantas := _inteiro(por_classe.get(classe.id), 999999) if por_classe is Dictionary else 0
			if quantas > 0:
				if not perfil.vitorias.has(estagio.id):
					perfil.vitorias[estagio.id] = {}
				perfil.vitorias[estagio.id][classe.id] = quantas
	if dados.get("conversao") is Dictionary:
		perfil.conversao = dados["conversao"]
	return perfil


static func _novo_heroi(heroi: Resource) -> Dictionary:
	var habilidades := []
	for _h in heroi.classe.habilidades:
		habilidades.append(1)
	return {"xp": 0, "habilidades": habilidades}


static func _numero(valor) -> float:
	if (valor is float or valor is int) and not is_nan(valor) and not is_inf(valor):
		return max(0.0, valor)
	return 0.0


static func _inteiro(valor, maximo: int) -> int:
	return int(min(_numero(valor), maximo))
