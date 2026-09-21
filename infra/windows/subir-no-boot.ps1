<#
    Garante que a Astro Oculta esteja no ar depois que o Windows inicia.

    Os containers usam `restart: unless-stopped`, então o Docker os reergue
    sozinho. O que falha é antes disso: o Docker Desktop demora para subir a
    VM, e enquanto o engine não responde não há quem reinicie nada. Um logon
    onde o Docker levou tempo demais deixava o site fora do ar até alguém
    perceber.

    Este script espera o engine responder e então sobe a stack. Se já estiver
    no ar, `up -d` não faz nada: é idempotente por natureza.

    Registrado como tarefa agendada por `registrar-tarefa.ps1`.
#>

$ErrorActionPreference = 'Stop'

$raiz    = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$compose = Join-Path $raiz 'infra\docker-compose.yml'
$envProd = Join-Path $raiz 'infra\.env'
$envTun  = Join-Path $raiz 'infra\.env.tunnel'
$log     = Join-Path $env:LOCALAPPDATA 'astro-oculta-boot.log'

function Registrar($texto) {
    $linha = "{0}  {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $texto
    Add-Content -Path $log -Value $linha -Encoding utf8
    Write-Output $linha
}

Registrar 'inicio'

# O arquivo do túnel guarda o token e fica fora do Git. Sem ele o site sobe,
# mas não chega ao domínio: melhor falhar alto do que publicar pela metade.
if (-not (Test-Path $envTun)) {
    Registrar "ABORTADO: $envTun nao existe"
    exit 1
}

# ── Espera o engine responder ────────────────────────────────────
# Até 5 minutos. Num SSD o Docker sobe em ~40s; num HD com muita coisa no
# logon já passou de 3 minutos, e um limite curto transformaria lentidão em
# falha.
$limite = (Get-Date).AddMinutes(5)
$pronto = $false

while ((Get-Date) -lt $limite) {
    try {
        docker info --format '{{.ServerVersion}}' *> $null
        if ($LASTEXITCODE -eq 0) { $pronto = $true; break }
    } catch { }

    # Se nem o processo existe, é porque o autostart do Docker Desktop não
    # rodou. Inicia aqui em vez de esperar em vão até o limite.
    if (-not (Get-Process 'Docker Desktop' -ErrorAction SilentlyContinue)) {
        $exe = 'C:\Program Files\Docker\Docker\Docker Desktop.exe'
        if (Test-Path $exe) {
            Registrar 'Docker Desktop nao estava rodando; iniciando'
            Start-Process $exe
        }
    }

    Start-Sleep -Seconds 10
}

if (-not $pronto) {
    Registrar 'ABORTADO: engine do Docker nao respondeu em 5 minutos'
    exit 1
}

Registrar 'engine respondeu; subindo a stack'

# --profile tunnel porque o túnel vive sob perfil: sem isso sobe o site sem
# publicação, e o domínio fica fora do ar.
#
# A saída vai para arquivo em vez de `2>&1 |`: o compose escreve o progresso
# no stderr, e no PowerShell 5.1 redirecionar stderr de um executável nativo
# embrulha cada linha num ErrorRecord. Com $ErrorActionPreference = 'Stop'
# isso aborta o script no meio, mesmo quando o compose terminou bem.
$saida = Join-Path $env:TEMP 'astro-oculta-compose.out'

$anterior = $ErrorActionPreference
$ErrorActionPreference = 'Continue'

& cmd /c "docker compose -f `"$compose`" --env-file `"$envProd`" --env-file `"$envTun`" --profile tunnel up -d > `"$saida`" 2>&1"
$codigo = $LASTEXITCODE

$ErrorActionPreference = $anterior

if (Test-Path $saida) {
    Get-Content $saida | Where-Object { $_.Trim() } | ForEach-Object { Registrar "  $_" }
    Remove-Item $saida -ErrorAction SilentlyContinue
}

if ($codigo -ne 0) {
    Registrar "ABORTADO: compose retornou $codigo"
    exit 1
}

# ── Confere que o site responde de fato ──────────────────────────
# `up -d` retornar zero significa que os containers foram criados, não que a
# aplicação está servindo. A sonda de saúde é o que diz isso.
$ok = $false
for ($i = 1; $i -le 12; $i++) {
    Start-Sleep -Seconds 5
    try {
        $r = Invoke-WebRequest -Uri 'http://localhost:8080/api/health' -UseBasicParsing -TimeoutSec 10
        if ($r.StatusCode -eq 200) { $ok = $true; break }
    } catch { }
}

if ($ok) { Registrar 'no ar' } else { Registrar 'AVISO: containers de pe, mas /api/health nao respondeu' }
