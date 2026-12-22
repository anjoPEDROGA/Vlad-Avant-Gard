# Alterações

## Fase 8 (22/12/2026, aguardando avaliação de Ph)

Etapa 4 do documento [estrutura-do-jogo.md](docs/estrutura-do-jogo.md): quatro tropas, estrelas, elites e o primeiro chefe.

### Adicionado
- Curandeiro e, para o jogador, Infantaria pesada. Os dois lados têm as mesmas quatro tropas.
- Estrelas por categoria, com promoção para o Tier 2 na quinta, e a aba Tropas.
- Descontos de tropa na Loja: 5% por 600 moedas e 10% por mais 1200.
- Elites nos estágios 4 e 5: blindado, veloz, explosivo e fortalecedor, cada um com símbolo próprio.
- Hargo Vult, chefe do estágio 3, com investida anunciada, barra própria e fortaleza protegida enquanto ele vive.
- 4 sons provisórios e 19 testes novos.

### Alterado
- **Dificuldade "Desafio crescente"**, escolhida por Ph: fortaleza e ouro do inimigo de x1,5 a x2,5 do estágio 1 ao 5. Os multiplicadores ficam nos dados de cada estágio.
- Soldado e Atirador passam a se chamar Infantaria leve e Projéteis.
- Teclas: 1 a 4 recrutam tropas, e os heróis aliados vão de 5 em diante. Na campanha, 1 a 5 trocam de aba.
- Estágio 3: 360 moedas na primeira vitória e 30 ao repetir.
- Composição das tropas inimigas nos cinco estágios.
- **Salvamentos:** formato 4, com conversão automática e o original guardado.

### Medido
- 64 unidades, com Curandeiros, elites e chefe: 59,69 FPS com vsync e 123,23 sem.
- Campanha com jogador simulado: 60 vitórias em 60. Detalhes em [docs/mecanicas.md](docs/mecanicas.md).

### Testes alterados porque a regra mudou
- Nomes, teclas e ordem das tropas; vida das fortalezas inimigas; moedas do estágio 3.
- Vitórias simuladas no estágio 3 passam pelo chefe.
- Multidão mista (38): inclui Curandeiros, que não lutam. Quem sobra são só eles.
- O jogador simulado compra as quatro tropas, sai da frente da investida, não atira na fortaleza protegida e, se luta de longe, se afasta do chefe. O iniciante não se afasta.

## Fase 7 (22/12/2026, aguardando avaliação de Ph)

Etapa 3 do documento [estrutura-do-jogo.md](docs/estrutura-do-jogo.md): níveis, XP e protagonista selecionável.

### Adicionado
- Quatro heróis com nome e história provisórios: Branoc, Ysmer, Talvar e Odran.
- Níveis 1 a 30, com vida, ATK, DEF e Mana crescendo pelos números do documento.
- XP para o protagonista e para os heróis aliados comprados na batalha, com 50% a mais para quem está atrás.
- Habilidades liberadas nos níveis 1, 3, 7 e 10, também para os aliados.
- Aprimoramento de habilidades na Loja, até o nível 3, por 400 e 800 moedas.
- Troca livre de protagonista nas abas Herói e Pronto.
- Resultado com a XP, a barra e a subida de nível de cada herói.
- 14 testes novos, e o simulador mede também a progressão real e alternativas de equilíbrio.

### Alterado
- Moedas por vitória: 100 no estágio 1 e mais 10 por estágio. Repetir rende 25% das moedas e da XP.
- **Salvamentos:** formato 3. Os das versões anteriores são convertidos sozinhos, e o original fica guardado. A classe antiga vira o protagonista, com a XP dos estágios já vencidos.
- **Investida**, por decisão de Ph: para no primeiro inimigo, que é o único atingido e empurrado. Sem alvo à frente, é recusada.
- A Ultimate não carrega enquanto está bloqueada.
- Até quatro heróis aliados por batalha. Hoje há três disponíveis, porque o protagonista não se repete.

