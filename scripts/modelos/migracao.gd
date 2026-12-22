extends Reference
# Converte salvamentos de versões antigas, uma versão por vez. Só mexe nos
# dados lidos: o arquivo original é preservado por quem grava.
#
# Os números daqui são fatos das versões antigas. Não acompanham os dados.

const PRECOS_V1 := {"pocao_de_vida": 30, "pocao_de_furia": 40}
const MAXIMO_NO_ESTOQUE_V1 := 9
const CUSTOS_DAS_MELHORIAS_V2 := [60, 100, 150, 220, 300]
const MELHORIAS_V2 := ["vida", "dano", "recarga"]
const HEROI_DA_CLASSE_V2 := {
	"guerreiro": "guerreiro_defensor", "mago": "mago_de_fogo",
	"arqueiro": "arqueiro_atirador", "clerigo": "clerigo_curandeiro",
}
# XP de primeira vitória dos cinco estágios que existiam.
const XP_DOS_ESTAGIOS_V2 := {
	"vau_do_moinho": 78, "bosque_dos_sussurros": 104, "minas_de_sal_negro": 130,
	"ponte_partida": 156, "cidadela_do_eclipse": 182,
}
const ESTAGIO_QUE_GANHOU_CHEFE := "minas_de_sal_negro"


static func atualizar(dados, versao: int) -> Dictionary:
	if not dados is Dictionary:
		return {}
	if versao < 2:
		dados = _da_1_para_a_2(dados)
	if versao < 3:
		dados = _da_2_para_a_3(dados)
	if versao < 4:
		dados = _da_3_para_a_4(dados)
	return dados


# Sacerdote vira Clérigo, e as poções guardadas voltam a ser moedas.
static func _da_1_para_a_2(antigos: Dictionary) -> Dictionary:
	var novos := antigos.duplicate(true)
	if novos.get("classe") is String and novos["classe"] == "sacerdote":
		novos["classe"] = "clerigo"
	var devolvidas := 0
	var pocoes = novos.get("pocoes")
	if pocoes is Dictionary:
		for id in PRECOS_V1:
			devolvidas += _inteiro(pocoes.get(id), MAXIMO_NO_ESTOQUE_V1) * PRECOS_V1[id]
	novos["moedas"] = _moedas(novos) + devolvidas
	novos["conversao"] = {"moedas": devolvidas}
	novos.erase("pocoes")
	return novos


# A classe única vira o primeiro protagonista, com a XP dos estágios vencidos.
# As melhorias voltam a ser moedas: os níveis ocupam o lugar delas.
static func _da_2_para_a_3(antigos: Dictionary) -> Dictionary:
	var novos := antigos.duplicate(true)
	var classe = novos.get("classe")
	if not classe is String or not HEROI_DA_CLASSE_V2.has(classe):
		return {}
	var devolvidas := 0
	var melhorias = novos.get("melhorias")
	if melhorias is Dictionary:
		for id in MELHORIAS_V2:
			for i in _inteiro(melhorias.get(id), CUSTOS_DAS_MELHORIAS_V2.size()):
				devolvidas += CUSTOS_DAS_MELHORIAS_V2[i]
	var xp := 0
	var vitorias := {}
	var vencidos = novos.get("vencidos")
	if vencidos is Array:
		for id in XP_DOS_ESTAGIOS_V2:
			if id in vencidos:
				xp += XP_DOS_ESTAGIOS_V2[id]
				vitorias[id] = {classe: 1} # quantas foram, a versão 2 não contava
	var heroi: String = HEROI_DA_CLASSE_V2[classe]
	novos["protagonista"] = heroi
	novos["herois"] = {heroi: {"xp": xp}}
	novos["vitorias"] = vitorias
	novos["moedas"] = _moedas(novos) + devolvidas
	var conversao: Dictionary = novos.get("conversao", {})
	novos["conversao"] = {"moedas": conversao.get("moedas", 0) + devolvidas, "heroi": heroi}
	novos.erase("classe")
	novos.erase("melhorias")
	return novos


# As tropas começam sem estrelas. Os estágios vencidos continuam vencidos; o
# chefe que passou a guardar o terceiro ainda não foi enfrentado por ninguém.
static func _da_3_para_a_4(antigos: Dictionary) -> Dictionary:
	var novos := antigos.duplicate(true)
	novos["tropas"] = {}
	novos["chefes"] = []
	var vencidos = novos.get("vencidos")
	if vencidos is Array and ESTAGIO_QUE_GANHOU_CHEFE in vencidos:
		if not novos.get("conversao") is Dictionary:
			novos["conversao"] = {}
		novos["conversao"]["chefe"] = true
	return novos


static func _moedas(dados: Dictionary) -> int:
	return _inteiro(dados.get("moedas"), 999999)


static func _inteiro(valor, maximo: int) -> int:
	if (valor is float or valor is int) and not is_nan(valor):
		return int(clamp(valor, 0, maximo))
	return 0
