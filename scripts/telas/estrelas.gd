extends Control
# As estrelas do Tier atual: cheias as recebidas, só o contorno as que faltam.

const COR := Color(1.0, 0.82, 0.3)
const RAIO := 13.0

var _cheias := 0
var _total := 4


func mostrar(cheias: int, total: int) -> void:
	_cheias = cheias
	_total = total
	update()


func _draw() -> void:
	var passo := RAIO * 2.6
	var inicio := (rect_size.x - passo * (_total - 1)) / 2.0
	for i in _total:
		var centro := Vector2(inicio + i * passo, rect_size.y / 2.0)
		var pontos := PoolVector2Array()
		for p in 11:
			var raio: float = RAIO if p % 2 == 0 else RAIO * 0.45
			pontos.append(centro + Vector2(0, -raio).rotated(p * PI / 5.0))
		if i < _cheias:
			pontos.remove(10)
			draw_colored_polygon(pontos, COR)
		else:
			draw_polyline(pontos, COR.darkened(0.45), 1.5)
