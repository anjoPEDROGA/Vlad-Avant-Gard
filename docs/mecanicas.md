# Mecânicas

Este documento separa o que vem do jogo original, o que Ph decidiu, o que ainda é proposta e o que já está implementado.

## 1. Confirmado por referência histórica do Brave Heroes

Fonte: comunicado da Com2uS publicado pelo 4Gamer em 13/06/2013, consultado em 21/12/2026:
<https://www.4gamer.net/games/220/G022088/20130613101/>

A fonte descreve o jogo original. Isso não significa que Vlad Avant-Gard adotará cada item.

- Um herói líder, movido pelo jogador para a esquerda e para a direita.
- O líder usa habilidades.
- Até cinco heróis auxiliares, que em geral atacam sozinhos. O momento de enviá-los importa.
- Soldados enviados contra o inimigo com os fundos reunidos.
- O jogador defende o próprio castelo e vence ao destruir o castelo inimigo.
- Itens usados durante a batalha.
- Vencer uma fase libera a próxima.
- Cada herói tem um atributo, que muda seu rendimento conforme a fase.
- Heróis sobem de nível e suas armas podem ser melhoradas.

**Pontos que a fonte não esclarece:**
- **Origem dos fundos:** o texto fala em fundos reunidos ao vencer fases. Não confirma que sejam ganhos durante a própria batalha.
- **Atributo:** parece indicar um tipo ou elemento, com vantagem conforme a fase. Não confirma atributos numéricos, como força e defesa.

## 2. Decidido por Ph para Vlad Avant-Gard

- Quatro classes: Guerreiro, Mago, Arqueiro e Clérigo (até a Fase 5, Sacerdote).
- Um mapa inicial com cinco estágios.
- Navegação da campanha com Mapa, Herói, Loja e Pronto.
- Ouro no início da batalha e por inimigo derrotado.
- Ataques básicos, habilidades com recarga e poções.
- Arquitetura para quatro ou mais habilidades por classe, mesmo que as primeiras sejam só duas.
- Limite de unidades configurável.
- Fase 3 (21/12/2026): quatro classes com duas habilidades, heróis aliados com IA, poções, mais um soldado e um inimigo.
- A morte do herói encerra a batalha com derrota (decisão de 21/12/2026). A regra continua configurável por estágio e vem ligada por padrão.
- Heróis aliados e soldados com inteligência artificial independente do jogador.
- Ouro de batalha separado das moedas permanentes da campanha.
- O combate não deve virar uma defesa de torre genérica.
- **Documento de 22/12/2026:** [estrutura-do-jogo.md](estrutura-do-jogo.md) e [complementos](estrutura-do-jogo-complementos.md) são a referência de regras e números.

## 3. Suposição ou proposta ainda não aprovada

- Faixa única de combate. Na Fase 2 há 6 fileiras visuais, que servem para as unidades não se cobrirem; o alcance só conta a distância horizontal.
- Todos os nomes, valores e regras da seção 5.
- IA decidindo cinco vezes por segundo.
- Todos os nomes, valores, textos e regras da seção 6.

## 4. Implementado na Fase 2

> **Histórico.** Os números de combate, o ouro, as poções e as ondas desta seção foram substituídos na Fase 6. Vale a seção 8.

Todos os valores são provisórios e ficam em `dados/`.

| | Vida | Dano | Velocidade | Alcance | Intervalo | Ouro |
|---|---|---|---|---|---|---|
| Herói provisório (hoje, Guerreiro) | 1200 | 34 | 210 | 62 | 0,6 s | não se aplica |
| Soldado | 110 | 14 | 75 | 44 | 1,0 s | custa 50 |
| Inimigo básico | 100 | 12 | 60 | 42 | 1,1 s | rende 20 |

