# Desempenho

**Resultado:** com o combate completo e som (Fase 5), 32, 48 e 64 unidades rodaram a 59,69, 59,30 e 59,33 FPS em média, com vsync e tela cheia. Nenhum quadro passou de 33,3 ms. **Limite recomendado: 64 unidades.**

## Metas

60 FPS como objetivo e 30 FPS como mínimo aceitável em situações pesadas.

## Metodologia

- Cada unidade tem script próprio, anda em vaivém, alterna caminhada e ataque a 10 quadros por segundo e tem uma barra de vida que varia.
- Há 1 projétil reaproveitado para cada 4 unidades e três camadas de fundo de 1366x768.
- Todas as unidades ficam visíveis ao mesmo tempo e usam o mesmo atlas de 1024x1024. A semente aleatória é fixa.
- O início de cada execução é descartado como aquecimento: 5 s no teste curto e 15 s nos longos.
- O tempo de cada quadro é medido com `OS.get_ticks_usec()` e só é gravado no fim.
- **FPS médio** é o total de quadros dividido pelo tempo. **Menor e maior FPS** são de janelas de 1 segundo.
- Memória e CPU são medidas de fora do processo, em intervalos de 5 s no teste curto e 10 s nos longos. A primeira amostra, que inclui a carga, fica fora do resumo.
- **Memória física** é a RAM em uso (WorkingSet64). **Memória reservada** é o que o processo pediu ao Windows (PrivateMemorySize64) e não equivale à RAM em uso.
- A CPU é dada em porcentagem de um núcleo lógico.

## Fase 1: teste curto, 21/12/2026

20 s medidos por configuração, em janela, vsync ligado, na tomada, plano "Alto desempenho". Condições não controladas: o editor do Godot, o Steam e o Claude estavam abertos. Serve para validar o benchmark, não para decidir o limite.

| Unidades | FPS médio | Menor | Maior | p99 (ms) | Pior quadro (ms) | Física máx. (MB) | Reservada máx. (MB) | CPU |
|---|---|---|---|---|---|---|---|---|
| 32 | 59,56 | 59,30 | 59,69 | 17,36 | 17,69 | 235,6 | 505,4 | 11,6% |
| 48 | 59,40 | 59,21 | 59,66 | 17,36 | 17,70 | 235,7 | 505,4 | 11,8% |
| 64 | 59,22 | 58,97 | 59,69 | 17,32 | 17,66 | 235,8 | 505,5 | 12,2% |

Nenhum quadro passou de 33,3 ms. Foram 5 draw calls nas três configurações. A área real foi 1366x749, porque a barra de título ocupa parte da tela.

## Fase 1: testes principais, 21/12/2026, das 22h22 às 22h38

**Condições:** computador de referência, na tomada, plano "Alto desempenho", navegadores e editor do Godot fechados. O Steam e o Claude ficaram abertos. Havia de 2.701 a 2.832 MB livres antes de cada teste. Um processo por vez, com 15 s de aquecimento descartados e 30 s de pausa entre os testes.

A duração foi reduzida de 5 para 2,5 minutos por configuração a pedido de Ph, com uma só rodada.

### Quadros

| # | Unidades | Modo | Vsync | Duração | FPS médio | Menor | Maior | p95 (ms) | p99 (ms) | Pior (ms) | Acima de 33,3 ms |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 32 | Tela cheia, 1366x768 | Sim | 150 s | 59,69 | 59,51 | 59,83 | 17,28 | 17,50 | 17,74 | 0 |
| 2 | 48 | Tela cheia, 1366x768 | Sim | 150 s | 59,69 | 59,68 | 59,69 | 16,87 | 16,91 | 17,21 | 0 |
| 3 | 64 | Tela cheia, 1366x768 | Sim | 150 s | 59,69 | 59,68 | 59,70 | 16,86 | 16,90 | 17,13 | 0 |
| 4 | 32 | Tela cheia, 1366x768 | Não | 60 s | 227,97 | 225,86 | 228,81 | 4,70 | 4,94 | 14,88 | 0 |
| 5 | 48 | Tela cheia, 1366x768 | Não | 60 s | 220,01 | 217,19 | 221,56 | 4,89 | 5,19 | 14,62 | 0 |
| 6 | 64 | Tela cheia, 1366x768 | Não | 60 s | 211,64 | 210,35 | 212,94 | 5,07 | 5,37 | 15,52 | 0 |
| 7 | 64 | Janela, 1366x749 | Sim | 60 s | 59,69 | 59,59 | 59,80 | 17,20 | 17,49 | 18,05 | 0 |

