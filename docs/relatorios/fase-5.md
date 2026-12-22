# Relatório da Fase 5: protótipo completo

**Data:** 22/12/2026. **Situação:** concluída. Ph abriu o jogo pelo `.exe`, confirmou que o progresso foi mantido e disse que, por enquanto, está tudo tranquilo.

## Resumo

O Vlad Avant-Gard virou um programa próprio: um único arquivo de 34,6 MB, que abre sem o Godot. O jogo ganhou sons, controle de volume e uma batalha mais legível. Os 79 testes passaram, e o computador de referência manteve cerca de 59 FPS com 64 unidades.

## O que foi entregue

| Item | Resultado |
|---|---|
| Programa para Windows | `build/VladAvantGard.exe`, 64 bits, com ícone provisório |
| Sons | 20 efeitos provisórios originais, criados por script |
| Configurações de som | Volume geral, volume dos efeitos e botão para desligar |
| Tropas perto da fortaleza inimiga | Parte coberta dos corpos: de cerca de 26% para 10% |
| Pior engasgo do carregamento | De 96 para 33 ms |
| F11 | Investigado: um único quadro longo, de até 51 ms. Sem mudança |

Regras, atributos, preços, recompensas e dificuldade não mudaram.

## Testes

| Verificação | Resultado |
|---|---|
| Testes das fases anteriores | 70 de 70 |
| Testes novos: 8 de áudio e 1 do desenho das fileiras | 9 de 9 |
| Campanha inteira com cada classe, no `.exe` | 4 de 4 |
| Testes da campanha e novos, repetidos no `.exe` | 28 de 28 |
| Encerrar o `.exe` na tela de resultado e reabrir | Recompensa paga uma única vez, tudo salvo |
| Defeitos colocados de propósito | 4 de 4 detectados |

Dois testes foram corrigidos: um erro no meio de um teste podia contar como aprovado, e o teste de reinício não previa o serviço de som.

## Desempenho

Tela cheia em 1366x768, combate completo com som, versão `.exe` de teste:

| Unidades | FPS médio com vsync | Menor | FPS médio sem vsync | Memória física máxima |
|---|---|---|---|---|
| 32 | 59,69 | 59,64 | 164,95 | 234 MB |
| 48 | 59,30 | 58,88 | 149,06 | 230 MB |
| 64 | 59,33 | 58,96 | 137,35 | 229 MB |

Nenhum quadro passou de 33 ms. O limite de 64 unidades foi mantido. O Firefox estava aberto durante a medição. Detalhes em `docs/desempenho.md`.

## O que não foi verificado

- Se os sons são agradáveis: depende de Ph, que ainda não comentou sobre eles.
- O jogo em outro computador ou sem placa de som.
- Sessões longas: cada medição durou no máximo 40 s.
- As campanhas completas foram jogadas por um jogador simulado, em ritmo acelerado.
- Os testes detalhados de combate rodaram no projeto, não no `.exe`.

## Diferenças em relação ao pedido

- **Sem música:** não dá para julgar por script se ela é agradável.
- **Sem assinatura digital:** o Windows pode mostrar um aviso em outro computador.

## Situação do projeto

| Fase | Entrega | Situação |
|---|---|---|
| 0 e 1 | Validação do Godot, base do projeto e medição | Concluídas |
| 2 | Primeira batalha | Concluída |
| 3 | Quatro classes, habilidades, heróis aliados e poções | Concluída |
| 4 | Campanha com cinco estágios, loja, melhorias e salvamento | Concluída |
| 5 | Programa próprio, sons e acabamento | Concluída |

O protótipo planejado no início está completo.

## Pendências

- Revisar regras, atributos, preços, recompensas e dificuldade. Ph achou o jogo fácil na Fase 2 e deixou essa revisão para depois.
- Chefes, equipamentos e mais tipos de unidades.
- Arte, animações, sons definitivos e música.
- Testar o `.exe` em outro computador.

## Proposta para as próximas fases

Nada abaixo está autorizado.

1. **Fase 6, regras e equilíbrio (recomendada):** chefes e equipamentos dependem desses números; se vierem antes, serão ajustados duas vezes.
2. **Fase 7, conteúdo novo:** chefes, equipamentos, tropas e inimigos.
3. **Fase 8, visual e som:** arte, animações, sons definitivos e música.

**Decisões de Ph:** a ordem das fases, a dificuldade desejada (tranquila, média ou difícil), se alguma classe parece forte ou fraca demais e se algum som incomoda.