- **Fortalezas:** 1500 de vida a do jogador e 12000 a inimiga.
- **Ouro:** 150 no início e 20 por inimigo derrotado, não importa quem derrotou. Não há ouro com o passar do tempo.
- **Ondas:** a primeira aos 3 s e as seguintes a cada 10 s, com 2 inimigos. A cada 4 ondas, vem mais um por onda.
- **Limite:** 64 unidades somando herói, soldados e inimigos, com no máximo 30 inimigos. Inimigo sem vaga é descartado.
- **Alvos:** cada unidade ataca o oponente vivo mais próximo que detectar. A fortaleza só é atacada quando não há oponente detectado.
- **Fim:** vitória ao destruir a fortaleza inimiga. Derrota se a do jogador cair ou se o herói morrer. Se um estágio desligar a segunda regra, a batalha segue sem o herói e ele não volta.

**Dificuldade medida com um jogador simulado, não com pessoas:** jogando com herói e soldados, ele venceu 5 de 6 partidas, em 182 a 223 s, variando só o tempo de reação. Perdeu uma, aos 372 s. Só recrutando, só lutando ou parado, perdeu sempre, em 60 a 123 s.

## 5. Implementado na Fase 3 (PROPOSTA)

> **Histórico.** Os números de combate, o ouro, as poções e as ondas desta seção foram substituídos na Fase 6. Vale a seção 8.

Ph escolheu o conteúdo da fase. Depois de jogar, em 21/12/2026, aprovou as classes em termos gerais. **Nomes, valores e regras abaixo continuam provisórios (PROPOSTA)** e não vêm do jogo original.

### Classes

| | Vida | Dano | Intervalo | Alcance | Velocidade | Custo como aliado |
|---|---|---|---|---|---|---|
| Guerreiro | 1200 | 34 | 0,6 s | 62 | 210 | 180 |
| Mago | 700 | 46 | 1,1 s | 300 | 190 | 200 |
| Arqueiro | 800 | 24 | 0,5 s | 340 | 220 | 200 |
| Sacerdote | 950 | 28 | 0,8 s | 180 | 195 | 180 |

### Habilidades

| Classe | Habilidade | Efeito | Recarga |
|---|---|---|---|
| Guerreiro | Golpe Giratório | 70 de dano a até 130 em volta | 8 s |
| Guerreiro | Grito de Guerra | Aliados a até 300 causam 40% mais dano por 6 s | 16 s |
| Mago | Bola de Fogo | Projétil com alcance de 420; explode com raio de 110 e causa 90 | 7 s |
| Mago | Nova Gélida | 20 de dano a até 220 e metade da velocidade por 4 s | 14 s |
| Arqueiro | Tiro Perfurante | Atravessa inimigos por até 600 e causa 75 em cada | 6 s |
| Arqueiro | Chuva de Flechas | 60 de dano em raio de 130, com centro 260 à frente | 11 s |
| Sacerdote | Cura em Área | Recupera 180 de aliados a até 260 | 10 s |
| Sacerdote | Bênção Protetora | Escudo de 120 por 8 s em aliados a até 260 | 15 s |

- **Efeitos:** o mesmo efeito renova a duração e não se acumula. Entre dois reforços, vale o mais forte. Todos somem na morte e no reinício.
- **Cura:** não passa do máximo nem revive.
- **Lentidão:** reduz só o movimento, não a frequência dos golpes.
- **Fortalezas:** recebem dano de habilidades, mas não cura, reforço, lentidão nem escudo.

### Heróis aliados

- São as três classes que o jogador não escolheu, uma de cada por vez, no máximo três.
- Entram com 50% da vida da classe.
- Quando morrem, só podem ser recrutados de novo após 20 s, pagando outra vez. A morte deles não causa derrota.
- Usam habilidade de área com dois alvos ou mais e curam aliados abaixo de 70% da vida.
- Quem luta de longe recua quando o inimigo chega perto.

### Tropas, inimigos e poções