### Memória, CPU e estabilidade

| # | Física média / máx. (MB) | Reservada média / máx. (MB) | CPU (de um núcleo lógico) | Sem resposta | Erros |
|---|---|---|---|---|---|
| 1 | 208,7 / 209,8 | 497,5 / 498,5 | 10,6% | 0 | 0 |
| 2 | 205,7 / 206,6 | 497,8 / 498,6 | 8,2% | 0 | 0 |
| 3 | 206,2 / 207,1 | 498,3 / 499,3 | 9,4% | 0 | 0 |
| 4 | 207,5 / 211,5 | 499,2 / 503,1 | 32,1% | 0 | 0 |
| 5 | 207,6 / 211,6 | 499,0 / 503,0 | 34,3% | 0 | 0 |
| 6 | 207,1 / 207,8 | 498,4 / 499,1 | 35,9% | 0 | 0 |
| 7 | 213,0 / 213,6 | 500,3 / 500,9 | 11,6% | 0 | 0 |

Foram 5 draw calls em todas as execuções, e todas terminaram com código 0. Os dados brutos estão em `testes/benchmark/resultados/20261221-2222-longa/`. A pasta `20261221-2219-longa-interrompida` é de uma série cancelada para reduzir a duração e não tem medições.

## Fase 1: leitura dos resultados

- Com vsync, o FPS ficou preso em 59,69 nas três quantidades. Isso indica o limite da tela, não da placa. A meta de 60 FPS foi atingida na prática, embora o número medido fique 0,31 abaixo.
- Sem vsync, o quadro médio foi de 4,39 ms com 32 unidades e 4,72 ms com 64. Dobrar as unidades acrescentou cerca de 0,34 ms. A 60 FPS há 16,67 ms por quadro.

## Fase 1: recomendação

Começar com **64 unidades simultâneas, somando os dois lados**, como valor de configuração, e não como limite permanente. Não foram testadas quantidades acima de 64. O valor deve ser medido de novo quando houver IA, efeitos e arte mais próxima da final.

## Fase 1: limitações

- Com vsync ligado, o teto é a taxa da tela: 60 FPS. A folga só aparece nos testes sem vsync.
- O executável do editor é uma versão de depuração, em geral mais lenta que a exportada.
- Não há IA, física, efeitos nem áudio. Uma batalha real será mais pesada.
- Uma só rodada de 2,5 minutos por configuração não permite concluir como o aquecimento do computador afeta o desempenho em sessões longas. Temperatura não foi medida.
- Piscadas e falhas visuais: Ph não notou nenhuma durante os testes (relato de 21/12/2026). É uma observação a olho, não uma medição. Uma captura com 64 unidades também foi conferida e estava correta.

## Fase 2: benchmark com IA e combate, 21/12/2026, das 23h21 às 23h26

**Cenário:** a batalha real, com IA, ataques, dano, mortes, HUD e herói lutando sozinho. O total de unidades fica constante: quem morre é reposto no quadro seguinte. Código em `testes/benchmark_ia/`.

**Condições:** computador de referência, na tomada, plano "Alto desempenho", tela cheia em 1366x768, um processo por vez. Havia de 2.736 a 2.840 MB livres antes de cada teste. O Steam, o Claude e processos do Microsoft Edge em segundo plano, sem janela, ficaram abertos.

