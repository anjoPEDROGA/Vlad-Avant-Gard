# Complementos de Ph à estrutura do jogo

Duas mensagens de 22/12/2026, copiadas sem alteração. Completam [estrutura-do-jogo.md](estrutura-do-jogo.md) onde ele não trazia números.

## Mensagem 1, das 07:20 UTC

```text
as 4 pendencias que voce levantou anteriormente a repseito de ouro atk e def duração de efeitos e tier de estrelas. 
aqui estao as soluções 1. Ouro inicial e fortaleza aliada
Ouro inicial: 150 em todos os estágios.
Fortaleza aliada: 3.000 de HP × a escala do estágio, de 3.000 no estágio 1 a 8.250 no 36.
2. ATK e DEF dos chefes
Atributo	Valor
ATK	60 × escala do estágio
DEF	40 no estágio 1, +5% do valor base por nível
Ataques/s	0,7
Golpe especial	200% do ATK a cada 10s, com aviso de 1,5s
3. Duração dos efeitos
Habilidade	Efeito	Duração
Muralha	-40% de dano recebido e provocação	5s
Grito de Guerra	+25% de DEF nos aliados	8s
Investida	Empurra 1 de alcance	instantâneo
Nevasca	40% de lentidão	4s
Barreira arcana	Escudo de 200% do ATK	6s
Recuo	30% de lentidão	2s
Chuva de Flechas	3 ondas de dano	1,5s
Escudo (Clérigo)	Escudo de 200% do ATK	6s
O mesmo efeito renova a duração, sem acumular. Entre lentidões diferentes, vale a mais forte.
O escudo acaba quando é consumido ou quando o tempo termina.
Chefes não são empurrados e sofrem metade da lentidão e da provocação.
4. Estrelas e Tiers

O bônus soma, sempre sobre o valor base. A promoção zera a contagem de estrelas, mas mantém o que elas deram.

Evolução	HP e ATK/cura	Vel. de ataque	DEF
Tier 1, sem estrelas	0%	0%	0%
Tier 1, 4 estrelas	+48%	+8%	0%
Tier 2, sem estrelas	+78%	+13%	+20%
Tier 2, 4 estrelas	+126%	+21%	+20%
```

## Mensagem 2, das 07:23 UTC

```text
1. Velocidade de movimento dos heróis

Cada classe tem um valor fixo, e o protagonista anda o dobro, para você conseguir reposicionar.

Classe	Como aliado	Como protagonista
Guerreiro	1,2	2,4
Mago	1,0	2,0
Arqueiro	1,3	2,6
Clérigo	1,0	2,0

Assim os aliados não disparam na frente das tropas, que andam entre 0,8 e 1,4.

2. Área das habilidades

Usar a mesma unidade do alcance (1 = 60 px). Como há uma só rota, o raio conta apenas a distância horizontal.

Classe	Áreas
Guerreiro	Investida avança 3 · Muralha provoca em 3 · Giro 2 · Grito 5
Mago	Bola de Fogo raio 2 · Nevasca 3 · Meteoro 4 (todos lançados a até 7) · Barreira em si
Arqueiro	Perfurante linha de 10 · Chuva raio 2, a até 7 · Recuo salta 2 · Tiro Certeiro alcance 10
Clérigo	Cura alcança 5 · Escudo raio 4 · Julgamento raio 2,5, a até 4 · Bênção raio 6
3. Nível do inimigo

Nível = 1 + arredondar((estágio − 1) × 29 ÷ 35). Dá nível 1 no estágio 1, 10 no 12, 20 no 24 e 30 no 36, igual à curva dos heróis.

O nível não aumenta de novo o HP e o ATK, que já seguem a escala do estágio.
As tropas dos dois lados usam o nível do estágio no K.
A DEF delas também deve crescer 5% por nível. Sem isso, a redução da infantaria pesada cairia de 33% para cerca de 17% no fim da região, sem promoção.
```
