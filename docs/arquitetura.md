# Arquitetura

## O que já existe

| Item | Local |
|---|---|
| Configuração do projeto | `project.godot` |
| Tela técnica, com o botão da batalha de teste | `cenas/telas/inicial.tscn`, `scripts/telas/inicial.gd` |
| F11 para tela cheia, em qualquer tela | `scripts/servicos/janela.gd` |
| Tela da batalha e HUD | `cenas/telas/tela_batalha.tscn`, `cenas/interface/hud_batalha.tscn`, `scripts/telas/` |
| Batalha | `cenas/batalha/batalha.tscn`, `scripts/batalha/` |
| Escolha de classe | `cenas/interface/escolha_de_classe.tscn`, `scripts/telas/escolha_de_classe.gd` |
| Estrutura dos dados | `scripts/modelos/` |
| Dados | `dados/classes/`, `dados/habilidades/`, `dados/itens/`, `dados/unidades/`, `dados/estagios/` |
| Arte provisória, gerada por script | `ferramentas/gerar_arte_provisoria.gd` |
| Testes funcionais | `testes/funcionais/` |
| Benchmarks, isolados do jogo | `testes/benchmark/`, `testes/benchmark_ia/` |

Campanha, loja, equipamentos, progressão e salvamento são **planejados** e ainda não existem.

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
| `recrutamento.gd` | Verifica ouro, limites, espera e fim da batalha antes de criar soldado ou herói aliado |
| `habilidades.gd` | Lista de habilidades de uma unidade e suas recargas |
| `executor.gd` | Encontra os alvos de um ataque ou habilidade e aplica os efeitos |
| `efeitos_ativos.gd` | Reforço, lentidão e escudo em vigor em uma unidade |
| `projeteis.gd` | Projéteis reaproveitados |
| `pocoes.gd` | Quantidade e uso das poções |
| `visuais.gd` | Marcas de área das habilidades, só exibição |
| `gerador_inimigos.gd` | Ondas de inimigos |
| `barra_vida.gd`, `camera_batalha.gd` | Exibição |

- A simulação avança por `batalha.avancar(delta)`. O jogo chama a cada quadro e os testes chamam com passo fixo de 1/60 s.
- Não há física da engine: distância e alcance são contas no eixo horizontal.
- A IA escolhe alvo e fileira 5 vezes por segundo, em instantes diferentes para cada unidade, e anda a cada quadro.
- O HUD só escuta sinais e emite pedidos.
- Reiniciar cria outra instância da batalha, para nenhum estado antigo sobreviver.
- O HUD anota as mudanças e se atualiza no máximo uma vez por quadro.
- Projéteis e marcas de área são reaproveitados (pooling), com quantidade fixa por batalha.
- **Unidades não são reaproveitadas:** elas surgem poucas por vez. Só vale rever se o benchmark com IA apontar custo na criação.

**Para criar um estágio:** copie `dados/estagios/estagio_teste.tres`, mude os valores e indique o arquivo no campo `estagio` da tela de batalha. O limite de unidades é `limite_unidades`, definido só ali.

**Para criar uma classe:** crie um arquivo em `dados/classes/` com atributos e habilidades e inclua-o em `herois`, no estágio. Todas usam a mesma cena e o mesmo script. O desenho precisa de linhas próprias no atlas.

**Para criar uma habilidade:** crie um arquivo em `dados/habilidades/` com forma (em volta, à frente ou projétil), lado atingido, alcance, recarga e lista de efeitos, e inclua-o na classe. O HUD cria um botão para cada uma, mas só há teclas para quatro.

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

- **Habilidades:** lista de tamanho variável por classe. Serão 4 ou mais; hoje há 2 por classe, e o sistema foi testado com 4.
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
