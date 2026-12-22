# Copia do executor da Fase 1 para o benchmark com IA e combate: mesmas condicoes e metricas.
# Executa o benchmark, um processo por vez, e mede memoria e CPU de fora.
#   -Serie curta   10 s medidos por configuracao, em janela, sem vsync, com captura (so valida)
#   -Serie media   menos de 5 min no total, em tela cheia, com e sem vsync, vida reduzida (-Vida)
#   -Serie checagem  menos de 2 min: so 64 unidades, 40 s com vsync e 25 s sem
#   -Completo      cenario da Fase 3: habilidades, projeteis e herois aliados
#   -Serie longa   mesma sequencia da Fase 1; -Segundos define a duracao com vsync
#                  e -Repetir acrescenta a rodada na ordem inversa
#   -Som           Fase 5: com os sons da batalha, em volume baixo
#   -Exe           usa um .exe de teste (ferramentas\exportar.ps1 -Teste) em vez do Godot
#   -ComNavegador  mede mesmo com navegador aberto; a condicao vai para condicoes.txt
# A serie longa nao comeca com navegador ou outro Godot aberto, nem na bateria.
param([ValidateSet('curta','checagem','media','longa')][string]$Serie = 'curta',
      [int]$Segundos = 150,
      [int]$Vida = 0,
      [switch]$Completo,
      [switch]$Repetir,
      [switch]$Som,
      [switch]$ComNavegador,
      [string]$Exe = '',
      [string]$Godot = 'C:\Godot\Godot_v3.6.3-stable_win64.exe')
$ErrorActionPreference = 'Stop'
$projeto = (Resolve-Path "$PSScriptRoot\..\..").Path
$pasta = "$PSScriptRoot\resultados\$(Get-Date -Format 'yyyyMMdd-HHmm')-$Serie"

