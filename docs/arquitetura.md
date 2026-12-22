# Arquitetura

## O que já existe

| Item | Local |
|---|---|
| Configuração do projeto | `project.godot` |
| Tela técnica, com o botão da batalha de teste | `cenas/telas/inicial.tscn`, `scripts/telas/inicial.gd` |
| F11 para tela cheia, em qualquer tela | `scripts/servicos/janela.gd` |
| Tela da batalha e HUD | `cenas/telas/tela_batalha.tscn`, `cenas/interface/hud_batalha.tscn`, `scripts/telas/` |
| Batalha | `cenas/batalha/batalha.tscn`, `scripts/batalha/` |
| Dados de unidades e estágio | `scripts/modelos/`, `dados/unidades/`, `dados/estagios/` |
| Arte provisória, gerada por script | `ferramentas/gerar_arte_provisoria.gd` |
| Testes funcionais | `testes/funcionais/` |
| Benchmarks, isolados do jogo | `testes/benchmark/`, `testes/benchmark_ia/` |

Campanha, habilidades, itens, loja e salvamento são **planejados** e ainda não existem.

## Batalha

| Arquivo em `scripts/batalha/` | Responsabilidade |
|---|---|
| `batalha.gd` | Monta o campo, avança a simulação e decide o fim |
| `combatente.gd` | Vida, lado e dano; recusa dano do próprio lado |
| `fortaleza.gd` | Combatente parado, com estado destruído |
| `unidade.gd` | Movimento, ataque com intervalo e animação de morte |
| `controle_heroi.gd` / `controle_ia.gd` | Quem decide pela unidade: teclado ou IA |
| `registro_combatentes.gd` | Quem está vivo, busca de alvo, filas e contagem |
| `economia.gd` | Ouro da batalha |
| `recrutamento.gd` | Verifica ouro, limite e fim da batalha antes de criar o soldado |
| `gerador_inimigos.gd` | Ondas de inimigos |
| `barra_vida.gd`, `camera_batalha.gd` | Exibição |

- A simulação avança por `batalha.avancar(delta)`. O jogo chama a cada quadro e os testes chamam com passo fixo de 1/60 s.
- Não há física da engine: distância e alcance são contas no eixo horizontal.
- A IA escolhe alvo e fileira 5 vezes por segundo, em instantes diferentes para cada unidade, e anda a cada quadro.
- O HUD só escuta sinais e emite pedidos.
- Reiniciar cria outra instância da batalha, para nenhum estado antigo sobreviver.
- **Sem reaproveitamento de unidades (pooling):** elas surgem poucas por vez. Só vale rever se o benchmark com IA apontar custo na criação.

**Para criar um estágio:** copie `dados/estagios/estagio_teste.tres`, mude os valores e indique o arquivo no campo `estagio` da tela de batalha. O limite de unidades é `limite_unidades`, definido só ali.

## Camadas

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
