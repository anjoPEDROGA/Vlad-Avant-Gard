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
- Três espaços de salvamento.
- Loja vendendo poções e melhorias de atributos.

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

## 6. Em aberto, para Ph decidir

- **Valores da Fase 3:** as classes agradaram em termos gerais, mas os valores ainda não foram aprovados um a um.

- **Dificuldade do estágio de teste:** Ph jogou e achou fácil, mas pediu para não priorizar isso agora.
