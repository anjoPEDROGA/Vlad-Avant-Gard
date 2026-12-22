# Executa os testes funcionais, salva o log e devolve a quantidade de reprovados.
param([string]$Godot = 'C:\Godot\Godot_v3.6.3-stable_win64.exe')
$projeto = (Resolve-Path "$PSScriptRoot\..\..").Path
$pasta = "$PSScriptRoot\resultados"
New-Item -ItemType Directory -Force $pasta | Out-Null
$base = "$pasta\$(Get-Date -Format 'yyyyMMdd-HHmmss')"
$p = Start-Process $Godot -ArgumentList "--no-window --path `"$projeto`" --script res://testes/funcionais/testes_batalha.gd" -RedirectStandardOutput "$base.log" -RedirectStandardError "$base.err.log" -PassThru
$null = $p.Handle
if (-not $p.WaitForExit(600000)) { Stop-Process -Id $p.Id -Force; Write-Output 'Os testes nao terminaram em 10 minutos.'; exit 99 }
$p.WaitForExit()
Get-Content "$base.log", "$base.err.log" -Encoding UTF8
Write-Output "Log: $base.log | codigo de saida: $($p.ExitCode)"
exit $p.ExitCode
