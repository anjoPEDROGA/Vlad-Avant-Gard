extends Reference
# Tudo o que a batalha devolve ao terminar.

const FORTALEZA_INIMIGA_DESTRUIDA := "fortaleza_inimiga_destruida"
const FORTALEZA_JOGADOR_DESTRUIDA := "fortaleza_jogador_destruida"
const HEROI_MORTO := "heroi_morto"
const ABANDONADA := "abandonada"

var vitoria := false
var motivo := ""
var duracao := 0.0 # segundos de batalha
var inimigos_eliminados := 0
var pocoes_usadas := {} # id do item: quantidade
var ultimates_usadas := 0 # pelo protagonista