| | Vida | Dano | Intervalo | Alcance | Velocidade | Ouro |
|---|---|---|---|---|---|---|
| Atirador | 70 | 12 | 1,4 s | 230 | 72 | custa 70 |
| Inimigo resistente | 320 | 26 | 1,6 s | 46 | 36 | rende 45 |

- Um em cada cinco inimigos é resistente. O ritmo das ondas é o da Fase 2.
- **Poção de Vida:** recupera 400; 3 por batalha. **Poção de Fúria:** 60% mais dano por 10 s; 2 por batalha.
- Poção sem efeito útil, como a de vida com a vida cheia, não é gasta.
- Até 48 projéteis ao mesmo tempo.

**Partidas com um jogador simulado, não com pessoas**, uma por classe, com os três heróis aliados: Guerreiro venceu em 117 s, Mago em 114 s, Arqueiro em 130 s e Sacerdote em 123 s. Nenhum precisou de poção. Parado, perdeu com todas, entre 52 e 61 s.

## 6. Implementado na Fase 4 (PROPOSTA)

> **Histórico.** Os números de combate, o ouro, as poções e as ondas desta seção foram substituídos na Fase 6. Vale a seção 8. As moedas por estágio, as melhorias e a classe fixa foram substituídas na Fase 7: vale a seção 9.

Ph pediu a campanha completa, com menu, salvamento, lore, mapa com cinco estágios, Herói, Loja, Pronto e moedas permanentes. **Os nomes, valores, textos e regras abaixo são PROPOSTA** e não vêm do jogo original.

### Estágios

| | Fortaleza inimiga | Sua fortaleza | Ouro inicial | Largura | Ondas | Inimigos por onda | Cresce a cada | Resistentes | Moedas: primeira / repetida |
|---|---|---|---|---|---|---|---|---|---|
| 1. Vau do Moinho | 5000 | 1500 | 200 | 2000 | 11 s | 1 | 4 ondas | nenhum | 120 / 30 |
| 2. Bosque dos Sussurros | 7000 | 1500 | 180 | 2200 | 10,5 s | 2 | 6 ondas | 1 em 9 | 160 / 40 |
| 3. Minas de Sal Negro | 9000 | 1500 | 170 | 2400 | 10 s | 2 | 5 ondas | 1 em 6 | 200 / 50 |
| 4. Ponte Partida | 11000 | 1400 | 160 | 2600 | 9,5 s | 2 | 4 ondas | 1 em 5 | 260 / 65 |
| 5. Cidadela do Eclipse | 13000 | 1300 | 150 | 2800 | 9 s | 2 | 4 ondas | 1 em 4 | 350 / 90 |

- Vencer libera o seguinte. Os vencidos podem ser repetidos.
- A morte do herói encerra a batalha nos cinco. A regra é configurável por estágio.
- Os cinco usam os mesmos dois tipos de inimigo.

### Perfil, moedas e melhorias

- A classe fica fixa no espaço de salvamento.
- Cada jogo começa com 100 moedas e nenhuma poção.
- Derrota ou abandono: nenhuma moeda. O ouro da batalha nunca vira moeda.
- Poção usada é gasta mesmo na derrota. As levadas e não usadas voltam.
- **Melhorias:** Vida (+8% por nível), Dano (+8%, em ataques e habilidades) e Recarga (-5%). Cinco níveis, por 60, 100, 150, 220 e 300 moedas. Somam sobre o valor original.
- Melhorias não aumentam cura, escudo ou reforço, nem valem para os heróis aliados. Não há devolução.
- **Loja:** Poção de Vida por 30 e Poção de Fúria por 40. Estoque máximo de 9 de cada; por batalha, 3 e 2.
- O tempo de jogo conta campanha, carregamento e batalha. Não conta o menu nem a pausa.

### Telas

- O carregamento dura no mínimo 2 s e, sem nenhuma tecla, segue sozinho aos 7 s.
- As 16 mensagens de `dados/lore/lore.tres` são originais. A mesma não aparece duas vezes seguidas.
- Abandonar pede confirmação e conta como derrota. Fechar a janela no meio da batalha não conta: ela não rende nem gasta nada.
- O controle de volume chegou na Fase 5.

