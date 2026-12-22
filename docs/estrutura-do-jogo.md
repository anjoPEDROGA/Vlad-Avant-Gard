# VLAD AVANT-GARD — Estrutura do jogo

22 de dez. de 2026 · @Ph

Estratégia e ação 2D lateral com elementos de RPG, em fantasia medieval sombria. O jogador controla um herói em batalha, lidera aliados, invoca tropas e avança numa campanha narrativa. Princípios: combate acessível, estratégia relevante, heróis distintos, progressão significativa, mundo consistente e expansão modular.

## Combate

- Arena lateral com uma rota: fortaleza aliada à esquerda, inimiga à direita, sem exploração livre.
- Protagonista controlado: movimento horizontal, ataque básico, habilidades manuais e recursos de recuperação (poções e outros).
- Aliados, tropas e inimigos agem sozinhos, por lógica própria em GDScript.
- Vitória padrão: destruir a fortaleza inimiga. Derrota padrão: perder a fortaleza aliada.
- A morte do protagonista pode ser derrota, conforme o estágio. Objetivos são configuráveis.
- Até 4 heróis aliados além do protagonista, podendo repetir classe.
- Máximo de 64 unidades em campo, somando os dois lados.

## Heróis e habilidades

- Classes: Guerreiro, Mago, Arqueiro e Clérigo, cada uma com vários heróis.
- Cada herói tem identidade, atributos, história, equipamentos, nível e XP próprios.
- Qualquer herói desbloqueado pode ser o protagonista. XP só para quem participa da batalha.
- Quatro habilidades por herói: H1, H2, H3 e Ultimate, que podem ser desbloqueadas e aprimoradas.
- Mana máxima 100, com regeneração própria por classe. A Ultimate usa barra separada, de 0 a 100%.
- A recarga cai com a campanha e com equipamentos (CDR), que tem teto por classe.

## Tropas

- Categorias: infantaria leve, infantaria pesada, projéteis e curandeiros.
- Independentes dos heróis, custam ouro de batalha. Um tipo-base cada, sem ramificações.
- Progressão por categoria, compartilhada por todas as unidades dela. Inimigos podem usar as mesmas categorias.
- Cada estrela melhora HP, dano e velocidade de ataque. O Tier tem 4 estrelas, e a 5ª promove e zera a contagem.
- O chefe que encerra uma área dá 1 estrela a todas as categorias. Nova carreira começa do zero.

## Equipamentos

- Cinco espaços: arma, armadura, elmo ou tiara, anel e colar. Sem conjunto obrigatório.
- Compartilhados entre heróis compatíveis da mesma classe. Mago não usa espada, Arqueiro não usa cajado, Guerreiro não usa arco, Clérigo tem conjunto próprio.
- Fontes: loja, estágios, chefes, missões e eventos.
- Raridades de referência: comum, incomum, raro, épico e lendário, mais únicos de chefes.

## Economia e repetição

- Ouro de batalha (inicial, abates, objetivos e eventos) não se converte em moeda permanente. XP é um recurso à parte.
- Moedas permanentes compram equipamentos, itens e melhorias de heróis e tropas. Melhorias permanentes só na loja, com exceção das estrelas de tropas dadas por chefes.
- A primeira vitória dá recompensas integrais e desbloqueios. Repetições não dão estrelas nem desbloqueios de novo.
- Repetir não pode render mais que avançar. Chefes repetidos podem dar moedas reduzidas e materiais.
- Recompensas únicas são registradas por estágio e classe utilizada. O bônus por repetir com outra classe é pequeno ou cosmético.

## Campanha

- Hierarquia: mundo, região, mapa, área e estágio. A 1ª região tem 3 mapas, cada um com 3 áreas de 3, 4 e 5 estágios (36 no total). Nas demais, a quantidade pode variar. Cada área termina em um chefe.
- Predominantemente linear, com ramificações opcionais possíveis.
- Tipos de estágio: comum, resistência, eliminação, defesa especial, chefe e evento.
- Chefes são únicos, com mecânicas próprias. Os regionais importantes encerram suas regiões.
- Narrativa em três camadas: mundo, regiões e personagens.

## Técnica e salvamento

- Godot 3.6.3, GDScript, GLES2, sem internet nem IA generativa.
- Máquina de referência: i5-2430M, 6 GB de RAM, HD Graphics 3000, Windows 10 Pro.
- IA em intervalos, física simples, poucos cálculos entre unidades e benchmarks a cada sistema novo.
- O salvamento precisa deixar de fixar a classe por slot.

## Etapa 3: heróis e combate (base de teste aprovada)

