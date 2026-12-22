extends Reference
# Converte salvamentos de versões antigas, uma versão por vez. Só mexe nos
# dados lidos: o arquivo original é preservado por quem grava.

# O que cada poção custava na loja da versão 1. São fatos antigos: não mudam.
const PRECOS_V1 := {"pocao_de_vida": 30, "pocao_de_furia": 40}
const MAXIMO_NO_ESTOQUE_V1 := 9


static func atualizar(dados, versao: int) -> Dictionary:
	if not dados is Dictionary:
		return {}
	if versao == 1:
		return _da_1_para_a_2(dados)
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
			var quantidade = pocoes.get(id)
			if quantidade is float or quantidade is int:
				devolvidas += int(clamp(quantidade, 0, MAXIMO_NO_ESTOQUE_V1)) * PRECOS_V1[id]
	var moedas = novos.get("moedas")
	novos["moedas"] = (max(0.0, moedas) if moedas is float or moedas is int else 0.0) + devolvidas
	novos["moedas_devolvidas"] = devolvidas
	novos.erase("pocoes")
	return novos