**Campanha com um jogador simulado, não com pessoas**, comprando melhorias entre os estágios: as quatro classes venceram os cinco na primeira tentativa, sem usar poção, entre 63 e 122 s por estágio. Sobraram 410 moedas em cada uma. Isso indica que a campanha está fácil para quem joga bem. Parado, perdeu nos cinco, entre 57 e 70 s.

## 7. Implementado na Fase 5 (PROPOSTA)

Nenhuma regra, atributo, preço, recompensa ou dificuldade mudou nesta fase.

- **Sons provisórios:** 20 efeitos originais, gerados por script. Aprovados por Ph em 22/12/2026.
- **Sem música:** não dá para julgar por script se uma música é agradável, então ela ficou de fora.
- **Volumes:** geral e efeitos, de 0 a 100% em passos de 10, começando em 80%, e um botão que liga e desliga o som.
- **Pausa:** a batalha silencia, e os botões continuam soando.
- **Ícone provisório:** o Guerreiro da arte provisória.

## 8. Implementado na Fase 6: regras em vigor

Etapas 1 e 2 do documento de Ph. Os números de heróis, habilidades, tropas, ouro, poções e estágios são os de [estrutura-do-jogo.md](estrutura-do-jogo.md) e dos [complementos](estrutura-do-jogo-complementos.md), sem nenhum ajuste de equilíbrio. Um teste compara os dados com as tabelas. Aqui ficam só o que o documento não diz e o que foi proposto.

### Como as contas funcionam

- **Dano** = ATK x multiplicador x K / (K + DEF). K vem do nível do atacante. Exemplo: 60 de ATK contra a infantaria pesada (DEF 50) tira 40.
- **Cura e escudo** usam ATK x multiplicador, sem DEF.
- **Nível:** os heróis seguem a seção 9. Tropas dos dois lados usam o nível do estágio (1, 2, 3, 3 e 4), que muda K e DEF. A escala (x1,00 a x1,20) vale para vida e ATK dos inimigos e para as fortalezas.
- **Ultimate:** barra de 0 a 100%, sem custo de Mana.
- **Efeitos:** repetir renova a duração, sem somar. Entre dois iguais, vale o mais forte. A lentidão reduz o movimento, não os golpes.
- **Resistência de chefe:** sem empurrão, com lentidão e provocação pela metade. Veja a seção 10.

### Propostas, para Ph aprovar ou mudar

| Tema | O que foi feito |
|---|---|
| Fortalezas | DEF 0 |
| Ultimate | Começa em 0. "Em combate" é ter causado ou sofrido dano nos últimos 3 s. Ela não carrega a si mesma |
| Compras do inimigo | Começa com 0 de ouro e compra em sequência fixa, hoje a da seção 10. Sem vaga em campo, guarda o ouro |
| Mira das áreas à distância | Caem no inimigo mais próximo à frente, dentro do alcance |
| Sem alvo | Habilidade de ataque ou de cura sem ninguém para atingir é recusada e não gasta nada |
| Recuo | Atinge raio 2 em volta do ponto de saída |
| Cura | Vai para quem tem a menor porcentagem de vida, incluído o Clérigo |
| Heróis aliados | Entram com a vida cheia |
| Poções antigas | Devolvidas em moedas, pelo preço pago (30 e 40), uma única vez |

### Equilíbrio medido na Fase 6, sem ajuste

> **Histórico.** Medido com todos no nível 1 e tudo liberado. A medição atual está na seção 9.

`testes/equilibrio/simular.gd`, com um jogador simulado, não com pessoas. São três partidas por classe e estágio, mudando só o tempo de reação (0,15, 0,25 e 0,4 s). Duração em segundos:

