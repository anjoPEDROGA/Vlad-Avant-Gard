# Testa o .exe exportado, copiado para uma pasta fora do projeto. Os scripts de
# teste ficam fora do pacote: o jogo entregue nao tem codigo de teste.
# APPDATA aponta para uma pasta temporaria, entao os salvamentos e as
# configuracoes de quem joga nunca sao lidos nem gravados.
param([string]$Exe = "$PSScriptRoot\..\..\build\VladAvantGard.exe", [switch]$SoFecharEReabrir)
$ErrorActionPreference = 'Stop'
$hora = Get-Date -Format 'yyyyMMdd-HHmmss'
$raiz = "$env:TEMP\vlad-exe-$hora"
$logs = "$PSScriptRoot\resultados"
$fora = "$raiz\testes"
New-Item -ItemType Directory -Force "$raiz\jogo", $fora, $logs | Out-Null
Set-Content "$logs\.gdignore" ''
Copy-Item $Exe "$raiz\jogo\VladAvantGard.exe"
$jogo = "$raiz\jogo\VladAvantGard.exe"
$projeto = (Resolve-Path "$PSScriptRoot\..\..").Path
$utf8 = New-Object Text.UTF8Encoding $false

# Copia os testes trocando os caminhos do projeto pelos da pasta de fora.
$ext = $raiz.Replace('\', '/') + '/testes/'
$arquivos = @(Get-ChildItem "$projeto\testes\funcionais\*.gd") + (Get-Item "$projeto\cenas\telas\tela_batalha.tscn", "$projeto\scripts\telas\tela_batalha.gd", "$projeto\dados\estagios\estagio_teste.tres", "$PSScriptRoot\processo_real.gd")
foreach ($a in $arquivos) {
    $t = [IO.File]::ReadAllText($a.FullName)
    $t = $t.Replace('res://testes/funcionais/', $ext).Replace('res://cenas/telas/tela_batalha.tscn', $ext + 'tela_batalha.tscn')
    $t = $t.Replace('res://scripts/telas/tela_batalha.gd', $ext + 'tela_batalha.gd').Replace('res://dados/estagios/estagio_teste.tres', $ext + 'estagio_teste.tres')
    $t = $t.Replace('"--path", ProjectSettings.globalize_path("res://"),', '')
    [IO.File]::WriteAllText("$fora\$($a.Name)", $t, $utf8)
}

function Abrir($nome, $argumentos) {
    $env:APPDATA = "$raiz\dados-$nome"
    New-Item -ItemType Directory -Force $env:APPDATA | Out-Null
    $p = Start-Process $jogo -WorkingDirectory "$raiz\jogo" -ArgumentList "--audio-driver Dummy $argumentos" -RedirectStandardOutput "$logs\$hora-$nome.log" -RedirectStandardError "$logs\$hora-$nome.err.log" -PassThru
    $null = $p.Handle
    $p
}
function Ler($nome) { "$(Get-Content "$logs\$hora-$nome.log" -Raw -Encoding UTF8)" }
function Etapas { "$(Get-Content "$dadosReais\Godot\app_userdata\Vlad Avant-Gard\etapas.txt" -Raw -Encoding UTF8 -ErrorAction SilentlyContinue)" }
function EsperarTexto($texto, $p) {
    $limite = (Get-Date).AddSeconds(40)
    while ((Etapas) -notmatch $texto) {
        if ((Get-Date) -gt $limite -or $p.HasExited) { throw "Nao apareceu '$texto'  (etapas: $(Etapas))" }
        Start-Sleep -Milliseconds 200
    }
}
$falhas = 0
function Conferir($ok, $texto) { if ($ok) { Write-Output "OK     $texto" } else { Write-Output "FALHA  $texto"; $script:falhas++ } }

$appdata = $env:APPDATA
try {
    # 1. Abrir como quem da dois cliques, sem nenhum script, e fechar a janela.
    $p = Abrir 'simples' ''
    Start-Sleep 5; $p.Refresh()
    Conferir (-not $p.HasExited -and $p.Responding -and $p.MainWindowTitle -eq 'Vlad Avant-Gard') "abre sozinho: janela '$($p.MainWindowTitle)'"
    $null = $p.CloseMainWindow()
    Conferir ($p.WaitForExit(5000) -and $p.ExitCode -eq 0) 'fecha pela janela'

    # 2. Vencer, matar o processo no resultado, reabrir, melhorar, fechar a janela, reabrir.
    $script = "--script `"$ext`processo_real.gd`""
    $p = Abrir 'real1' "$script --etapa=vencer"
    $env:APPDATA = "$raiz\dados-real1"; $dadosReais = $env:APPDATA
    EsperarTexto 'NO_RESULTADO' $p
    Stop-Process -Id $p.Id -Force; $p.WaitForExit()
    $t = Etapas; Conferir ($t -match 'TELA Menu' -and $t -match 'NO_RESULTADO tela=BatalhaCampanha heroi=arqueiro_atirador moedas=200 xp=78') 'venceu com 200 moedas (100 + 100) e 78 XP e o processo foi encerrado no resultado'
    function Reabrir($nome, $etapa) {
        $env:APPDATA = $dadosReais
        $q = Start-Process $jogo -WorkingDirectory "$raiz\jogo" -ArgumentList "--audio-driver Dummy $script --etapa=$etapa" -RedirectStandardOutput "$logs\$hora-$nome.log" -RedirectStandardError "$logs\$hora-$nome.err.log" -PassThru
        $null = $q.Handle; $q
    }
    $p = Reabrir 'real2' 'conferir'
    EsperarTexto 'MELHORADO' $p
    $t = Etapas
    Conferir ($t -match 'REABERTO tela=TelaCampanha heroi=arqueiro_atirador moedas=200 xp=78 h1=1 vencidos=\[vau_do_moinho\]') 'reaberto: recompensa uma unica vez, estagio gravado'
    Conferir ($t -match 'MELHORADO .* moedas=100 xp=78 h1=2') 'aprimoramento comprado com 500 moedas: sobraram 100'
    $p.Refresh(); $null = $p.CloseMainWindow(); Conferir ($p.WaitForExit(5000)) 'janela fechada de verdade'
    $p = Reabrir 'real3' 'final'; $null = $p.WaitForExit(30000)
    Conferir ((Etapas) -match 'FINAL tela=TelaCampanha heroi=arqueiro_atirador moedas=100 xp=78 h1=2 vencidos=\[vau_do_moinho\]') 'tudo igual na terceira abertura'
    Conferir (Test-Path "$dadosReais\Godot\app_userdata\Vlad Avant-Gard\saves\espaco_2.json") 'usa a pasta padrao, a mesma do projeto'

    # 3. Campanha completa com cada classe e a suite da campanha, dentro do .exe.
    $suites = if ($SoFecharEReabrir) { @() } else { @('testes_jornada --classe=1', 'testes_jornada --classe=2', 'testes_jornada --classe=3', 'testes_jornada --classe=4', 'testes_campanha', 'testes_audio', 'testes_fase6', 'testes_fase7', 'testes_fase8') }
    $ativos = @()
    $lista = foreach ($s in $suites) {
        while (@($ativos | Where-Object { -not $_.HasExited }).Count -ge 4) { Start-Sleep -Milliseconds 300 }
        $partes = $s -split ' '; $nome = $partes[0] + ($partes[1] -replace '\D')
        $q = Abrir $nome "--no-window --script `"$ext$($partes[0]).gd`" $($partes[1]) --pasta-dados=`"$raiz\pasta-$nome`""
        $ativos += $q
        [pscustomobject]@{ Nome = $nome; P = $q }
    }
    foreach ($e in $lista) {
        $acabou = $e.P.WaitForExit(240000)
        if (-not $acabou) { Stop-Process -Id $e.P.Id -Force }
        $t = Ler $e.Nome
        Conferir ($acabou -and $e.P.ExitCode -eq 0 -and $t -match 'TOTAL: (\d+) aprovados, 0 reprovados') "$($e.Nome) no .exe: $([regex]::Match($t, 'TOTAL:.*').Value)"
        [regex]::Matches($t, '    FALHA:.*') | ForEach-Object { Write-Output $_.Value }
    }
    $erros = @(Get-ChildItem "$logs\$hora-*.err.log" | Get-Content | Where-Object { $_ -match 'ERROR' })
    Conferir ($erros.Count -eq 0) "erros no console: $($erros.Count)"
    $erros | Select-Object -First 10
} finally {
    $env:APPDATA = $appdata
    # So os processos desta execucao, reconhecidos pela pasta.
    Get-Process VladAvantGard -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $jogo } | Stop-Process -Force
}
Write-Output "TOTAL: $falhas falhas"
exit $falhas