| Classe (nível 1) | HP | ATK | DEF | Regen de Mana/s | Ataques/s | Alcance |
| --- | --- | --- | --- | --- | --- | --- |
| Guerreiro | 1.200 | 60 | 60 | 2 | 1,0 | 1 |
| Mago | 640 | 96 | 15 | 4 | 0,7 | 5 |
| Arqueiro | 760 | 64 | 20 | 3,5 | 1,2 | 7 |
| Clérigo | 920 | 48 | 35 | 5 | 0,9 | 4 |

Esse é o padrão da classe, e cada herói varia até ±10%, compensando em outro atributo. Por nível, sobre o valor base: HP +8%, ATK +7%, DEF +5% e Regen +2%, até o nível 30.

Dano = ATK × multiplicador × K / (K + DEF do alvo), com K = 100 mais 5% por nível do atacante. O Mago ignora 40% da DEF.

| Classe | H1 (mana / recarga) | H2 | H3 | Ultimate | Bônus de carga | Teto de CDR |
| --- | --- | --- | --- | --- | --- | --- |
| Guerreiro | Investida 150% (20 / 8s) | Muralha, -40% dano (30 / 15s) | Giro 120% (25 / 10s) | Grito de Guerra, +25% DEF | +0,5% por golpe recebido | 30% |
| Mago | Bola de Fogo 180% (40 / 6s) | Nevasca 80% (60 / 14s) | Barreira 200% (30 / 15s) | Meteoro 400% | +1% por inimigo extra em área | 30% |
| Arqueiro | Perfurante 160% (25 / 7s) | Chuva 3 × 60% (40 / 12s) | Recuo 100% (20 / 10s) | Tiro Certeiro 600% | +3% por abate | 30% |
| Clérigo | Cura 350% (30 / 5s) | Escudo 200% (45 / 12s) | Julgamento 170% (35 / 10s) | Bênção, cura 300% em área | +5% por cura usada | 25% |

- Desbloqueio: H1 no nível 1, H2 no 3, H3 no 7 e Ultimate no 10.
- A Ultimate carrega 2% por segundo em combate, mais o bônus da classe.
- A campanha reduz as recargas em 3% por mapa concluído, à parte do CDR.

## Etapa 3: tropas e ouro (base de teste aprovada)

Valores no Tier 1, sem estrelas.

| Tropa | Custo | HP | ATK | DEF | Ataques/s | Alcance | Movimento |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Infantaria leve | 30 | 140 | 14 | 10 | 1,1 | 1 | 1,4 |
| Infantaria pesada | 80 | 380 | 20 | 50 | 0,7 | 1 | 0,8 |
| Projéteis | 50 | 110 | 18 | 5 | 0,9 | 5 | 1,0 |
| Curandeiro | 70 | 130 | cura 22 | 10 | 0,6 | 4 | 1,0 |

- Sobre o valor base, cada estrela dá +12% de HP e ATK/cura e +2% de velocidade de ataque.
- A promoção de Tier (5ª estrela) dá +30% de HP e ATK/cura, +5% de velocidade e +20% de DEF.
- Ouro: 4 por segundo, mais 40% do custo de cada unidade inimiga abatida. Herói aliado custa 250.
- A loja não vende estrelas, só bônus menores, como até 10% de desconto na invocação.

## Etapa 3: inimigos e chefes (base de teste aprovada)

- Comuns usam as quatro tropas, com os mesmos valores-base.
- Escala: +5% de HP e ATK por estágio, de ×1,0 no estágio 1 a ×2,75 no 36. O nível do inimigo vai de 1 a 30.
- O forte inimigo tem 2.000 de HP e recebe 5 de ouro por segundo no estágio 1, ambos com a mesma escala.
- Elites: HP ×2,5, ATK ×1,5 e uma característica (blindado com DEF ×2, veloz, explosivo ou fortalecedor).
- Ouro por abate: comum 40% do custo, elite o triplo disso, chefe 200.
- Chefes têm 3.000 de HP × a escala do estágio. Nenhum exige uma classe específica.

| Mapa e área | Mecânica do chefe | Resposta |
| --- | --- | --- |
| 1-1 | Investida anunciada | Bloquear ou recuar |
| 1-2 | Invoca enxames | Dano em área |
| 1-3 | Escudo frontal | Atacar na abertura do golpe |
| 2-1 | Voa por períodos | Alcance ou habilidades |
| 2-2 | Marca e salta na retaguarda | Proteger os projéteis |
| 2-3 | Totens que o curam | Destruir os totens |
| 3-1 | Zonas de fogo | Reposicionar |
| 3-2 | Ergue os mortos caídos | Matar rápido, evitar tropas fracas |
| 3-3 | Três fases que combinam as anteriores | Time equilibrado |

