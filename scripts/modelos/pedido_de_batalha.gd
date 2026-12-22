extends Reference
# Tudo o que a batalha precisa receber de quem a inicia.

var estagio: Resource # DadosEstagio
var protagonista: Resource # DadosClasse, com herói e nível quando vem da campanha
var aliados := [] # DadosClasse dos heróis que podem ser recrutados
var tropas := [] # DadosTropa, já com estrelas e desconto
var tudo_liberado := false # só na batalha de teste: ignora o nível das habilidades


# Sem `possiveis_aliados`, valem os do estágio, menos o próprio protagonista.
func _init(dados_do_estagio: Resource, escolhido: Resource = null, possiveis_aliados = null) -> void:
	estagio = dados_do_estagio
	tropas = estagio.recrutaveis
	protagonista = escolhido if escolhido != null else dados_do_estagio.heroi
	if possiveis_aliados != null:
		aliados = possiveis_aliados
		return
	for classe in estagio.herois:
		if classe.id != protagonista.id:
			aliados.append(classe)
