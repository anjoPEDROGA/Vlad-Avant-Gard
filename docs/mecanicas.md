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

- Quatro classes: Guerreiro, Mago, Arqueiro e Sacerdote.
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

## 3. Suposição ou proposta ainda não aprovada

- Faixa única de combate. Na Fase 2 há 6 fileiras visuais, que servem para as unidades não se cobrirem; o alcance só conta a distância horizontal.
- Todos os nomes, valores e regras da seção 5.
- IA decidindo cinco vezes por segundo.
- Todos os nomes, valores, textos e regras da seção 6.

## 4. Implementado na Fase 2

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

- **Sons provisórios:** 20 efeitos originais, gerados por script. Falta Ph ouvir e dizer se agradam.
- **Sem música:** não dá para julgar por script se uma música é agradável, então ela ficou de fora.
- **Volumes:** geral e efeitos, de 0 a 100% em passos de 10, começando em 80%, e um botão que liga e desliga o som.
- **Pausa:** a batalha silencia, e os botões continuam soando.
- **Ícone provisório:** o Guerreiro da arte provisória.

## 8. Em aberto, para Ph decidir

- **Valores e regras da Fase 4:** em 22/12/2026, Ph decidiu manter a seção 6 como está por enquanto. Regras, atributos e dados serão revistos depois; até lá, continuam provisórios.

- **Valores da Fase 3:** as classes agradaram em termos gerais, mas os valores ainda não foram aprovados um a um.

- **Dificuldade do estágio de teste:** Ph jogou e achou fácil, mas pediu para não priorizar isso agora.
