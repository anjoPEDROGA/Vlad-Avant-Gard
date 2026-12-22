# Alterações

## Fase 1 (executada em 21/12/2026, aguardando aprovação)

### Adicionado
- `project.godot` para o Godot 3.6.3: GLES2, 1366x768, esticamento "2d" com proporção preservada, vsync e batching ligados.
- Estrutura modular de pastas. As que ainda não têm conteúdo guardam só um `.gitkeep`.
- Tela técnica `cenas/telas/inicial.tscn`, com F11 para alternar janela e tela cheia. Não é o menu do jogo.
- Benchmark independente em `testes/benchmark/`, com arte provisória gerada por script.
- `README.md`, `ROADMAP.md`, `CHANGELOG.md` e documentos em `docs/`.

### Medido
- 32, 48 e 64 unidades em tela cheia e 64 em janela, sem quadros acima de 33,3 ms. Detalhes em `docs/desempenho.md`.
- Ph não notou piscadas nem falhas de imagem em nenhum dos testes (relato de 21/12/2026).

### Observação
- Ao abrir o projeto, o editor reescreveu `project.godot` e omitiu os valores iguais ao padrão (janela redimensionável, vsync, batching e MSAA desligado). Eles continuam valendo.

### Preservado
- `readme0.txt` e `readme1.txt`, sem alterações. Cópia feita antes da fase em `C:\Vlad-Avant-Gard-backup-20261221-2213`.