**Diferenças de método em relação à Fase 1:**
- Duração menor, a pedido de Ph: 40 s com vsync e 25 s sem, contra 150 s e 60 s. Aquecimento de 8 s, contra 15 s, e pausa de 5 s, contra 30 s. A série inteira levou 280 s.
- Soldados e inimigos com 40 de vida, só no benchmark, para haver mais mortes e reposições em pouco tempo. Os dados do jogo não mudaram.
- Arte, fundo e tamanho das figuras são outros. Por isso o custo de desenho das duas fases não é o mesmo.
- Não foi repetido o teste em janela.

### Fase 1 x Fase 2

| Unidades | Vsync | Fase | FPS médio | Menor | Maior | p99 (ms) | Pior (ms) | Física máx. (MB) | Reservada máx. (MB) | CPU de um núcleo |
|---|---|---|---|---|---|---|---|---|---|---|
| 32 | Sim | 1 | 59,69 | 59,51 | 59,83 | 17,50 | 17,74 | 209,8 | 498,5 | 10,6% |
| 32 | Sim | 2 | 59,69 | 59,67 | 59,70 | 16,90 | 17,14 | 227,2 | 516,4 | 19,5% |
| 48 | Sim | 1 | 59,69 | 59,68 | 59,69 | 16,91 | 17,21 | 206,6 | 498,6 | 8,2% |
| 48 | Sim | 2 | 59,69 | 59,68 | 59,69 | 16,91 | 17,18 | 225,6 | 516,3 | 21,8% |
| 64 | Sim | 1 | 59,69 | 59,68 | 59,70 | 16,90 | 17,13 | 207,1 | 499,3 | 9,4% |
| 64 | Sim | 2 | 59,69 | 59,68 | 59,69 | 16,90 | 17,25 | 225,6 | 516,3 | 24,3% |
| 32 | Não | 1 | 227,97 | 225,86 | 228,81 | 4,94 | 14,88 | 211,5 | 503,1 | 32,1% |
| 32 | Não | 2 | 238,27 | 236,75 | 239,51 | 5,12 | 13,18 | 230,9 | 521,7 | 84,4% |
| 48 | Não | 1 | 220,01 | 217,19 | 221,56 | 5,19 | 14,62 | 211,6 | 503,0 | 34,3% |
| 48 | Não | 2 | 228,96 | 227,77 | 229,79 | 5,75 | 13,24 | 231,0 | 521,6 | 88,7% |
| 64 | Não | 1 | 211,64 | 210,35 | 212,94 | 5,37 | 15,52 | 207,8 | 499,1 | 35,9% |
| 64 | Não | 2 | 221,73 | 219,79 | 223,30 | 6,64 | 13,21 | 231,1 | 521,7 | 94,1% |

### Combate e custo da simulação na Fase 2

| Unidades | Vsync | Menor total em cena | Mortes repostas | Mortes por segundo | Simulação média / pior (ms) |
|---|---|---|---|---|---|
| 32 | Sim | 32 | 96 | 2,4 | 0,879 / 2,56 |
| 48 | Sim | 48 | 96 | 2,4 | 1,362 / 3,98 |
| 64 | Sim | 64 | 102 | 2,5 | 1,830 / 4,66 |
| 32 | Não | 32 | 62 | 2,5 | 1,053 / 2,76 |
| 48 | Não | 48 | 61 | 2,4 | 1,425 / 3,46 |
| 64 | Não | 64 | 62 | 2,5 | 1,780 / 5,36 |

Nenhum quadro passou de 33,3 ms, não houve travamentos nem erros, e foram 22 draw calls em todas as execuções, contra 5 na Fase 1. Dados brutos em `testes/benchmark_ia/resultados/20261221-2321-media/`.

### Leitura

