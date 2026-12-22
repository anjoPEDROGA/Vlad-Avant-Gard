# Executa as suites de testes, ate 4 ao mesmo tempo, salva os logs e devolve a
# quantidade de reprovados. Cada processo usa uma pasta de dados propria, em
# TEMP: os salvamentos de quem joga nunca sao lidos nem gravados.
param([string]$Godot = 'C:\Godot\Godot_v3.6.3-stable_win64.exe', [int]$Simultaneos = 4)
$projeto = (Resolve-Path "$PSScriptRoot\..\..").Path
$pasta = "$PSScriptRoot\resultados"
New-Item -ItemType Directory -Force $pasta | Out-Null
$hora = Get-Date -Format 'yyyyMMdd-HHmmss'
$dados = "$env:TEMP\vlad-testes-$hora"
$suites = @(
    @('testes_jornada', '1'), @('testes_jornada', '2'), @('testes_jornada', '3'), @('testes_jornada', '4'),
    @('testes_batalha', ''), @('testes_fase3', ''), @('testes_fase6', ''), @('testes_fase7', ''), @('testes_fase8', ''), @('testes_partidas', ''), @('testes_campanha', ''), @('testes_audio', '')
)
$execucoes = foreach ($s in $suites) {
    while (@($ativos | Where-Object { -not $_.HasExited }).Count -ge $Simultaneos) { Start-Sleep -Milliseconds 300 }
    $nome = $s[0] + $s[1]
    $base = "$pasta\$hora-$nome"
    $argumentos = "--no-window --audio-driver Dummy --path `"$projeto`" --script res://testes/funcionais/$($s[0]).gd --pasta-dados=`"$dados\$nome`""
    if ($s[1]) { $argumentos += " --classe=$($s[1])" }
    $p = Start-Process $Godot -ArgumentList $argumentos -RedirectStandardOutput "$base.log" -RedirectStandardError "$base.err.log" -PassThru
    $null = $p.Handle
    $ativos = @($ativos) + $p
    [pscustomobject]@{ Suite = $nome; Processo = $p; Base = $base }
}
# Sozinha e por ultimo: abre uma janela de verdade por alguns segundos.
foreach ($e in $execucoes) { $null = $e.Processo.WaitForExit(600000) }
$base = "$pasta\$hora-testes_janela"
$p = Start-Process $Godot -ArgumentList "--audio-driver Dummy --path `"$projeto`" --script res://testes/funcionais/testes_janela.gd --pasta-dados=`"$dados\janela`"" -RedirectStandardOutput "$base.log" -RedirectStandardError "$base.err.log" -PassThru
$null = $p.Handle
$execucoes = @($execucoes) + [pscustomobject]@{ Suite = 'testes_janela'; Processo = $p; Base = $base }
$reprovados = 0
foreach ($e in $execucoes) {
    if (-not $e.Processo.WaitForExit(120000)) { Stop-Process -Id $e.Processo.Id -Force; Write-Output "$($e.Suite) nao terminou a tempo."; $reprovados += 99; continue }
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
