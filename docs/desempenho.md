# Desempenho

**Resultado:** no cenário testado, 32, 48 e 64 unidades rodaram a 59,69 FPS em média, no limite da tela. Sem vsync, 64 unidades chegaram a 211,64 FPS. O cenário é mais leve que uma batalha real.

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

## Teste curto, 21/12/2026

20 s medidos por configuração, em janela, vsync ligado, na tomada, plano "Alto desempenho". Condições não controladas: o editor do Godot, o Steam e o Claude estavam abertos. Serve para validar o benchmark, não para decidir o limite.

| Unidades | FPS médio | Menor | Maior | p99 (ms) | Pior quadro (ms) | Física máx. (MB) | Reservada máx. (MB) | CPU |
|---|---|---|---|---|---|---|---|---|
| 32 | 59,56 | 59,30 | 59,69 | 17,36 | 17,69 | 235,6 | 505,4 | 11,6% |
| 48 | 59,40 | 59,21 | 59,66 | 17,36 | 17,70 | 235,7 | 505,4 | 11,8% |
| 64 | 59,22 | 58,97 | 59,69 | 17,32 | 17,66 | 235,8 | 505,5 | 12,2% |

Nenhum quadro passou de 33,3 ms. Foram 5 draw calls nas três configurações. A área real foi 1366x749, porque a barra de título ocupa parte da tela.

## Testes principais, 21/12/2026, das 22h22 às 22h38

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

## Leitura dos resultados

- Com vsync, o FPS ficou preso em 59,69 nas três quantidades. Isso indica o limite da tela, não da placa. A meta de 60 FPS foi atingida na prática, embora o número medido fique 0,31 abaixo.
- Sem vsync, o quadro médio foi de 4,39 ms com 32 unidades e 4,72 ms com 64. Dobrar as unidades acrescentou cerca de 0,34 ms. A 60 FPS há 16,67 ms por quadro.

## Recomendação

Começar com **64 unidades simultâneas, somando os dois lados**, como valor de configuração, e não como limite permanente. Não foram testadas quantidades acima de 64. O valor deve ser medido de novo quando houver IA, efeitos e arte mais próxima da final.

## Limitações

- Com vsync ligado, o teto é a taxa da tela: 60 FPS. A folga só aparece nos testes sem vsync.
- O executável do editor é uma versão de depuração, em geral mais lenta que a exportada.
- Não há IA, física, efeitos nem áudio. Uma batalha real será mais pesada.
- Uma só rodada de 2,5 minutos por configuração não permite concluir como o aquecimento do computador afeta o desempenho em sessões longas. Temperatura não foi medida.
- Piscadas e falhas visuais: Ph não notou nenhuma durante os testes (relato de 21/12/2026). É uma observação a olho, não uma medição. Uma captura com 64 unidades também foi conferida e estava correta.
