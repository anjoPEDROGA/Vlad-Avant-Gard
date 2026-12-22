# Vlad Avant-Gard

Jogo 2D de ação e estratégia em rolagem lateral, com temática de fantasia, para Windows. É inspirado no Brave Heroes original, da Com2uS (2013).

**Situação atual:** Fase 2 executada. A primeira batalha é jogável do começo ao fim e o desempenho com IA foi medido. Veja o [ROADMAP.md](ROADMAP.md).

## Requisitos

- Windows 64 bits
- Godot 3.6.3 Standard, 64 bits (não usar a versão Mono/.NET nem o Godot 4)
- Placa de vídeo compatível com OpenGL ES 2.0

Computador de referência: Intel Core i5-2430M, Intel HD Graphics 3000 (driver 9.17.10.4459), 6 GB de RAM, tela 1366x768 a 60 Hz, Windows 10 Pro build 19045.

## Como abrir

1. Abra `C:\Godot\Godot_v3.6.3-stable_win64.exe`.
2. Clique em **Importar** e escolha `C:\Vlad-Avant-Gard\project.godot`.
3. Pressione **F5** para executar e clique em **Iniciar batalha de teste**.

Para jogar sem abrir o editor, no PowerShell:

```powershell
C:\Godot\Godot_v3.6.3-stable_win64.exe --path C:\Vlad-Avant-Gard
```

## Controles

| Tecla | Ação |
|---|---|
| A / D ou setas | Mover o herói |
| Espaço ou J | Atacar (pode segurar) |
| 1, ou o botão na tela | Recrutar um soldado |
| R, ou o botão na tela | Reiniciar, depois do fim da batalha |
| F11 | Janela ou tela cheia |

Vença destruindo a fortaleza inimiga. No estágio de teste, você perde se a sua fortaleza cair ou se o herói morrer. Vida, dano, custos e ondas ficam nos arquivos de `dados/`.

## Testes funcionais

```powershell
C:\Vlad-Avant-Gard\testes\funcionais\executar.ps1
```

Levam cerca de 15 segundos, sem abrir janela. O código de saída é a quantidade de testes reprovados e o log fica em `testes/funcionais/resultados/`.

## Benchmark

Fica em `testes/benchmark/` e não faz parte do jogo. No PowerShell:

```powershell
C:\Vlad-Avant-Gard\testes\benchmark\executar.ps1 -Serie curta
```

`-Serie longa` executa a sequência completa, de cerca de 17 minutos. Feche navegadores e o Godot antes. O benchmark com IA e combate fica em `testes/benchmark_ia/` e aceita as mesmas séries e também `-Serie media`, de menos de 5 minutos. Metodologia e resultados: [docs/desempenho.md](docs/desempenho.md).

## Documentação

- [ROADMAP.md](ROADMAP.md): fases e situação
- [CHANGELOG.md](CHANGELOG.md): alterações
- [docs/arquitetura.md](docs/arquitetura.md): organização técnica
- [docs/mecanicas.md](docs/mecanicas.md): mecânicas e estado de definição
- [docs/desempenho.md](docs/desempenho.md): medições
- `readme0.txt` e `readme1.txt`: textos originais do projeto, preservados
