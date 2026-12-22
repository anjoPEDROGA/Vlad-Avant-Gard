# Vlad Avant-Gard

Jogo 2D de ação e estratégia em rolagem lateral, com temática de fantasia, para Windows. É inspirado no Brave Heroes original, da Com2uS (2013).

**Situação atual:** Fase 7 pronta para Ph avaliar. O jogo é um único `.exe`, com campanha de cinco estágios, quatro heróis que sobem de nível, quatro habilidades cada, Mana, Ultimate, salvamento e sons. Arte, sons, nomes e valores são provisórios. Veja o [ROADMAP.md](ROADMAP.md).

## Requisitos

- Windows 64 bits
- Godot 3.6.3 Standard, 64 bits (não usar a versão Mono/.NET nem o Godot 4)
- Placa de vídeo compatível com OpenGL ES 2.0

Computador de referência: Intel Core i5-2430M, Intel HD Graphics 3000 (driver 9.17.10.4459), 6 GB de RAM, tela 1366x768 a 60 Hz, Windows 10 Pro build 19045.

## Jogar pelo .exe

Abra `build\VladAvantGard.exe` com dois cliques. Ele não precisa do Godot nem do projeto e pode ser copiado para outra pasta. O executável não é assinado, então o Windows pode mostrar um aviso na primeira vez em outro computador.

Para gerar de novo, no PowerShell:

```powershell
C:\Vlad-Avant-Gard\ferramentas\exportar.ps1
```

É preciso ter o modelo de exportação oficial `windows_64_release.exe`, do Godot 3.6.3 Standard, em `%APPDATA%\Godot\templates\3.6.3.stable\`. A pasta `build/` não vai para o Git.

## Como abrir o projeto

1. Abra `C:\Godot\Godot_v3.6.3-stable_win64.exe`.
2. Clique em **Importar** e escolha `C:\Vlad-Avant-Gard\project.godot`.
3. Pressione **F5** para executar.

Para jogar sem abrir o editor, no PowerShell:

```powershell
C:\Godot\Godot_v3.6.3-stable_win64.exe --path C:\Vlad-Avant-Gard
```

## Como jogar

1. **Novo Jogo:** escolha um espaço e o primeiro herói. Os outros três também são seus.
2. **Mapa:** escolha um estágio liberado. Vencer libera o seguinte.
3. **Herói:** veja nível, atributos e habilidades de cada um, e escolha o protagonista. Trocar é livre.
4. **Loja:** aprimore habilidades já liberadas, até o nível 3.
5. **Pronto:** confira o estágio, troque de protagonista se quiser e inicie a batalha.
6. O jogo salva sozinho após cada batalha, compra ou troca de protagonista.

Vencer dá XP ao protagonista e aos heróis aliados comprados naquela batalha. As habilidades são liberadas nos níveis 1, 3, 7 e 10.

Salvamentos de versões anteriores abrem normalmente. O arquivo original fica guardado na mesma pasta, com `versao1` ou `versao2` no nome.

O `.exe` e o projeto usam a mesma pasta. Os salvamentos e as configurações ficam em `%APPDATA%\Godot\app_userdata\Vlad Avant-Gard\`.

## Controles

Nos menus, use o mouse ou as setas e Enter. Na campanha, 1 a 4 trocam de aba e Esc volta ao menu.

| Tecla na batalha | Ação |
|---|---|
| Esc | Pausar, continuar ou abandonar |
| A / D ou setas | Mover o herói |
| Espaço ou J | Atacar (pode segurar) |
| Q, E e X | Habilidades: gastam Mana e têm recarga |
| C | Ultimate: sai com a barra em 100%, sem gastar Mana |
| F e G | Poção de Vida e Poção de Mana, pagas com o ouro da batalha |
| 1 e 2 | Recrutar Soldado e Atirador |
| 3, 4 e 5 | Recrutar os heróis aliados |
| F11 | Janela ou tela cheia, em qualquer tela |

Habilidades, poções e recrutamento também têm botões na tela.

Vença destruindo a fortaleza inimiga. Você perde se a sua fortaleza cair ou se o herói morrer. Todos os números ficam nos arquivos de `dados/`; os que valem para o jogo inteiro, em `dados/regras.tres`.

## Batalha de teste

A batalha avulsa da Fase 3 continua disponível fora do menu e não usa salvamentos. Depois do fim, R reinicia e T troca de classe.

```powershell
C:\Godot\Godot_v3.6.3-stable_win64.exe --path C:\Vlad-Avant-Gard res://cenas/telas/tela_batalha.tscn
```

## Testes funcionais

```powershell
C:\Vlad-Avant-Gard\testes\funcionais\executar.ps1
```

Roda até quatro processos ao mesmo tempo, sem janela e sem som: batalha, classes, regras das Fases 6 e 7, partidas completas, campanha, áudio e a campanha inteira com cada protagonista. No fim, abre uma janela por alguns segundos para testar tela cheia e vsync: feche o jogo antes. O código de saída é a quantidade de reprovações e erros e o log fica em `testes/funcionais/resultados/`. Os testes usam uma pasta própria em `%TEMP%` e não tocam nos salvamentos de quem joga.

Para testar o `.exe`, copiado para fora do projeto:

```powershell
C:\Vlad-Avant-Gard\testes\executavel\executar.ps1
```

## Medir o equilíbrio

`testes/equilibrio/simular.gd` joga sozinho, com `--classe=1` a `4`, e escreve uma linha por partida. `--parte=campanha` mede a progressão real; `--parte=alternativas`, outros valores para o inimigo, sem mudar os dados do jogo. Não aprova nem reprova.

## Benchmark

Fica em `testes/benchmark/` e não faz parte do jogo. No PowerShell:

```powershell
C:\Vlad-Avant-Gard\testes\benchmark\executar.ps1 -Serie curta
```

`-Serie longa` executa a sequência completa, de cerca de 17 minutos. Feche navegadores e o Godot antes. O benchmark com IA e combate fica em `testes/benchmark_ia/` e aceita as mesmas séries e também `-Serie media`, de menos de 5 minutos. Com `-Completo`, inclui habilidades, projéteis e heróis aliados; com `-Som`, os sons. `-Exe` mede uma versão release, gerada por `ferramentas\exportar.ps1 -Teste`. Metodologia e resultados: [docs/desempenho.md](docs/desempenho.md).

## Documentação

- [ROADMAP.md](ROADMAP.md): fases e situação
- [CHANGELOG.md](CHANGELOG.md): alterações
- [docs/arquitetura.md](docs/arquitetura.md): organização técnica
- [docs/mecanicas.md](docs/mecanicas.md): mecânicas e estado de definição
- [docs/estrutura-do-jogo.md](docs/estrutura-do-jogo.md) e [complementos](docs/estrutura-do-jogo-complementos.md): regras e números definidos por Ph
- [docs/desempenho.md](docs/desempenho.md): medições
- `readme0.txt` e `readme1.txt`: textos originais do projeto, preservados
