# Vlad Avant-Gard

Jogo 2D de ação e estratégia em rolagem lateral, com temática de fantasia, para Windows. É inspirado no Brave Heroes original, da Com2uS (2013).

**Situação atual:** Fase 1 (base técnica e medição) executada, aguardando a aprovação de Ph. Ainda não há jogo: existem uma tela técnica e um benchmark. Veja o [ROADMAP.md](ROADMAP.md).

## Requisitos

- Windows 64 bits
- Godot 3.6.3 Standard, 64 bits (não usar a versão Mono/.NET nem o Godot 4)
- Placa de vídeo compatível com OpenGL ES 2.0

Computador de referência: Intel Core i5-2430M, Intel HD Graphics 3000 (driver 9.17.10.4459), 6 GB de RAM, tela 1366x768 a 60 Hz, Windows 10 Pro build 19045.

## Como abrir

1. Abra `C:\Godot\Godot_v3.6.3-stable_win64.exe`.
2. Clique em **Importar** e escolha `C:\Vlad-Avant-Gard\project.godot`.
3. Pressione **F5** para executar. A tela mostra o nome do projeto, a versão da engine e o renderizador.
4. **F11** alterna entre janela e tela cheia.

## Benchmark

Fica em `testes/benchmark/` e não faz parte do jogo. No PowerShell:

```powershell
C:\Vlad-Avant-Gard\testes\benchmark\executar.ps1 -Serie curta
```

`-Serie longa` executa a sequência completa, de cerca de 17 minutos. Feche navegadores e o Godot antes. Metodologia e resultados: [docs/desempenho.md](docs/desempenho.md).

## Documentação

- [ROADMAP.md](ROADMAP.md): fases e situação
- [CHANGELOG.md](CHANGELOG.md): alterações
- [docs/arquitetura.md](docs/arquitetura.md): organização técnica
- [docs/mecanicas.md](docs/mecanicas.md): mecânicas e estado de definição
- [docs/desempenho.md](docs/desempenho.md): medições
- `readme0.txt` e `readme1.txt`: textos originais do projeto, preservados