| Estágio | Guerreiro | Mago | Arqueiro | Clérigo |
|---|---|---|---|---|
| 1 | 34 a 39 | 30 a 31 | 27 a 30 | 35 a 40 |
| 2 | 40 a 50 | 34 a 38 | 31 a 32 | 40 a 43 |
| 3 | 38 a 51 | 36 a 51 | 34 a 35 | 40 a 41 |
| 4 | 54 a 56 | 44 a 47 | 37 a 40 | 51 a 54 |
| 5 | 69 a 71 | 47 a 50 | 45 a 47 | 55 a 66 |

- **Jogando: 60 vitórias em 60.** O herói nunca ficou com menos de 87% da vida, e nenhuma poção foi usada.
- **A Ultimate não carregou nenhuma vez em 60 batalhas.** A barra terminou entre 42% e 90%. A batalha acaba antes.
- **As habilidades quase não mudam o resultado:** só com ataque comum e tropas, foram 20 vitórias em 20, em tempos parecidos.
- Heróis aliados apareceram em 22 das 60 batalhas, um por batalha: juntar 250 de ouro leva quase a batalha toda.
- **Parado: 20 derrotas em 20**, entre 40 e 62 s, sempre pela morte do herói.
- O Arqueiro é o mais rápido e quase não leva dano. O Guerreiro é o mais lento.
- Causa provável: o inimigo compra uma infantaria leve a cada 6 s, e o herói derruba a fortaleza de 2000 quase sozinho.

## 9. Implementado na Fase 7: regras em vigor

> **Decidido por Ph em 22/12/2026, depois de jogar a Fase 6:**
> - **Investida:** avança até 3 e para no primeiro inimigo que atingir. Só ele leva 150% de dano e é empurrado 1. O Guerreiro nunca termina atrás dele. Vale também para os aliados.
> - **Sons provisórios:** aprovados.
> - **Dificuldade:** "ficou muito fácil". Entre as alternativas abaixo, Ph escolheu a E, aplicada na Fase 8.
> - **Nomes e histórias** de Branoc (Guerreiro Defensor), Ysmer (Mago de Fogo), Talvar (Arqueiro Atirador) e Odran (Clérigo Curandeiro): aprovados.

Etapa 3 do documento. Substitui, da seção 6, as moedas por estágio, as melhorias e a classe fixa por espaço.

- **Atributos por nível**, sobre o valor base: vida +8%, ATK +7%, DEF +5% e Mana +2%, até o nível 30. Só heróis crescem assim; tropas seguem a escala do estágio.
- **Habilidades:** níveis 1, 3, 7 e 10, também para aliados, pelo nível de cada um.
- **XP** da primeira vitória: 52 + 26 x estágio. Repetição, 25%. Derrota, nada.
- **Quem ganha XP:** o protagonista e os aliados comprados naquela batalha, mesmo que tenham caído.
- **Moedas** da primeira vitória: 100 + 10 x (estágio - 1). Repetição, 25%.
- **Aprimorar:** +10% de efeito por nível, por 400 e 800 moedas, só para aquele herói e só em habilidade liberada.

### Propostas, para Ph aprovar ou mudar

| Tema | O que foi feito |
|---|---|
| Bônus de 50% | Compara com o nível do protagonista no início da batalha e para exatamente ao alcançá-lo. O resto da XP entra sem bônus |
| O que o aprimoramento aumenta | Dano, cura, escudo ou intensidade (proteção da Muralha e DEF do Grito). Nunca duração, lentidão, Mana ou recarga. Os 10% somam sobre o valor original |
| Investida sem alvo | Segue a regra geral: sem inimigo ou fortaleza a até 3, é recusada e não gasta nada. Antes avançava no vazio e gastava Mana |
| Ultimate bloqueada | A barra não carrega antes do nível 10 |
| Vencer com outra classe | Conta como repetição. O salvamento registra as vitórias por estágio e classe, para um bônus futuro |
| Melhorias antigas | Removidas, com devolução do valor pago |
| Salvamentos antigos | A classe vira o protagonista, com a XP de primeira vitória dos estágios vencidos: os cinco somam 650, nível 5. Os outros começam no nível 1 |
| 3% de recarga por mapa | Está nos dados e só vale quando houver mapas |

