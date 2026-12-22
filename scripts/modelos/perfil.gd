extends Reference
# Progresso permanente de um jogador: a única fonte da verdade da campanha.
# Guarda ids, nunca recursos, para continuar legível se os dados mudarem.

const DadosCampanha := preload("res://scripts/modelos/dados_campanha.gd")
const MAXIMO_DE_MOEDAS := 999999

var classe := ""
var moedas := 0
var pocoes := {} # id do item: quantidade
var melhorias := {} # id da melhoria: nível
var vencidos := [] # ids de estágios
var tempo := 0.0 # segundos de jogo


func para_dicionario() -> Dictionary:
	return {
		"classe": classe, "moedas": moedas, "pocoes": pocoes.duplicate(),
		"melhorias": melhorias.duplicate(), "vencidos": vencidos.duplicate(), "tempo": tempo,
	}


# Nulo se os dados não formam um perfil. Valores fora do limite são corrigidos
# e o que não existe mais na campanha é ignorado.
static func ler(dados, campanha: Resource) -> Reference:
	if not dados is Dictionary or DadosCampanha.buscar(campanha.classes, dados.get("classe")) == null:
		return null
	var perfil: Reference = load("res://scripts/modelos/perfil.gd").new()
	perfil.classe = dados["classe"]
	perfil.moedas = _inteiro(dados.get("moedas"), MAXIMO_DE_MOEDAS)
	perfil.tempo = _numero(dados.get("tempo"))
	var pocoes_lidas = dados.get("pocoes")
	if pocoes_lidas is Dictionary:
		for item in campanha.itens:
			perfil.pocoes[item.id] = _inteiro(pocoes_lidas.get(item.id), item.maximo_no_estoque)
	var melhorias_lidas = dados.get("melhorias")
	if melhorias_lidas is Dictionary:
		for melhoria in campanha.melhorias:
			perfil.melhorias[melhoria.id] = _inteiro(melhorias_lidas.get(melhoria.id), melhoria.custos.size())
	var vencidos_lidos = dados.get("vencidos")
	if vencidos_lidos is Array:
		for estagio in campanha.estagios:
			if estagio.id in vencidos_lidos:
				perfil.vencidos.append(estagio.id)
	return perfil


static func _numero(valor) -> float:
	if (valor is float or valor is int) and not is_nan(valor) and not is_inf(valor):
		return max(0.0, valor)
	return 0.0


static func _inteiro(valor, maximo: int) -> int:
	return int(min(_numero(valor), maximo))