## Etapa 3: equipamentos (base de teste aprovada)

Todo bônus é uma porcentagem do atributo base do próprio herói. Cada peça equipada fica com um herói por vez. Não há forja por enquanto.

| Espaço | Principal | Secundários |
| --- | --- | --- |
| Arma | ATK | Velocidade de ataque, CDR |
| Armadura | HP ou DEF | Regen |
| Elmo ou tiara | DEF ou HP | Regen, carga da Ultimate |
| Anel | ATK ou velocidade | CDR |
| Colar | Regen ou HP | CDR, carga da Ultimate |

Armas: Guerreiro usa espada, machado ou martelo; Mago, cajado ou orbe; Arqueiro, arco ou besta; Clérigo, maça ou cetro.

| Raridade (Tier 3) | Principal por peça | Linhas secundárias | Preço |
| --- | --- | --- | --- |
| Comum | +3% | 0 | 150 |
| Incomum | +5% | 0 | 350 |
| Raro | +7% | 1 | 800 |
| Épico | +9% | 1 | 1.800 |
| Lendário | +12% | 2 | 4.000 |

- Há um Tier por mapa: os Tiers 1, 2 e 3 valem 60%, 80% e 100% dos bônus e custam 50%, 75% e 100% do preço.
- Por linha: CDR até 6% (respeitando o teto da classe), velocidade até 6% e carga da Ultimate até 10%.
- Únicos de chefe têm força de Épico mais um efeito exclusivo, sem cópias. A venda devolve 25%.

## Etapa 3: moedas e XP (base de teste aprovada)

- 1ª vitória: 100 moedas no estágio 1, mais 10 por estágio seguinte. Contra chefe, o triplo.
- Repetição: 25% das moedas normais (sem o triplo) e 25% da XP. Derrota não dá XP.
- A 1ª região rende cerca de 15.000 moedas sem repetir. Os materiais de chefe ficam reservados para a forja.
- Herói extra: 1.000. Habilidade nos níveis 2 e 3 (+10% de efeito cada): 400 e 800.
- Desconto de tropa por categoria: 5% por 600 e 10% por mais 1.200.
- XP para subir do nível n: 100 + 40 × (n − 1). XP da 1ª vitória no estágio e: 52 + 26 × e.
- O herói chega ao nível 10 no fim do mapa 1, ao 20 no fim do mapa 2 e ao 30 no estágio 36.
- Protagonista e heróis comprados recebem a XP inteira na vitória. Quem está abaixo do protagonista ganha +50% até alcançá-lo.

## Etapa 3: poções e heróis (aprovado)

| Poção (só protagonista) | Efeito | Ouro | Recarga | Máximo por estágio |
| --- | --- | --- | --- | --- |
| Vida | 35% do HP | 60 | 30s | 2 |
| Mana | 40 de Mana | 40 | 30s | 2 |

- Herói aliado derrotado pode ser recomprado após 30s por 250.
- Quando a morte não é derrota, o protagonista volta após 15s. HP e Mana voltam cheios entre estágios.

| Classe | Inicial | Segundo estilo | Terceiro estilo |
| --- | --- | --- | --- |
| Guerreiro | Defensor | Berserker | Lanceiro |
| Mago | Fogo | Gelo | Necromante |
| Arqueiro | Atirador | Caçador | Besteiro |
| Clérigo | Curandeiro | Paladino | Oráculo |

- Os 4 iniciais são de graça, 4 vêm dos chefes 1-3, 2-1, 2-3 e 3-2, e 4 são vendidos na loja.
- O mesmo herói não aparece duas vezes em campo.

## Do protótipo atual para o projeto

O [repositório](https://github.com/anjoPEDROGA/Vlad-Avant-Gard) tem um protótipo jogável com 5 estágios e valores fictícios. Os números deste documento passam a ser a referência, ainda sem teste em jogo. No código, Sacerdote passa a se chamar Clérigo.

Conversão de unidades e ordem de implementação (propostas):

- Alcance 1 = 60 px; movimento 1,0 = 70 px/s; intervalo de ataque = 1 ÷ ataques por segundo.

1. DEF, Mana e fórmula de dano.
2. H3 e Ultimate.
3. Níveis, XP e protagonista selecionável, com migração dos salvamentos.
4. Quatro tropas, estrelas e o primeiro chefe.
5. Equipamentos.
6. Expansão até 36 estágios.
