# Alterações

## Fase 2 (executada em 21/12/2026)

### Adicionado
- Primeira batalha jogável: herói controlado pelo teclado, soldado e inimigo com IA própria, duas fortalezas, ouro, recrutamento, vitória, derrota e reinício.
- Dados de unidades e do estágio de teste em `dados/`.
- HUD provisório e botão "Iniciar batalha de teste" na tela técnica.
- Arte provisória original, gerada por `ferramentas/gerar_arte_provisoria.gd`.
- Testes funcionais em `testes/funcionais/`: os 18 exigidos e 3 extras (multidão, partida completa e derrota por inatividade).
- Benchmark com IA e combate em `testes/benchmark_ia/`.

### Medido
- 32, 48 e 64 unidades com IA e combate: 59,69 FPS com vsync, igual à Fase 1, com mais uso de processador. Detalhes em `docs/desempenho.md`.
- Ph jogou a batalha e relatou que tudo funciona bem e que está fácil.

### Decidido
- A morte do herói encerra a batalha com derrota.

### Alterado
- O F11 passou da tela técnica para o serviço `scripts/servicos/janela.gd`, porque agora duas telas precisam dele.

### Corrigido durante a fase
- Unidades na fila da fortaleza ficavam paradas ou se sobrepunham. Agora quem ataca encosta na fortaleza e a troca de fileira só acontece com espaço livre.
- O alcance do herói era menor que o dos inimigos, e ele apanhava sem poder responder.
- Parte do céu não era desenhada.

## Fase 1 (concluída e aprovada em 21/12/2026)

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