### Diferenças para o documento

- Os outros oito heróis não existem. A estrutura aceita, e o conteúdo depende de chefes e de loja.
- São permitidos quatro aliados, mas só três estão disponíveis: há quatro heróis, e o protagonista não se repete.

### Equilíbrio com a progressão real, sem ajuste

> **Histórico.** Medido antes das quatro tropas, dos elites, do chefe e da dificuldade nova. A medição atual está na seção 10.

Campanha do zero, com XP, moedas e um aprimoramento comprado no caminho. Jogador simulado, não pessoas; três tempos de reação. Duração em segundos:

| Estágio (nível do protagonista) | Guerreiro | Mago | Arqueiro | Clérigo |
|---|---|---|---|---|
| 1 (1) | 36 a 41 | 28 a 30 | 29 | 42 |
| 2 (1) | 38 a 44 | 30 a 33 | 31 a 32 | 42 a 45 |
| 3 (2) | 40 a 56 | 32 a 34 | 32 a 33 | 50 a 60 |
| 4 (3) | 45 a 48 | 35 a 39 | 33 | 54 a 60 |
| 5 (4) | 52 a 64 | 41 a 42 | 36 a 37 | 55 a 70 |

- **Jogando: 60 vitórias em 60**, sempre na primeira tentativa. A menor vida do herói foi 82%. Nenhuma poção.
- **Parado: 20 derrotas em 20**, entre 40 e 67 s.
- Aliados em 17 das 60 batalhas, só com Guerreiro e Clérigo. Com Mago e Arqueiro, a batalha acaba antes de juntar 250 de ouro, e os outros heróis não ganham XP.
- O protagonista termina os cinco estágios no nível 5. A Ultimate só é liberada no 10, que a conta do documento põe no estágio 12.

### Alternativas de dificuldade simuladas (os dados do jogo não mudaram)

Ph jogou e achou muito fácil. Só valores do inimigo mudam: vida da fortaleza, ouro por segundo e, na G, o ATK das tropas. Onde há dois números, o valor sobe por igual do estágio 1 ao 5.

| | Fortaleza | Ouro | ATK |
|---|---|---|---|
| Atual | x1 | x1 | x1 |
| C | x2 | x1,5 | x1 |
| D | x2,5 | x2 | x1 |
| **E** | x1,5 a x2,5 | x1,5 a x2,5 | x1 |
| F | x1,5 a x2,5 | x1,5 a x3,5 | x1 |
| G, combinada | x1,5 a x2,5 | x1,5 a x2,5 | x1 a x1,6 |

Três jogadores simulados: um cuidadoso, que reage em 0,25 s e recua ferido; um comum, em 0,4 s, sem recuar; e um iniciante, em 0,9 s, sem recuar. São 60 batalhas por alternativa nos estágios 1 a 5, com o protagonista nos níveis 1, 1, 2, 3 e 4.

| | Vitórias | Duração típica, estágio 1 | Duração típica, estágio 5 | Menor vida do herói, estágio 1 | Menor vida do herói, estágio 5 | Poções por batalha, estágio 5 | Aliados por batalha, estágio 5 |
|---|---|---|---|---|---|---|---|
| Atual | 60 de 60 | 35 s | 53 s | 86% | 85% | 0 | 0,7 |
| C | 60 de 60 | 61 s | 84 s | 69% | 48% | 0,2 | 1,7 |
| D | 60 de 60 | 71 s | 98 s | 56% | 38% | 0,9 | 2,5 |
| **E** | 60 de 60 | 52 s | 105 s | 69% | 22% | 1,6 | 2,8 |
| F | 49 de 60 | 52 s | 56 s | 69% | morre | 1,4 | 1,8 |
| G | 53 de 60 | 52 s | 98 s | 69% | morre | 1,6 | 2,2 |

