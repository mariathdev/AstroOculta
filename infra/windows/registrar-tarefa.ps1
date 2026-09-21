<#
    Registra a tarefa que sobe a Astro Oculta no logon do Windows.

    Rode UMA VEZ, num PowerShell comum (não precisa de administrador):

        powershell -ExecutionPolicy Bypass -File infra\windows\registrar-tarefa.ps1

    Para remover:

        Unregister-ScheduledTask -TaskName 'AstroOculta-Subir' -Confirm:$false
#>

$ErrorActionPreference = 'Stop'

$nome   = 'AstroOculta-Subir'
$script = Join-Path $PSScriptRoot 'subir-no-boot.ps1'

if (-not (Test-Path $script)) { throw "nao encontrei $script" }

$acao = New-ScheduledTaskAction `
    -Execute 'powershell.exe' `
    -Argument "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$script`""

# No logon, com 1 minuto de folga: disputar a inicialização com o resto do
# logon só faz o script esperar mais pelo engine.
# `-User` exige o nome qualificado (MAQUINA\usuario); passar só o login dá
# "Parâmetro incorreto".
$usuario = "$env:USERDOMAIN\$env:USERNAME"
$gatilho = New-ScheduledTaskTrigger -AtLogOn -User $usuario
$gatilho.Delay = 'PT1M'

# StartWhenAvailable para o caso de o PC estar suspenso na hora prevista.
# Sem limite de execução: a espera pelo engine pode passar do padrão de 3 dias
# em nada, mas um limite baixo mataria o script no meio da espera.
$config = New-ScheduledTaskSettingsSet `
    -AllowStartIfOnBatteries `
    -DontStopIfGoingOnBatteries `
    -StartWhenAvailable `
    -ExecutionTimeLimit ([TimeSpan]::Zero)

Register-ScheduledTask `
    -TaskName    $nome `
    -Action      $acao `
    -Trigger     $gatilho `
    -Settings    $config `
    -Description 'Sobe a stack da Astro Oculta (app, Caddy e tunel Cloudflare) quando o Windows inicia.' `
    -Force | Out-Null

Write-Host "tarefa '$nome' registrada." -ForegroundColor Green
Write-Host "log em: $env:LOCALAPPDATA\astro-oculta-boot.log"
Write-Host ""
Write-Host "testar agora:  Start-ScheduledTask -TaskName '$nome'"
