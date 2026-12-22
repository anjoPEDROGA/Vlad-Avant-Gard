extends Node2D
# Projéteis reaproveitados. A quantidade é fixa e vem do estágio.
# Movem-se na horizontal; a altura é só aparência, como as fileiras.

var _registro: Reference
var _visuais: Node2D
var _largura_campo := 0.0
var _livres := []
var _ativos := [] # dicionários


func configurar(quantidade: int, atlas: Texture, registro: Reference, visuais: Node2D, largura_campo: float) -> void:
	_registro = registro
	_visuais = visuais
	_largura_campo = largura_campo
	for _i in quantidade:
		var sprite := Sprite.new()
		sprite.texture = atlas
		sprite.region_enabled = true
		sprite.visible = false
		add_child(sprite)
		_livres.append(sprite)


func quantidade_ativa() -> int:
	return _ativos.size()


# `golpe`: multiplicador do ataque básico, ou 0 se só os efeitos contam.
# `raio`: da explosão, em pixels; 0 atinge só quem foi tocado.
func disparar(de: Node2D, alvo: Node2D, dados: Resource, alcance: float, origem: Reference, golpe: float, efeitos: Array, raio: float) -> bool:
	if _livres.empty():
		return false
	var sprite: Sprite = _livres.pop_back()
	sprite.region_rect = dados.regiao
	sprite.scale = Vector2(dados.escala, dados.escala)
	sprite.modulate = dados.cor
	sprite.flip_h = de.direcao < 0.0
	# Sai de trás do centro para acertar também quem está colado.
	sprite.position = Vector2(de.position.x - de.direcao * 8.0, de.position.y)
	sprite.visible = true
	_ativos.append({
		"sprite": sprite, "dados": dados, "lado": de.lado, "direcao": de.direcao,
		"y": alvo.position.y if alvo != null else de.position.y,
		"restante": alcance, "origem": origem, "golpe": golpe, "efeitos": efeitos, "raio": raio, "atingidos": [],
	})
	return true


func avancar(delta: float) -> void:
	for projetil in _ativos.duplicate():
		if not projetil.sprite.visible: # a batalha acabou durante este passo
			return
		_mover(projetil, delta)


func _mover(projetil: Dictionary, delta: float) -> void:
	var sprite: Sprite = projetil.sprite
	var passo: float = min(projetil.dados.velocidade * delta, projetil.restante)
	var antes := sprite.position.x
	sprite.position.x += projetil.direcao * passo
	sprite.position.y = move_toward(sprite.position.y, projetil.y, 160.0 * delta)
	projetil.restante -= passo
	for alvo in _no_caminho(projetil, antes, sprite.position.x):
		projetil.atingidos.append(alvo)
		_atingir(projetil, alvo)
		if not sprite.visible:
			return
		if not projetil.dados.atravessa or alvo == _registro.fortalezas[alvo.lado]:
			_recolher(projetil)
			return
	if projetil.restante <= 0.0 or sprite.position.x < 0.0 or sprite.position.x > _largura_campo:
		_recolher(projetil)


# Adversários tocados neste passo, do mais perto para o mais longe.
func _no_caminho(projetil: Dictionary, antes: float, agora: float) -> Array:
	var esquerda: float = min(antes, agora)
	var direita: float = max(antes, agora)
	var tocados := []
	for alvo in _registro.combatentes_na_area(1 - projetil.lado, (esquerda + direita) / 2.0, (direita - esquerda) / 2.0, true):
		if not alvo in projetil.atingidos:
			tocados.append(alvo)
	if tocados.size() > 1:
		tocados.sort_custom(self, "_mais_a_esquerda" if projetil.direcao > 0.0 else "_mais_a_direita")
	return tocados


func _mais_a_esquerda(a: Node2D, b: Node2D) -> bool:
	return a.position.x - a.meia_largura < b.position.x - b.meia_largura


func _mais_a_direita(a: Node2D, b: Node2D) -> bool:
	return a.position.x + a.meia_largura > b.position.x + b.meia_largura


func _atingir(projetil: Dictionary, alvo: Node2D) -> void:
	_registro.emit_signal("acontecimento", "impacto", projetil.sprite.position.x)
	var alvos := [alvo]
	if projetil.raio > 0.0:
		var x: float = projetil.sprite.position.x
		alvos = _registro.combatentes_na_area(1 - projetil.lado, x, projetil.raio, true)
		_visuais.area(Vector2(x, projetil.sprite.position.y + 20.0), projetil.raio, projetil.dados.cor)
		projetil.origem.atingiu_em_area(_registro.so_unidades(alvos))
	for atingido in alvos:
		if projetil.golpe > 0.0:
			atingido.receber_golpe(projetil.origem, projetil.golpe)
		for efeito in projetil.efeitos:
			atingido.aplicar_efeito(efeito, projetil.origem)


func _recolher(projetil: Dictionary) -> void:
	projetil.sprite.visible = false
	_ativos.erase(projetil)
	_livres.append(projetil.sprite)


func limpar() -> void:
	for projetil in _ativos.duplicate():
		_recolher(projetil)