- **Não houve queda de FPS.** Com vsync, o resultado foi igual nas três quantidades. A 60 FPS há 16,67 ms por quadro; a simulação com 64 unidades usou 1,83 ms em média e 4,66 ms no pior caso.
- **O FPS sem vsync um pouco maior que o da Fase 1 não significa que a IA seja gratuita.** O desenho mudou entre as fases. A causa exata da diferença não foi isolada.
- **O processador trabalha mais.** Com vsync, o uso mais que dobrou com 48 e 64 unidades. A simulação explica cerca de 11 pontos percentuais com 64 unidades; o restante não foi isolado. Sem vsync, chegou a 94% de um núcleo, então o processador fica perto de ser o próximo limite.
- **O p99 sem vsync piorou** de 5,37 para 6,64 ms com 64 unidades, ainda longe de 16,67 ms.
- **O custo da simulação cresce com as unidades:** dobrar de 32 para 64 levou de 0,88 para 1,83 ms.
- **Memória:** cerca de 18 a 23 MB a mais, física e reservada.
- O limite de 64 unidades continua adequado. Habilidades, efeitos e áudio ainda vão somar custo.

### Limitações da Fase 2

- Uma rodada curta por configuração não mostra o efeito de aquecimento em sessões longas.
- Quem luta é a linha de frente: em média, só cerca de 5 unidades estavam no meio de um golpe em cada instante amostrado. As demais andavam ou esperavam na fila, com a IA ativa.

## Fase 3: checagem curta em janela, 21/12/2026, 23h42

**Não é o benchmark principal da fase**, que foi adiado para a Fase 5, ou antes se surgir lentidão. O cenário já está pronto em `testes/benchmark_ia/`. São 10 a 12 segundos por linha, em janela de 1366x749, com o cenário `-Completo`: Mago usando habilidades, três heróis aliados, atiradores e inimigos resistentes. Soldados e inimigos tinham 40 de vida, para haver muitas mortes. O Edge estava aberto em segundo plano.

| Unidades | Vsync | FPS médio | Menor | p99 (ms) | Pior (ms) | Simulação média / pior (ms) |
|---|---|---|---|---|---|---|
| 32 | Não | 155,86 | 148,46 | 8,41 | 13,12 | 1,647 / 5,56 |
| 48 | Não | 143,22 | 133,49 | 8,91 | 11,89 | 2,177 / 7,29 |
| 64 | Não | 133,67 | 125,39 | 9,82 | 12,49 | 2,726 / 7,59 |
| 64 | Sim | 58,97 | 58,62 | 17,63 | 17,68 | 2,239 / 7,69 |

Dados brutos em `testes/benchmark_ia/resultados/20261221-2342-curta/`.

### Por que ficou 0,7 FPS abaixo da Fase 2 com vsync

Medições avulsas de 8 a 12 segundos, feitas em seguida e sem dados brutos salvos:

| Cenário | Tela | FPS médio | Pior (ms) |
|---|---|---|---|
| Fase 1, 64 unidades | cheia | 59,73 | 17,57 |
| Fase 2 no código atual, 64 unidades | cheia | 59,41 | 17,68 |
| Fase 3 completo, 32 unidades | cheia | 59,00 | 17,73 |
| Fase 3 completo, 64 unidades | cheia | 58,93 | 17,76 |
| Fase 1, 64 unidades | janela | 59,67 | 17,50 |

- **Nenhum quadro foi perdido:** um quadro perdido levaria cerca de 33 ms, e o pior levou 17,76 ms.
- **Não é falta de capacidade:** sem vsync, o mesmo cenário passa de 125 FPS.
- **Não depende da quantidade:** 32 e 64 unidades deram praticamente o mesmo valor.
- **A causa exata não foi isolada.** O benchmark principal deve confirmar se a diferença se mantém.

### Corrigido nesta checagem

