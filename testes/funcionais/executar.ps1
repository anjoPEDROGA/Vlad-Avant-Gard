# Executa as suites de testes em paralelo, salva os logs e devolve a quantidade de reprovados.
param([string]$Godot = 'C:\Godot\Godot_v3.6.3-stable_win64.exe')
$projeto = (Resolve-Path "$PSScriptRoot\..\..").Path
$pasta = "$PSScriptRoot\resultados"
New-Item -ItemType Directory -Force $pasta | Out-Null
$hora = Get-Date -Format 'yyyyMMdd-HHmmss'
$execucoes = foreach ($suite in 'testes_batalha', 'testes_fase3', 'testes_partidas') {
    $base = "$pasta\$hora-$suite"
    $p = Start-Process $Godot -ArgumentList "--no-window --path `"$projeto`" --script res://testes/funcionais/$suite.gd" -RedirectStandardOutput "$base.log" -RedirectStandardError "$base.err.log" -PassThru
    $null = $p.Handle
    [pscustomobject]@{ Suite = $suite; Processo = $p; Base = $base }
}
$reprovados = 0
foreach ($e in $execucoes) {
    if (-not $e.Processo.WaitForExit(600000)) { Stop-Process -Id $e.Processo.Id -Force; Write-Output "$($e.Suite) nao terminou em 10 minutos."; $reprovados += 99; continue }
    $e.Processo.WaitForExit()
    Get-Content "$($e.Base).log", "$($e.Base).err.log" -Encoding UTF8
    $texto = Get-Content "$($e.Base).log" -Raw -Encoding UTF8
    $erros = @(Get-Content "$($e.Base).err.log" | Where-Object { $_ -match 'ERROR' }).Count
    if ($texto -notmatch 'TOTAL:') { Write-Output "$($e.Suite) parou antes do fim."; $reprovados++ }
    $reprovados += $e.Processo.ExitCode + $erros
    Write-Output "$($e.Suite): saida $($e.Processo.ExitCode), $erros erros no console, log $($e.Base).log"
}
Write-Output "TOTAL GERAL: $reprovados reprovacoes ou erros"
exit $reprovados
