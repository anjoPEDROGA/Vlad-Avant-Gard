extends SceneTree
# Gera o ícone provisório a partir do Guerreiro da arte provisória:
# icone.png, usado na janela, e icone.ico, aplicado ao .exe na exportação.

const ATLAS := "res://imagens/personagens/atlas_provisorio.png"
const PASTA := "res://imagens/interface/"
const CELULA := 128
const QUADRO := Vector2(4, 1) # Guerreiro parado
const TAMANHOS := [256, 64, 48, 32, 16]


func _init() -> void:
	var atlas := Image.new()
	atlas.load(ProjectSettings.globalize_path(ATLAS))
	atlas.convert(Image.FORMAT_RGBA8)
	var base := Image.new()
	base.create(CELULA, CELULA, false, Image.FORMAT_RGBA8)
	base.fill(Color("ffd966"))
	base.fill_rect(Rect2(6, 6, CELULA - 12, CELULA - 12), Color("2b3a67"))
	base.blend_rect(atlas, Rect2(QUADRO * CELULA, Vector2(CELULA, CELULA)), Vector2(0, 0))
	var imagens := []
	for tamanho in TAMANHOS:
		var copia: Image = base.duplicate()
		copia.resize(tamanho, tamanho, Image.INTERPOLATE_NEAREST if tamanho >= CELULA else Image.INTERPOLATE_LANCZOS)
		imagens.append(copia.save_png_to_buffer())
	base.save_png(ProjectSettings.globalize_path(PASTA + "icone.png"))
	# Formato ICO: cabeçalho, uma entrada de 16 bytes por imagem e os PNGs.
	var ico := StreamPeerBuffer.new()
	for valor in [0, 1, TAMANHOS.size()]:
		ico.put_u16(valor)
	var posicao := 6 + 16 * TAMANHOS.size()
	for i in TAMANHOS.size():
		for valor in [TAMANHOS[i] % 256, TAMANHOS[i] % 256, 0, 0]:
			ico.put_u8(valor)
		ico.put_u16(1)
		ico.put_u16(32)
		ico.put_u32(imagens[i].size())
		ico.put_u32(posicao)
		posicao += imagens[i].size()
	for imagem in imagens:
		ico.put_data(imagem)
	var arquivo := File.new()
	arquivo.open(PASTA + "icone.ico", File.WRITE)
	arquivo.store_buffer(ico.data_array)
	arquivo.close()
	quit()
