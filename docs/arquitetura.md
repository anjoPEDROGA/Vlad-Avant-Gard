# Arquitetura

## O que já existe

| Item | Local |
|---|---|
| Configuração do projeto | `project.godot` |
| Tela principal: menu | `cenas/telas/menu.tscn`, `scripts/telas/menu.gd` |
| Campanha e suas cinco abas | `cenas/telas/campanha.tscn`, `cenas/interface/aba_*.tscn`, `scripts/telas/` |
| Carregamento | `cenas/telas/carregamento.tscn`, `scripts/telas/carregamento.gd` |
| Batalha da campanha, pausa e resultado | `cenas/telas/batalha_campanha.tscn`, `cenas/interface/pausa.tscn`, `cenas/interface/resultado.tscn` |
| Serviços globais | `scripts/servicos/` |
| Tela técnica, fora do menu | `cenas/telas/inicial.tscn`, `scripts/telas/inicial.gd` |
| F11 para tela cheia, em qualquer tela | `scripts/servicos/janela.gd` |
| Batalha de teste, fora do menu, e HUD | `cenas/telas/tela_batalha.tscn`, `cenas/interface/hud_batalha.tscn`, `scripts/telas/` |
| Batalha | `cenas/batalha/batalha.tscn`, `scripts/batalha/` |
| Escolha de classe | `cenas/interface/escolha_de_classe.tscn`, `scripts/telas/escolha_de_classe.gd` |
| Estrutura dos dados | `scripts/modelos/` |
| Dados | `dados/classes/`, `dados/habilidades/`, `dados/itens/`, `dados/unidades/`, `dados/elites/`, `dados/estagios/`, `dados/herois/`, `dados/lore/`; `dados/regras.tres` tem as regras do jogo inteiro (conversão de unidades, K, escala, Mana, ouro); `dados/campanha.tres` reúne o que a campanha usa |
| Arte provisória, gerada por script | `ferramentas/gerar_arte_provisoria.gd` |
| Testes funcionais | `testes/funcionais/` |
| Benchmarks, isolados do jogo | `testes/benchmark/`, `testes/benchmark_ia/` |

Equipamentos e música ainda não existem.

## Campanha

Fluxo: Menu > Campanha > Carregamento > Batalha > Resultado > Campanha.

| Arquivo em `scripts/servicos/` | Responsabilidade |
|---|---|
| `salvamento.gd` | Lê e grava os três espaços |
| `configuracoes.gd` | Tela cheia, vsync e volumes, em `config.cfg` |
| `navegacao.gd` | Troca de telas |
| `campanha.gd` | Regras sobre o perfil ativo: estágios, protagonista, XP, aprimoramentos, pedido e resultado |
| `janela.gd` | F11 |
| `audio.gd` | Sons e volumes |

- **Fonte única:** o perfil (`scripts/modelos/perfil.gd`) fica em `campanha.gd`. As telas leem dele a cada sinal `alterada` e não guardam cópia.
- **Herói e classe:** a classe é o padrão. `scripts/modelos/dados_heroi.gd` diz quem é o herói e no que difere dele. `em_batalha(nivel, aprimoramentos)` devolve uma cópia pronta para a batalha e para as telas; os dados originais não mudam.
- **Progresso:** o perfil guarda, por herói, a XP total e o nível de cada habilidade. O nível é sempre calculado da XP, para os dois nunca discordarem.
- **Tropas:** o perfil guarda, por categoria, o total de estrelas (0 a 9) e quantos descontos foram comprados. Tier e bônus são calculados desse total. `tropa.evoluida(estrelas, desconto)` devolve a cópia que vai para a batalha.
- **Chefes:** o perfil guarda o `id` de cada um já vencido. É isso que impede a segunda estrela.
- **Regras de XP e moedas:** ficam em `scripts/modelos/dados_regras.gd`, com os números em `dados/regras.tres`.
- **Recompensa uma única vez:** só o pedido aberto rende. O resultado é aplicado e gravado antes de o painel aparecer.