- E e G foram repetidas com outros tempos de reação. A E venceu de novo 60 de 60, com a menor vida em 9%. A G venceu 50 de 60.
- **Recomendação: E.** O estágio 1 continua tranquilo, sem poção e com o herói nunca abaixo de 69% da vida. A pressão sobe a cada estágio, e no 5 o herói corre risco, usa poções e precisa dos aliados. **Se Ph quiser perder de vez em quando, G:** o jogador comum venceu só 2 das 8 batalhas do estágio 5.
- A F não serve: no estágio 5, os jogadores comum e iniciante perderam todas.
- **"Estágio 12"** (o cenário do 5 com a escala e o nível do 12, protagonista no nível 10): a Ultimate saiu em 1 de 12 batalhas com os números atuais e em 11 de 12 com a E. Mas a E venceu só 7 das 12. Os multiplicadores do estágio 5 não devem ser levados adiante sem nova medição, que também depende das tropas e estrelas da etapa 4.
- São jogadores simulados: mostram a diferença entre as opções, não se vai ser divertido.

## 10. Implementado na Fase 8: regras em vigor

> **Decidido por Ph em 22/12/2026:** dificuldade "Desafio crescente". Do estágio 1 ao 5, a fortaleza e o ouro por segundo do inimigo são multiplicados por 1,5, 1,75, 2, 2,25 e 2,5. O ATK não muda.

Etapa 4 do documento.

- **Tropas:** Infantaria leve, Infantaria pesada, Projéteis e Curandeiro, com os números do documento, dos dois lados. As inimigas não têm estrelas.
- **Estrelas:** cada uma dá +12% de vida e ATK ou cura e +2% de velocidade de ataque. A quinta promove: +30%, +5% e +20% de DEF. Tudo soma sobre a base. Só o chefe de fim de área dá, uma a cada categoria, uma única vez por salvamento.
- **Descontos:** 5% por 600 moedas e 10% por mais 1200, por categoria. Os preços são arredondados para baixo: 28 e 27, 76 e 72, 47 e 45, 66 e 63.
- **Elites:** vida x2,5, ATK x1,5 e o triplo do ouro. O blindado tem DEF x2; o explosivo causa 200% do ATK ao morrer.
- **Chefe do estágio 3:** 3300 de vida, 66 de ATK e 44 de DEF, já com a escala e o nível do estágio. Rende 200 de ouro. A cada 10 s, avisa por 1,5 s e investe com 200% do ATK.
- **Moedas do estágio 3:** 360 na primeira vitória e 30 ao repetir. A XP é a mesma dos demais.

### Propostas, para Ph aprovar ou mudar

| Tema | O que foi feito |
|---|---|
| Curandeiro | 70 de ouro, 130 de vida, cura 22, DEF 10, 0,6 cura por segundo, alcance 4, movimento 1. Cura quem tem a menor porcentagem de vida, inclusive heróis; nunca a si mesmo nem a fortaleza. Fica atrás da linha, não ataca e não bloqueia a passagem |
| Características de elite | Veloz: +50% de movimento. Explosivo: raio 1,5, só tropas e heróis do outro lado. Fortalecedor: +20% de ATK aos aliados em raio 3, sem somar com outro nem valer para si |
| Quando vêm elites | Custam 2,5x a tropa. Estágio 4: veloz e blindado, 1 a cada 14 compras. Estágio 5: os quatro tipos, 1 a cada 16 |
| Composição do inimigo | L leve, H pesada, J projéteis, K curandeiro. Estágio 1: LLLLJ; 2: LLLHLLJ; 3: LHLHLJK; 4: LLHLHJLK; 5: LHLHJLK |
| Hargo Vult, o Capataz do Sal | Nome, visual e história. 0,7 ataque por segundo, alcance 1, movimento 0,8 |
| Investida do chefe | Percorre 5 em linha e atinge uma vez cada um no trajeto. Não atinge a fortaleza nem quem está às costas. Sem ninguém por perto, espera. Muralha e escudo reduzem |
| Entrada do chefe | Quando a fortaleza inimiga chega à metade. Ela não perde mais vida até ele cair. Com o campo cheio, a primeira vaga é dele |
| **Inimigo não recruta durante o chefe** | Acrescentado depois de medir. Sem isso, o estágio 3 ficava mais difícil que o 4 e o 5, e Mago, Arqueiro e Clérigo perdiam com frequência. Fica em `renda_com_chefe`, em `dados/regras.tres` |
| Áreas | 1-1 vai do estágio 1 ao 3; 1-2 começa no 4 |
| Quem venceu o estágio 3 antes do chefe | Mantém os estágios liberados. A primeira vitória sobre ele dá a estrela e 240 moedas, uma vez só |
| Herói e chefe caem juntos | Derrota: a vitória exige destruir a fortaleza |

