# Vlad Avant-Gard

Jogo 2D de ação e estratégia em rolagem lateral, com temática de fantasia, para Windows. É inspirado no Brave Heroes original, da Com2uS (2013).

**Situação atual:** Fase 3 concluída. A batalha de teste tem quatro classes, habilidades, poções e heróis aliados. Houve só uma checagem curta de desempenho nesta fase; o benchmark principal foi adiado. Veja o [ROADMAP.md](ROADMAP.md).

## Requisitos

- Windows 64 bits
- Godot 3.6.3 Standard, 64 bits (não usar a versão Mono/.NET nem o Godot 4)
- Placa de vídeo compatível com OpenGL ES 2.0

Computador de referência: Intel Core i5-2430M, Intel HD Graphics 3000 (driver 9.17.10.4459), 6 GB de RAM, tela 1366x768 a 60 Hz, Windows 10 Pro build 19045.

## Como abrir

1. Abra `C:\Godot\Godot_v3.6.3-stable_win64.exe`.
2. Clique em **Importar** e escolha `C:\Vlad-Avant-Gard\project.godot`.
3. Pressione **F5** para executar e clique em **Iniciar batalha de teste**.
4. Escolha a classe.

Para jogar sem abrir o editor, no PowerShell:

```powershell
C:\Godot\Godot_v3.6.3-stable_win64.exe --path C:\Vlad-Avant-Gard
```

## Controles

| Tecla | Ação |
|---|---|
| A / D ou setas | Mover o herói |
| Espaço ou J | Atacar (pode segurar) |
| Q e E | Habilidades (X e C estão reservadas para a terceira e a quarta) |
| F e G | Poção de Vida e Poção de Fúria |
| 1 e 2 | Recrutar Soldado e Atirador |
| 3, 4 e 5 | Recrutar os heróis aliados |
| R | Reiniciar com a mesma classe, depois do fim da batalha |
| T | Trocar de classe, depois do fim da batalha |
| 1 a 4, na escolha de classe | Escolher a classe |
| F11 | Janela ou tela cheia |

Habilidades, poções, recrutamento, reinício e troca de classe também têm botões na tela.

Vença destruindo a fortaleza inimiga. No estágio de teste, você perde se a sua fortaleza cair ou se o herói morrer. Vida, dano, custos e ondas ficam nos arquivos de `dados/`.

## Testes funcionais

```powershell
C:\Vlad-Avant-Gard\testes\funcionais\executar.ps1
```

São três suítes em paralelo, sem abrir janela: batalha, Fase 3 e partidas completas com cada classe. O código de saída é a quantidade de reprovações e erros e o log fica em `testes/funcionais/resultados/`.

## Benchmark

Fica em `testes/benchmark/` e não faz parte do jogo. No PowerShell:

```powershell
C:\Vlad-Avant-Gard\testes\benchmark\executar.ps1 -Serie curta
```

`-Serie longa` executa a sequência completa, de cerca de 17 minutos. Feche navegadores e o Godot antes. O benchmark com IA e combate fica em `testes/benchmark_ia/` e aceita as mesmas séries e também `-Serie media`, de menos de 5 minutos. Com `-Completo`, inclui habilidades, projéteis e heróis aliados. Metodologia e resultados: [docs/desempenho.md](docs/desempenho.md).

## Documentação

- [ROADMAP.md](ROADMAP.md): fases e situação
- [CHANGELOG.md](CHANGELOG.md): alterações
- [docs/arquitetura.md](docs/arquitetura.md): organização técnica
- [docs/mecanicas.md](docs/mecanicas.md): mecânicas e estado de definição
- [docs/desempenho.md](docs/desempenho.md): medições
- `readme0.txt` e `readme1.txt`: textos originais do projeto, preservados