### Removido
- Melhorias de Vida, Dano e Recarga. As moedas gastas são devolvidas uma única vez, pelo valor pago.

### Medido
- 64 unidades: 59,69 FPS com vsync e 164,34 sem. O pico da simulação vem sobretudo do próprio benchmark, que repõe até 32 unidades em um quadro. Detalhes em [docs/desempenho.md](docs/desempenho.md).
- Equilíbrio, sem ajustar nada: 60 vitórias em 60 com o jogador simulado. Alternativas em [docs/mecanicas.md](docs/mecanicas.md).

### Testes alterados porque a regra mudou
- Campanha (39 a 56): heróis no lugar da classe fixa, moedas novas e aprimoramentos no lugar das melhorias.
- Sons (59): heróis no nível 10, para as quatro habilidades tocarem.
- Guerreiro (20): a Investida para no contato, em vez de andar sempre 180 px.
- Jornada e testes do `.exe`: valores novos de moedas, XP e preço.

## Fase 6 (22/12/2026, aguardando avaliação de Ph)

Etapas 1 e 2 do documento [estrutura-do-jogo.md](docs/estrutura-do-jogo.md): combate novo completo.

### Adicionado
- DEF e fórmula de dano com K por nível. O Mago ignora 40% da DEF.
- Mana, com regeneração própria de cada classe, e barra da Ultimate, com bônus de carga por classe.
- Quatro habilidades por classe, 16 no total, usadas também pelos heróis aliados.
- Provocação, empurrão, proteção contra dano e investida. Resistência de chefe pronta nos dados.
- Ouro com o passar do tempo. O inimigo também tem ouro e compra as próprias tropas.
- Escala e nível por estágio.
- Barras de Mana e Ultimate, e o motivo do bloqueio em cada habilidade e poção.
- 8 sons provisórios e 11 testes de regras. Simulador para medir o equilíbrio.

### Alterado
- Todos os números de heróis, tropas, fortalezas, ouro e poções seguem o documento.
- Sacerdote passa a se chamar Clérigo.
- Poções são pagas com o ouro da batalha, com recarga de 30 s e dois usos por estágio.
- Herói aliado custa 250, volta após 30 s e entra com a vida cheia.
- A melhoria Dano aumenta o ATK, e com ele curas e escudos.
- Aba Herói e escolha de classe mostram ATK, DEF, Mana e as quatro habilidades.
- **Salvamentos:** formato 2. Os antigos são convertidos sozinhos, e o arquivo original fica guardado. As poções em estoque viram moedas, pelo preço pago.

### Medido
- 64 unidades: 59,69 FPS com vsync e 128,52 sem.
- Equilíbrio, sem ajustar nada: 60 vitórias em 60 com o jogador simulado, e a Ultimate não carregou em nenhuma. Detalhes em [docs/mecanicas.md](docs/mecanicas.md).

### Removido
- Poção de Fúria, ondas fixas de inimigos e compra de poções com moedas. A Loja avisa que está sem itens até a etapa dos equipamentos.

### Testes alterados porque a regra mudou
- Classes, habilidades, poções, efeitos, heróis aliados e fortaleza: valores esperados recalculados à mão.
- Ouro: com a renda por segundo, 10 s sem abates agora rendem 40.
- Loja e estoque: deram lugar a "Loja sem itens" e à conversão do salvamento antigo.
- Multidão: fortalezas de 3000 para 1000 de vida, só nesse teste, para as poucas tropas que sobram terminarem dentro dos 180 s. A regra "ninguém preso" não mudou.

## Fase 5 (concluída em 22/12/2026)

### Avaliação
- Ph abriu o `.exe`, confirmou que o progresso foi mantido e relatou que por enquanto está tudo tranquilo.

### Adicionado
- **Jogo em um único `.exe`**, de 64 bits, que não precisa do Godot nem do projeto. `ferramentas/exportar.ps1` gera de novo.
- 20 sons provisórios originais, criados por script. Volume geral, volume dos efeitos e botão de som nas configurações.
- Limites de vozes e de repetição, e um limitador, para uma batalha cheia não estourar.
- Ícone provisório.
- 9 testes de áudio e do desvio visual, e testes do próprio `.exe`, com fechamento e reabertura de verdade.