**Gravação:** escreve em `espaco_N.tmp`, confere lendo de volta, renomeia o atual para `espaco_N.bak` e troca. A leitura tenta, em ordem, o principal, o temporário e a cópia. Valores fora do limite são corrigidos ao ler. Ao gravar por cima de um arquivo ilegível, ele vira `espaco_N.preservado-*`. Ao mudar o formato, aumente `VERSAO` e acrescente um passo em `scripts/modelos/migracao.gd`. A versão atual é a 4, e as conversões são encadeadas (1 para 2, 2 para 3, 3 para 4). Um arquivo antigo é convertido ao ler, sem ser alterado; na primeira gravação, o original vira `espaco_N.versao1-*`, `versao2-*` ou `versao3-*`.

**Para criar um herói:** crie um arquivo em `dados/herois/`, com `id` único, e inclua-o em `herois`, em `dados/campanha.tres`. Com `inicial` ligado, ele já vem liberado. As telas mostram quatro; mais do que isso pede ajuste no seletor.

**Para criar uma poção:** crie um arquivo em `dados/itens/` e inclua-o em `pocoes`, nos estágios. **Para criar um estágio da campanha:** crie o arquivo em `dados/estagios/`, com `id` único, e inclua-o em `estagios`. O mapa hoje tem posição para cinco. Não mude um `id` já usado: ele está nos salvamentos.

## Áudio

- `audio.gd` ouve sinais e ninguém o chama. Botões e telas de batalha são reconhecidos quando entram na cena. A batalha só avisa o que aconteceu, por `registro.acontecimento(tipo, x)`, e nada na simulação depende disso.
- Os sons e suas regras ficam em `dados/sons/sons.tres`: volume, intervalo mínimo entre repetições, cópias simultâneas e prioridade.
- São 16 vozes. Com todas ocupadas, um som mais importante toma a voz do menos importante; os demais são descartados. Um limitador segura o pico.
- O que acontece fora da tela toca 10 dB mais baixo.
- Sem dispositivo de áudio, o Godot usa um driver mudo e o jogo segue igual.
- `ferramentas/gerar_sons_provisorios.gd` cria os 32 arquivos por síntese.

**Para criar um som:** ponha o arquivo em `audio/efeitos/` e uma entrada em `dados/sons/sons.tres`. Uma habilidade usa o som indicado no campo `som`.

## Exportação

- `export_presets.cfg` tem duas predefinições: `Windows`, o jogo, sem testes, benchmarks, ferramentas, documentos nem telas técnicas; e `Teste`, com os benchmarks.
- `ferramentas/exportar.ps1` aplica o ícone em uma cópia do modelo oficial, com funções do próprio Windows, e exporta um arquivo único.
- `testes/executavel/` dirige o `.exe` com scripts de fora do pacote e com `APPDATA` apontando para uma pasta temporária.

**Testes:** `--pasta-dados=<pasta>` muda onde ficam salvamentos e configurações.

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
| `recrutamento.gd` | Verifica ouro, limites, espera e fim da batalha antes de criar tropa ou herói aliado |
| `origem.gd` | Retrato do atacante no instante do golpe e **a fórmula de dano**; devolve a ele a carga da Ultimate |
| `habilidades.gd` | Habilidades de uma unidade: recargas, Mana e barra da Ultimate |
| `executor.gd` | Encontra os alvos de um ataque ou habilidade e aplica os efeitos |
| `efeitos_ativos.gd` | DEF, proteção, lentidão, provocação e escudo em vigor em uma unidade |
| `projeteis.gd` | Projéteis reaproveitados |
| `pocoes.gd` | Preço, recarga e limite das poções |
| `visuais.gd` | Marcas de área das habilidades, só exibição |
| `comandante_inimigo.gd` | Ouro do inimigo e compra das tropas da composição e dos elites |
| `controle_curandeiro.gd` | IA do Curandeiro: cura e fica atrás da linha |
| `controle_chefe.gd` | IA do chefe: a comum mais a investida anunciada |
| `entrada_do_chefe.gd` | Quando o chefe entra e quando a fortaleza é liberada |
| `aviso_de_trajeto.gd` | Faixa no chão da investida, só exibição |
| `barra_vida.gd`, `camera_batalha.gd` | Exibição |