### Equilíbrio medido com a dificuldade escolhida

Os mesmos três jogadores simulados da seção 9, que agora compram as quatro tropas e saem da frente da investida. São jogadores simulados, não pessoas.

**Campanha do zero**, com o que se ganha no caminho e três tempos de reação: 60 vitórias em 60, sempre na primeira tentativa. Duração em segundos e menor vida do herói:

| Estágio (nível do protagonista) | Guerreiro | Mago | Arqueiro | Clérigo |
|---|---|---|---|---|
| 1 (1) | 49 a 57, 88% | 42 a 46, 85% | 41 a 50, 90% | 61 a 65, 71% |
| 2 (1) | 68 a 75, 68% | 61 a 65, 60% | 60 a 65, 71% | 76 a 79, 68% |
| 3 (2), chefe | 109 a 130, 37% | 99 a 171, 45% | 101 a 111, 31% | 120 a 128, 49% |
| 4 (3) | 83 a 89, 63% | 83 a 87, 47% | 68 a 74, 53% | 140 a 152, 30% |
| 5 (4) | 110 a 134, 47% | 103 a 124, 46% | 91 a 135, 38% | 122 a 132, 37% |

**Vitórias por estágio**, em 12 batalhas cada:

| Estágio | Atual (x1) | **E, escolhida** | G |
|---|---|---|---|
| 1 | 12 | **12** | 12 |
| 2 | 12 | **12** | 12 |
| 3 | 10 | **10** | 6 |
| 4 | 12 | **10** | 8 |
| 5 | 12 | **10** | 5 |
| Cuidadoso, comum, iniciante (de 20) | 20, 20, 18 | **19, 20, 15** | 17, 16, 10 |
| Poções por batalha, estágio 5 | 0 | **1,2** | 1,6 |
| Aliados por batalha, estágio 5 | 0,4 | **2,2** | 1,6 |

- **A E continua sendo a recomendada.** O começo é tranquilo, a pressão sobe, e no estágio 5 poções e aliados fazem falta. Na G, o iniciante não venceu nenhum estágio 3 ou 5.
- **O estágio 3 é justo no nível em que se chega nele, o 2,** para o cuidadoso e o comum: 8 vitórias em 8. O iniciante venceu 2 de 4. Perdeu com Mago e Arqueiro, parado ao lado do chefe.
- **Mago e Arqueiro vencem sem comprar aliados só no estágio 1:** o Mago em 3 de 3 partidas da campanha, o Arqueiro em 2 de 3. Do 2 em diante, todos compraram pelo menos um.
- **O Clérigo é o que tem menos folga** nos estágios 4 e 5.
- **"Estágio 12"** com os multiplicadores do 5: 3 vitórias em 12. Eles não servem sem ajuste para estágios adiante.
- A Ultimate continua sem uso nos cinco estágios: só é liberada no nível 10.

## 11. Em aberto, para Ph decidir

- As propostas das seções 8, 9 e 10.