### Alterado
- Perto das fortalezas, cada fileira aparece um pouco deslocada em relação à de trás. Só o desenho mudou: as partidas terminam com os mesmos números.
- O carregamento prepara uma parte por quadro.
- Nenhuma regra, atributo, preço, recompensa ou dificuldade mudou.

### Corrigido
- **Sobreposição perto da fortaleza inimiga:** a parte coberta dos corpos caiu de cerca de 26% para 10%, na média das quatro classes.
- **Engasgo no carregamento:** o pior quadro caiu de 96 para 33 ms na mesma medição. Na Fase 4 tinha chegado a 139 ms.
- **Testes interrompidos contavam como aprovados:** um erro de script no meio de um teste não o reprovava. Agora reprova. O executor já acusava esses erros pelo console.
- **Teste de reinício:** contava ouvintes de um sinal e não previa o serviço de áudio. Agora confere quais são e que nenhum se repete.

### Medido
- Benchmark principal com 32, 48 e 64 unidades: 59,69, 59,30 e 59,33 FPS com vsync. O limite de 64 unidades fica mantido.

### Investigado, sem mudança
- **F11:** a troca causa um único quadro longo, de 34 ms ao entrar e 51 ms ao sair. Os "50 FPS" vistos antes eram a primeira leitura do contador.

### Fora desta fase
- Música: não dá para julgar por script se é agradável.

## Fase 4 (concluída em 22/12/2026)

### Avaliação
- Ph considerou o resultado ótimo por enquanto e manteve as regras e os valores atuais. O ajuste de regras, atributos e dados fica para depois.

### Adicionado
- Menu principal, configurações de tela cheia e vsync, e três espaços de salvamento.
- Salvamento versionado, com gravação em arquivo temporário e cópia do anterior. Arquivo danificado ou de outra versão não é apagado.
- Campanha com Mapa, Herói, Loja e Pronto, cinco estágios em sequência e moedas permanentes.
- Melhorias de Vida, Dano e Recarga, com cinco níveis.
- Tela de carregamento com 16 mensagens originais.
- Painel de resultado com a recompensa, nova tentativa após derrota, pausa e abandono.
- Cores próprias para cada estágio.
- 20 testes da campanha e quatro campanhas completas, uma por classe.

### Alterado
- O jogo abre no menu. A tela técnica e a batalha de teste continuam disponíveis por linha de comando.
- O F11 agora fica gravado nas configurações.
- Tropas e inimigos ficaram menores na tela, e as fileiras, mais afastadas. Vida, dano, velocidade e alcance não mudaram.

### Corrigido
- **Amontoado perto da fortaleza inimiga:** na medição com as quatro classes, a parte coberta dos corpos caiu de cerca de 39% para 26%. Ainda há sobreposição entre fileiras vizinhas.
- **Pontinho marrom perto dos soldados:** a ponta da lança passava para a célula vizinha do atlas. O gerador agora corta o desenho na borda.
- **Tempo mínimo do carregamento:** ficava um pouco abaixo de 2 s, porque contava a troca de tela. Encontrado durante a própria fase.

## Fase 3 (concluída em 21/12/2026)

### Avaliação
- Ph jogou e relatou que tudo funciona bem e que as classes ficaram boas.
- O benchmark principal foi adiado para a Fase 5, ou antes se surgir lentidão. Nesta fase só houve a checagem curta.