Na primeira execução (`20261221-2340-curta`), o pior quadro com vsync foi de 34,12 ms e a simulação chegou a 16,91 ms. O HUD era refeito a cada morte ou recrutamento, várias vezes no mesmo quadro. Agora é refeito no máximo uma vez por quadro. O pior quadro caiu para 17,68 ms e o pior caso da simulação para 7,69 ms.

### Observações

- Sem vsync, o FPS é cerca de 40% menor que o da Fase 2 com 64 unidades. Os cenários e o modo de tela são diferentes, então a comparação é só uma indicação. Os draw calls passaram de 22 para 38.
- Ao alternar com F11, o primeiro segundo cai para perto de 50 FPS e volta ao normal em seguida.

## Fase 4: checagem curta em janela, 22/12/2026

**Não é o benchmark principal**, que continua adiado. Partida real da campanha, com Mago e jogador simulado, em janela de 1366x768 e com vsync. O Edge estava aberto em segundo plano, e havia cerca de 2,7 GB de memória livre.

| Estágio | Duração | FPS médio | Menor leitura por segundo | p99 (ms) | Pior (ms) | Máximo de unidades |
|---|---|---|---|---|---|---|
| 1 | 22 s | 59,73 | 59 | 18,06 | 26,36 | 6 |
| 5 | 40 s | 59,67 | 59 | 18,06 | 29,63 | 8 |

- Nenhuma leitura abaixo de 55 FPS.
- **Poucas unidades em campo:** o jogador simulado elimina os inimigos depressa. Esta medição não representa 64 unidades; para isso, vale a checagem da Fase 3.
- **Carregamento:** o pior quadro foi de 139 ms no primeiro, ao montar a batalha, e de 25 ms no outro.
- 36 draw calls e cerca de 20 MB de memória estática do Godot, que não é a memória física total do processo.
- Leituras avulsas, sem dados brutos salvos.

## Fase 5: benchmark principal, 22/12/2026, das 0h59 à 1h04

**Cenário:** combate completo da Fase 3 (Mago com habilidades, três heróis aliados, atiradores, inimigos resistentes) com os sons tocando em volume baixo. Mesmo método da Fase 2: tela cheia em 1366x768, 40 s com vsync e 25 s sem, 8 s de aquecimento descartados, 40 de vida nas tropas, um processo por vez.

**Versão medida:** `.exe` release de teste (`build/teste/VladTeste.exe`), com o mesmo código do jogo mais o benchmark. As fases anteriores usaram o Godot em modo de depuração.

**Condições:** na tomada, plano "Alto desempenho", de 2.055 a 2.171 MB livres. **O Firefox estava aberto, com janela**, além do Claude, do Steam e do Edge em segundo plano. Na Fase 2 não havia navegador com janela e a memória livre era de cerca de 2,7 GB.

| Unidades | Vsync | Fase | FPS médio | Menor | p99 (ms) | Pior (ms) | Simulação média / pior (ms) | Física máx. (MB) | CPU de um núcleo |
|---|---|---|---|---|---|---|---|---|---|
| 32 | Sim | 2 | 59,69 | 59,67 | 16,90 | 17,14 | 0,879 / 2,56 | 227,2 | 19,5% |
| 32 | Sim | 5 | 59,69 | 59,64 | 17,58 | 20,23 | 1,102 / 4,42 | 227,1 | 20,6% |
| 48 | Sim | 2 | 59,69 | 59,68 | 16,91 | 17,18 | 1,362 / 3,98 | 225,6 | 21,8% |
| 48 | Sim | 5 | 59,30 | 58,88 | 17,64 | 17,80 | 1,553 / 3,70 | 223,7 | 27,8% |
| 64 | Sim | 2 | 59,69 | 59,68 | 16,90 | 17,25 | 1,830 / 4,66 | 225,6 | 24,3% |
| 64 | Sim | 5 | 59,33 | 58,96 | 17,48 | 17,72 | 2,017 / 5,03 | 223,8 | 31,3% |
| 32 | Não | 2 | 238,27 | 236,75 | 5,12 | 13,18 | 1,053 / 2,76 | 230,9 | 84,4% |
| 32 | Não | 5 | 164,95 | 155,79 | 7,87 | 9,58 | 1,519 / 4,43 | 234,3 | 99,5% |
| 48 | Não | 2 | 228,96 | 227,77 | 5,75 | 13,24 | 1,425 / 3,46 | 231,0 | 88,7% |
| 48 | Não | 5 | 149,06 | 135,89 | 9,01 | 11,87 | 2,042 / 6,95 | 229,9 | 99,9% |
| 64 | Não | 2 | 221,73 | 219,79 | 6,64 | 13,21 | 1,780 / 5,36 | 231,1 | 94,1% |
| 64 | Não | 5 | 137,35 | 132,10 | 9,47 | 15,08 | 2,608 / 6,31 | 229,3 | 99,5% |

