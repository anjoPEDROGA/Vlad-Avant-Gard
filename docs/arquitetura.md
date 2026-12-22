# Arquitetura

## O que já existe

| Item | Local |
|---|---|
| Configuração do projeto | `project.godot` |
| Tela técnica, com F11 para tela cheia | `cenas/telas/inicial.tscn`, `scripts/telas/inicial.gd` |
| Benchmark, isolado do jogo | `testes/benchmark/` |

Todo o restante deste documento é **planejado** e ainda não foi implementado.

## Camadas planejadas

| Camada | Responsabilidade | Local |
|---|---|---|
| Telas | Exibir informações e receber comandos | `cenas/telas`, `cenas/interface`, `scripts/telas` |
| Serviços globais | Estado que sobrevive à troca de tela | `scripts/servicos` |
| Batalha | Simulação do combate | `cenas/batalha`, `scripts/batalha` |
| Modelos | Estruturas de dados sem dependência de tela | `scripts/modelos` |
| Dados | Definições de conteúdo, somente leitura durante o jogo | `dados/` |

## Regras de comunicação

- Uma camada chama diretamente as que estão abaixo dela. Para cima, avisa por sinais.
- Campanha e batalha trocam apenas dois objetos: `PedidoDeBatalha`, na entrada, e `ResultadoDaBatalha`, na saída. Assim, a batalha pode ser testada sem campanha.

## Decisões que a arquitetura precisa suportar

- **Habilidades:** lista de tamanho variável por classe. Serão 4 ou mais, com 2 implementadas primeiro.
- **Limite de unidades:** valor de configuração, nunca constante no código.
- **Derrota:** condições definidas por estágio. A morte do herói é uma delas e pode ser desligada.
- **IA:** heróis aliados e soldados decidem sozinhos, sem depender dos comandos do jogador.
- **Moedas:** o ouro da batalha e as moedas permanentes da campanha são valores separados.

## Restrições técnicas

- Somente GLES2: nada de GLES3, Vulkan ou Godot 4.
- Framebuffer "2D Without Sampling": reduz memória de vídeo, mas impede ler a tela em shaders (`SCREEN_TEXTURE`).
- Sem MSAA e sem luzes 2D.
- Unidades que aparecem juntas devem compartilhar a mesma textura (atlas), para o Godot agrupar os desenhos.
- `docs/` e os resultados do benchmark têm `.gdignore`. Sem isso, o Godot importaria os CSVs como traduções.