- A simulação avança por `batalha.avancar(delta)`. O jogo chama a cada quadro e os testes chamam com passo fixo de 1/60 s.
- Os dados usam as unidades do documento de Ph (alcance, movimento, ataques por segundo). `unidade.configurar()` converte para pixels e aplica nível e escala uma única vez. A batalha usa só os campos da unidade.
- Ordem ao receber um golpe: DEF, proteção (Muralha), escudo, vida.
- Não há física da engine: distância e alcance são contas no eixo horizontal.
- A IA escolhe alvo e fileira 5 vezes por segundo, em instantes diferentes para cada unidade, e anda a cada quadro.
- O HUD só escuta sinais e emite pedidos.
- Reiniciar cria outra instância da batalha, para nenhum estado antigo sobreviver.
- Perto das fortalezas, cada fileira é desenhada um pouco à frente da de trás. Só o desenho muda (`Sprite.offset`): posição, alcance e resultado são os mesmos.
- O HUD anota as mudanças e se atualiza no máximo uma vez por quadro.
- Projéteis e marcas de área são reaproveitados (pooling), com quantidade fixa por batalha.
- **Unidades não são reaproveitadas:** elas surgem poucas por vez. Só vale rever se o benchmark com IA apontar custo na criação.

**Para criar um estágio:** copie `dados/estagios/estagio_teste.tres`, mude os valores e indique o arquivo no campo `estagio` da tela de batalha. O limite de unidades é `limite_unidades`, definido só ali.

**Para criar um elite:** crie um arquivo em `dados/elites/` com a tropa e a característica, e inclua-o em `elites`, no estágio. `elite_a_cada` diz a cada quantas compras vem um.

**Para criar um chefe:** crie um arquivo em `dados/unidades/` com o script `dados_chefe.gd` e `id` único, e indique-o no campo `chefe` do estágio. Outra mecânica pede outro controle em `scripts/batalha/`.

**Dificuldade:** `dificuldade_fortaleza`, `dificuldade_ouro` e `dificuldade_ataque`, em cada estágio.

**Para criar uma classe:** crie um arquivo em `dados/classes/` com atributos e habilidades e um herói que a use. Todas usam a mesma cena e o mesmo script. O desenho precisa de linhas próprias no atlas.

**Para criar uma habilidade:** crie um arquivo em `dados/habilidades/` com forma, lado atingido, alcance, raio, Mana, recarga e lista de efeitos, e inclua-o na classe. O HUD cria um botão para cada uma, mas só há teclas para quatro.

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

- **Habilidades:** lista de tamanho variável por classe. Hoje há 4 por classe; a última é a Ultimate.
- **Limite de unidades:** valor de configuração, nunca constante no código.
- **Derrota:** condições definidas por estágio. A morte do herói é uma delas e pode ser desligada.
- **IA:** heróis aliados e tropas decidem sozinhos, sem depender dos comandos do jogador.
- **Moedas:** o ouro da batalha e as moedas permanentes da campanha são valores separados.

## Restrições técnicas

- Somente GLES2: nada de GLES3, Vulkan ou Godot 4.
- Framebuffer "2D Without Sampling": reduz memória de vídeo, mas impede ler a tela em shaders (`SCREEN_TEXTURE`).
- Sem MSAA e sem luzes 2D.
- Unidades que aparecem juntas devem compartilhar a mesma textura (atlas), para o Godot agrupar os desenhos.
- `docs/` e os resultados do benchmark têm `.gdignore`. Sem isso, o Godot importaria os CSVs como traduções.