Foram 38 draw calls, até 8 vozes de som ao mesmo tempo e de 200 a 358 mortes repostas por execução. Todas terminaram com código 0, sem erros nem travamentos. Dados brutos em `testes/benchmark_ia/resultados/20261222-0059-media/`.

### Leitura

- Com vsync, o jogo fica praticamente no limite da tela. A menor janela de 1 segundo foi de 58,88 FPS, acima do patamar de 55 que pediria investigação.
- Com 48 e 64 unidades, o FPS ficou 0,3 a 0,4 abaixo da Fase 2, sem quadro perdido. A causa não foi isolada; o Firefox aberto é uma das diferenças.
- Sem vsync, o FPS caiu 38% com 64 unidades em relação à Fase 2, por causa do cenário mais pesado e das outras diferenças citadas. O processador chega a 100% de um núcleo e é o próximo limite.
- **Recomendação:** manter 64 unidades. Mesmo o pior quadro sem vsync, de 15,08 ms, cabe nos 16,67 ms de 60 FPS.

### Limitações

- Uma rodada curta por configuração, em um só computador. Não mostra o efeito do aquecimento em sessões longas.
- O custo isolado do som não foi medido.

## Fase 6: checagem com 64 unidades, 22/12/2026, às 4h53

**Cenário:** o da Fase 5, com as regras novas: Mago, três heróis aliados com quatro habilidades cada, atiradores, infantaria pesada e sons. `.exe` release de teste, tela cheia em 1366x768, 40 de vida nas tropas. Comando: `executar.ps1 -Serie checagem -Completo -Som -Exe <VladTeste.exe>`, cerca de 1min30s.

**Condições:** plano "Alto desempenho" e 3.085 MB livres. Edge e Steam em segundo plano, nenhum navegador com janela.

| Vsync | Fase | FPS médio | Menor | p99 (ms) | Pior (ms) | Simulação média / pior (ms) | Física máx. (MB) | CPU de um núcleo |
|---|---|---|---|---|---|---|---|---|
| Sim | 5 | 59,33 | 58,96 | 17,48 | 17,72 | 2,017 / 5,03 | 223,8 | 31,3% |
| Sim | 6 | 59,69 | 59,63 | 17,38 | 18,54 | 2,162 / 9,01 | 232,6 | 28,9% |
| Não | 5 | 137,35 | 132,10 | 9,47 | 15,08 | 2,608 / 6,31 | 229,3 | 99,5% |
| Não | 6 | 128,52 | 122,26 | 10,20 | 17,06 | 2,839 / 12,12 | 235,8 | 99,7% |

- Com vsync, continua no limite da tela.
- Sem vsync, a folga caiu cerca de 6%, e o pior caso da simulação quase dobrou, de 6,31 para 12,12 ms. A causa não foi isolada. Ainda cabe em um quadro, mas vale acompanhar na etapa 4.
- Uma única execução por modo. O herói do jogador usou só 2 ou 3 habilidades por medição, por falta de Mana. Dados em `testes/benchmark_ia/resultados/20261222-0453-checagem/`.

