# Init de oh-my-posh para PowerShell. Se carga (dot-source) desde $PROFILE:
#     . 'D:\...\oh-my-posh-theme\shell\omp.ps1'
# El instalador (install.ps1) deja esa linea; la ruta del tema se calcula desde ESTE archivo,
# asi que mover o renombrar el repo solo obliga a volver a correr install.ps1.

$ompTheme = Join-Path (Split-Path -Parent $PSScriptRoot) 'theme\guarnold-oh-my-posh.omp.json'

$ompExe = (Get-Command oh-my-posh -ErrorAction SilentlyContinue).Source
if (-not $ompExe) {
    # winget lo instala por usuario y a veces el PATH de la sesion aun no lo ve
    # (>= 25: alias MSIX en WindowsApps; version vieja: Programs\oh-my-posh\bin)
    foreach ($fallback in @(
            (Join-Path $env:LOCALAPPDATA 'Microsoft\WindowsApps\oh-my-posh.exe'),
            (Join-Path $env:LOCALAPPDATA 'Programs\oh-my-posh\bin\oh-my-posh.exe'))) {
        if (Test-Path $fallback) { $ompExe = $fallback; break }
    }
}

if (-not $ompExe) {
    Write-Warning 'oh-my-posh no esta instalado: winget install JanDeDobbeleer.OhMyPosh -s winget'
}
elseif (-not (Test-Path $ompTheme)) {
    Write-Warning "oh-my-posh: no existe el tema '$ompTheme'. Volve a correr install.ps1 del repo."
}
else {
    (@(& $ompExe init pwsh --config=$ompTheme --print) -join "`n") | Invoke-Expression

    # Extras de consola. Silenciosos: fallan en hosts sin consola (CI, agentes) o sin el modulo.
    Import-Module Terminal-Icons -ErrorAction SilentlyContinue
    try { Set-PSReadLineOption -PredictionViewStyle ListView -ErrorAction Stop } catch { }
}

Remove-Variable ompTheme, ompExe, fallback -ErrorAction SilentlyContinue