function LivreMB { [int]((Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory / 1KB) }
function N($v) { ([math]::Round($v, 1)).ToString([Globalization.CultureInfo]::InvariantCulture) }

function Executar($ordem, $un, $dur, $aq, $vsync, $cheia, $captura) {
    $nome = '{0:00}-{1}un-vsync_{2}-telacheia_{3}' -f $ordem, $un, $vsync, $cheia
    $base = "$pasta\$nome"
    $caminho = if ($Exe) { '' } else { "--path `"$projeto`" " }
    $a = "${caminho}res://testes/benchmark_ia/benchmark_ia.tscn --bench-unidades=$un --bench-duracao=$dur --bench-aquecimento=$aq --bench-vsync=$vsync --bench-telacheia=$cheia --bench-vida=$Vida --bench-completo=$(if ($Completo) { 'sim' } else { 'nao' }) --bench-som=$(if ($Som) { 'sim' } else { 'nao' }) --pasta-dados=`"$pasta\dados`" `"--bench-csv=$base.csv`""
    if ($captura) { $a += " `"--bench-captura=$base.png`"" }
    $livre = LivreMB
    $hora = Get-Date -Format 's'
    $p = Start-Process $(if ($Exe) { $Exe } else { $Godot }) -ArgumentList $a -RedirectStandardOutput "$base.log" -RedirectStandardError "$base.err.log" -PassThru
    $null = $p.Handle
    $rel = [Diagnostics.Stopwatch]::StartNew()
    $amostras = @(); $cpuAntes = 0.0; $tAntes = 0.0; $semResposta = 0
    $passo = if ($dur -lt 60) { 5 } else { 10 }
    $proxima = $passo
    while (-not $p.WaitForExit([int][math]::Max(1, ($proxima - $rel.Elapsed.TotalSeconds) * 1000))) {
        $p.Refresh()
        if ($p.HasExited) { break }
        $t = $rel.Elapsed.TotalSeconds; $cpu = $p.TotalProcessorTime.TotalSeconds
        if (-not $p.Responding) { $semResposta++ }
        $amostras += [pscustomobject]@{ segundo = N $t; memoria_fisica_mb = N ($p.WorkingSet64 / 1MB)
            memoria_reservada_mb = N ($p.PrivateMemorySize64 / 1MB)
            cpu_pct_de_um_nucleo = N (100 * ($cpu - $cpuAntes) / ($t - $tAntes)); respondendo = $p.Responding }
        $cpuAntes = $cpu; $tAntes = $t; $proxima += $passo
        if ($t -gt $dur + $aq + 60) { Stop-Process -Id $p.Id -Force; $p.WaitForExit(); Write-Output "$nome TRAVOU: encerrado por tempo" ; break }
    }
    $p.WaitForExit()
    $amostras | Export-Csv "$base`_memoria.csv" -NoTypeInformation -Encoding UTF8
    # A primeira amostra inclui a carga do programa; fica fora do resumo.
    $uteis = @($amostras | Select-Object -Skip 1)
    $inv = [Globalization.CultureInfo]::InvariantCulture
    $col = { param($c) $uteis | ForEach-Object { [double]::Parse($_.$c, $inv) } | Measure-Object -Average -Maximum }
    $f = & $col 'memoria_fisica_mb'; $r = & $col 'memoria_reservada_mb'; $c = & $col 'cpu_pct_de_um_nucleo'
    $linha = [ordered]@{ ordem = $ordem; inicio = $hora; livre_antes_mb = $livre; codigo_saida = $p.ExitCode }
    if (Test-Path "$base.csv") { (Import-Csv "$base.csv").PSObject.Properties | ForEach-Object { $linha[$_.Name] = $_.Value } }
    if (Test-Path "$base`_combate.csv") { (Import-Csv "$base`_combate.csv").PSObject.Properties | ForEach-Object { $linha[$_.Name] = $_.Value } }
    $linha['fisica_media_mb'] = N $f.Average; $linha['fisica_max_mb'] = N $f.Maximum
    $linha['reservada_media_mb'] = N $r.Average; $linha['reservada_max_mb'] = N $r.Maximum
    $linha['cpu_media_pct_de_um_nucleo'] = N $c.Average; $linha['amostras_sem_resposta'] = $semResposta
    $linha['linhas_de_erro'] = @(Get-Content "$base.err.log" | Where-Object { $_.Trim() }).Count
    [pscustomobject]$linha | Export-Csv "$pasta\resumo.csv" -NoTypeInformation -Encoding UTF8 -Append -Force
    Write-Output "$nome fps=$($linha['fps_medio']) min=$($linha['fps_menor_1s']) max=$($linha['fps_maior_1s']) p99=$($linha['quadro_p99_ms']) pior=$($linha['quadro_pior_ms']) dc=$($linha['draw_calls_medio']) res=$($linha['resolucao_real']) menorTotal=$($linha['menor_total']) mortes=$($linha['mortes_repostas']) projeteis=$($linha['projeteis_max']) habilidades=$($linha['habilidades_do_heroi']) simMs=$($linha['simulacao_media_ms'])/$($linha['simulacao_pior_ms']) fisicaMax=$($linha['fisica_max_mb']) cpu=$($linha['cpu_media_pct_de_um_nucleo']) saida=$($p.ExitCode)"
}

if ($Serie -in 'media','checagem' -and $Vida -eq 0) { $Vida = 40 }
if ($Serie -ne 'curta') {
    $abertos = Get-Process | Where-Object { $_.Name -match '^(chrome|msedge|firefox|opera|brave|vivaldi|iexplore)$|^Godot' -and $_.MainWindowHandle -ne 0 } | Select-Object -ExpandProperty Name -Unique
    if ($abertos -and -not $ComNavegador) { throw "Feche antes de medir: $($abertos -join ', ')" }
    if (Get-CimInstance Win32_Battery | Where-Object { $_.BatteryStatus -eq 1 }) { throw 'O computador esta na bateria.' }
}
New-Item -ItemType Directory $pasta | Out-Null
$janelas = (Get-Process | Where-Object { $_.MainWindowHandle -ne 0 } | Select-Object -ExpandProperty Name -Unique) -join ', '
$fundo = (Get-Process | Where-Object { $_.Name -match '^(chrome|msedge|firefox|steam|claude)$' } | Group-Object Name | ForEach-Object { "$($_.Name) x$($_.Count)" }) -join ', '
"programa: $(if ($Exe) { 'exe release ' + (Get-FileHash $Exe).Hash } else { $Godot })`nplano: $((powercfg /getactivescheme) -join '')`nbateria: $((Get-CimInstance Win32_Battery).BatteryStatus) (2 = na tomada)`njanelas: $janelas`nem segundo plano: $fundo`nlivre: $(LivreMB) MB" | Set-Content "$pasta\condicoes.txt" -Encoding UTF8
Write-Output "Resultados em $pasta"
if ($Serie -eq 'curta') {
    $i = 1
    foreach ($u in 32, 48, 64) { Executar $i $u 10 3 'nao' 'nao' $true; $i++ }
    Executar $i 64 12 5 'sim' 'nao' $false
} elseif ($Serie -eq 'checagem') {
    Executar 1 64 40 8 'sim' 'sim' $false; Start-Sleep 5
    Executar 2 64 25 8 'nao' 'sim' $false
} elseif ($Serie -eq 'media') {
    $i = 1
    foreach ($u in 32, 48, 64) { Executar $i $u 40 8 'sim' 'sim' $false; $i++; Start-Sleep 5 }
    foreach ($u in 32, 48, 64) { Executar $i $u 25 8 'nao' 'sim' $false; $i++; Start-Sleep 5 }
} else {
    $i = 1
    $ordem = if ($Repetir) { 32, 48, 64, 64, 48, 32 } else { 32, 48, 64 }
    foreach ($u in $ordem) { Executar $i $u $Segundos 15 'sim' 'sim' $false; $i++; Start-Sleep 30 }
    foreach ($u in 32, 48, 64) { Executar $i $u 60 15 'nao' 'sim' $false; $i++; Start-Sleep 30 }
    Executar $i 64 60 15 'sim' 'nao' $false
}