### Adicionado
- Classes Guerreiro, Mago, Arqueiro e Sacerdote, com duas habilidades cada. A lista de habilidades não tem tamanho fixo e foi testada com quatro.
- Efeitos combináveis: dano, cura, reforço, lentidão e escudo.
- Projéteis reaproveitados, com limite nos dados do estágio.
- Heróis aliados recrutados com ouro, com IA própria.
- Poção de Vida e Poção de Fúria.
- Atirador e inimigo resistente, este misturado nas ondas.
- Tela de escolha de classe e botão "Trocar classe" no fim da batalha.
- HUD com recargas, poções, custos e motivo de cada bloqueio.
- 20 testes da Fase 3 e 5 de partida completa. A execução agora roda três suítes em paralelo.
- Cenário `-Completo` no benchmark com IA. Só a checagem curta foi executada.

### Alterado
- O herói provisório da Fase 2 virou o Guerreiro, com os mesmos valores (`dados/unidades/heroi_provisorio.tres` passou para `dados/classes/guerreiro.tres`).
- O HUD se atualiza no máximo uma vez por quadro, em vez de uma vez por morte ou recrutamento.
- O jogador simulado usa heróis aliados, habilidades e poções. Só com soldados, ele perdia para as novas ondas.

### Corrigido durante a fase
- Duas habilidades pedidas no mesmo instante: a segunda apagava a primeira. Agora saem em sequência.
- Erro no HUD quando o herói morria em um estágio que não termina com a morte dele.
- Risco fino na tela, vindo de um desenho encostado na borda da célula do atlas.

## Fase 2 (executada em 21/12/2026)

### Adicionado
- Primeira batalha jogável: herói controlado pelo teclado, soldado e inimigo com IA própria, duas fortalezas, ouro, recrutamento, vitória, derrota e reinício.
- Dados de unidades e do estágio de teste em `dados/`.
- HUD provisório e botão "Iniciar batalha de teste" na tela técnica.
- Arte provisória original, gerada por `ferramentas/gerar_arte_provisoria.gd`.
- Testes funcionais em `testes/funcionais/`: os 18 exigidos e 3 extras (multidão, partida completa e derrota por inatividade).
- Benchmark com IA e combate em `testes/benchmark_ia/`.

### Medido
- 32, 48 e 64 unidades com IA e combate: 59,69 FPS com vsync, igual à Fase 1, com mais uso de processador. Detalhes em `docs/desempenho.md`.
- Ph jogou a batalha e relatou que tudo funciona bem e que está fácil.

### Decidido
- A morte do herói encerra a batalha com derrota.

### Alterado
- O F11 passou da tela técnica para o serviço `scripts/servicos/janela.gd`, porque agora duas telas precisam dele.

### Corrigido durante a fase
- Unidades na fila da fortaleza ficavam paradas ou se sobrepunham. Agora quem ataca encosta na fortaleza e a troca de fileira só acontece com espaço livre.
- O alcance do herói era menor que o dos inimigos, e ele apanhava sem poder responder.
- Parte do céu não era desenhada.

## Fase 1 (concluída e aprovada em 21/12/2026)

### Adicionado
- `project.godot` para o Godot 3.6.3: GLES2, 1366x768, esticamento "2d" com proporção preservada, vsync e batching ligados.
- Estrutura modular de pastas. As que ainda não têm conteúdo guardam só um `.gitkeep`.
- Tela técnica `cenas/telas/inicial.tscn`, com F11 para alternar janela e tela cheia. Não é o menu do jogo.
- Benchmark independente em `testes/benchmark/`, com arte provisória gerada por script.
- `README.md`, `ROADMAP.md`, `CHANGELOG.md` e documentos em `docs/`.

### Medido
- 32, 48 e 64 unidades em tela cheia e 64 em janela, sem quadros acima de 33,3 ms. Detalhes em `docs/desempenho.md`.
- Ph não notou piscadas nem falhas de imagem em nenhum dos testes (relato de 21/12/2026).

### Observação
- Ao abrir o projeto, o editor reescreveu `project.godot` e omitiu os valores iguais ao padrão (janela redimensionável, vsync, batching e MSAA desligado). Eles continuam valendo.

### Preservado
- `readme0.txt` e `readme1.txt`, sem alterações. Cópia feita antes da fase em `C:\Vlad-Avant-Gard-backup-20261221-2213`.
