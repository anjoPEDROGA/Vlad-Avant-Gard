extends Reference
# Traduz as ações do Input Map em movimento e ataque do herói.
# Segurar o ataque continua atacando. O golpe acerta quem está à frente:
# primeiro uma unidade; sem nenhuma no alcance, a fortaleza.


func decidir(unidade: Node2D, delta: float) -> void:
	var movimento := Input.get_action_strength("heroi_direita") - Input.get_action_strength("heroi_esquerda")
	if Input.is_action_pressed("heroi_atacar"):
		if movimento != 0.0:
			unidade.virar(movimento)
		if unidade.atacar(_alvo_a_frente(unidade)):
			return
	if movimento != 0.0:
		unidade.mover(movimento, delta)
	else:
		unidade.parar()


func _alvo_a_frente(unidade: Node2D) -> Node2D:
	var alvo: Node2D = unidade.registro.oponente_mais_proximo(unidade, unidade.dados.alcance, unidade.direcao)
	if alvo != null:
		return alvo
	var fortaleza: Node2D = unidade.registro.fortaleza_adversaria(unidade.lado)
	if fortaleza.vivo and unidade.alcanca(fortaleza) \
			and (fortaleza.position.x - unidade.position.x) * unidade.direcao > 0.0:
		return fortaleza
	return null