## Fase 7: checagem com 64 unidades, 22/12/2026, às 5h12

**Cenário e comando:** os da Fase 6, com todas as habilidades liberadas. O benchmark passou a guardar os 12 passos mais caros da simulação e o que aconteceu em cada um.

**Condições:** plano "Alto desempenho" e 2.869 MB livres. Edge e Steam em segundo plano, nenhum navegador com janela.

| Vsync | Fase | FPS médio | Menor | p99 (ms) | Pior (ms) | Simulação média / pior (ms) | Física máx. (MB) | CPU de um núcleo |
|---|---|---|---|---|---|---|---|---|
| Sim | 6 | 59,69 | 59,63 | 17,38 | 18,54 | 2,162 / 9,01 | 232,6 | 28,9% |
| Sim | 7 | 59,69 | 59,64 | 17,40 | 18,57 | 2,245 / 9,04 | 233,2 | 29,7% |
| Não | 6 | 128,52 | 122,26 | 10,20 | 17,06 | 2,839 / 12,12 | 235,8 | 99,7% |
| Não | 7 | 164,34 | 151,78 | 8,23 | 13,87 | 2,721 / 10,02 | 233,1 | 99,7% |

### De onde vem o pico da simulação

- Os passos mais caros, de 7,5 a 10 ms, são aqueles em que o benchmark repõe de 30 a 32 unidades de uma vez. A reposição custa de 3,6 a 4,6 ms, e a própria batalha, de 3,5 a 5,2 ms.
- Com 40 de vida, tropas criadas juntas morrem juntas. O jogo nunca cria 32 unidades em um quadro: cada lado compra uma por vez, quando tem ouro.
- Sem a reposição, o passo mais caro da batalha foi de 5,46 ms. **O jogo não precisa de mudança por isso.**
- O pico de 12,12 ms da Fase 6 não foi reproduzido; nesta execução, o maior foi 10,02 ms. A explicação vale para o mesmo padrão, não para aquele quadro específico.
- O FPS sem vsync subiu em relação à Fase 6. Não houve otimização: com uma execução por modo, essa diferença é variação entre medições. Dados em `testes/benchmark_ia/resultados/20261222-0512-checagem/`.

## Fase 8: checagem com 64 unidades, 22/12/2026, às 18h04

**Cenário e comando:** os da Fase 7, agora com as quatro tropas dos dois lados, elites das quatro características e o chefe em campo o tempo todo. A proporção de elites é maior do que em qualquer estágio.

**Condições:** 3.474 MB livres antes do primeiro modo.

| Vsync | Fase | FPS médio | Menor | p99 (ms) | Pior (ms) | Simulação média / pior (ms) | Física máx. (MB) | CPU de um núcleo |
|---|---|---|---|---|---|---|---|---|
| Sim | 7 | 59,69 | 59,64 | 17,40 | 18,57 | 2,245 / 9,04 | 233,2 | 29,7% |
| Sim | 8 | 59,69 | 59,59 | 18,47 | 19,52 | 2,431 / 12,26 | 264,7 | 32,3% |
| Não | 7 | 164,34 | 151,78 | 8,23 | 13,87 | 2,721 / 10,02 | 233,1 | 99,7% |
| Não | 8 | 123,23 | 101,71 | 11,15 | 16,97 | 3,017 / 11,62 | 246,3 | 98,6% |

- Com vsync, continua no limite da tela, e nenhum quadro passou de 33,3 ms.
- Sem vsync, a folga caiu 25% em relação à Fase 7 e 4% em relação à Fase 6. É uma execução por modo, e essa medida já variou bastante sem mudança de código.
- Os desenhos por quadro ficaram em 53, porque as barras, os símbolos e a faixa usam o mesmo atlas.
- Depois desta medição mudaram só dois símbolos de elite, um texto do resultado e a descrição do estágio 5. Dados em `testes/benchmark_ia/resultados/20261222-1804-checagem/`.
