<#
.SYNOPSIS
    Instala (o desinstala) el tema oh-my-posh de este repo en PowerShell.

.DESCRIPTION
    Deja en $PROFILE un bloque puntero que carga shell\omp.ps1 de ESTE repo. Es idempotente:
    correrlo de nuevo actualiza la ruta (necesario si se mueve o renombra el repo).
    Tambien: instala oh-my-posh (winget) y Terminal-Icons si faltan, instala la fuente
    FiraCode Nerd Font Mono si falta, y reemplaza el bloque viejo de "#-- Oh-my-posh".
    Antes de tocar un profile hace un backup al lado (<profile>.bak-<fecha>).

.PARAMETER WindowsPowerShell
    Ademas de PowerShell 7, configura Windows PowerShell 5.1 (por defecto no se toca).

.PARAMETER Uninstall
    Saca el bloque (y el bloque viejo, si quedaba) del profile.

.PARAMETER ProfilePath
    Profile a modificar en vez de $PROFILE. Pensado para probar sin tocar el real.

.PARAMETER SkipFont
    No instala la fuente aunque falte.

.EXAMPLE
    .\install.ps1
    .\install.ps1 -WhatIf
    .\install.ps1 -WindowsPowerShell
    .\install.ps1 -Uninstall
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [switch]$WindowsPowerShell,
    [switch]$Uninstall,
    [string]$ProfilePath,
    [switch]$SkipFont
)

$ErrorActionPreference = 'Stop'

$repo      = $PSScriptRoot
$initFile  = Join-Path $repo 'shell\omp.ps1'
$themeFile = Join-Path $repo 'theme\guarnold-oh-my-posh.omp.json'
$fontFile  = Join-Path $repo 'fonts\FiraCodeNerdFontMono-Regular.ttf'
$fontFamily = 'FiraCode Nerd Font Mono'

$beginMark = '#region guarnold-oh-my-posh'
$endMark   = '#endregion guarnold-oh-my-posh'

function Write-Step($msg) { Write-Host "  $msg" }

# --- Bloque gestionado ---------------------------------------------------------------------
function Get-ManagedBlock {
    @(
        "$beginMark (gestionado por oh-my-posh-theme\install.ps1 - no editar a mano)"
        ". '$initFile'"
        $endMark
    ) -join "`n"
}

function Remove-OmpFromText([string]$text) {
    # 1) bloque gestionado
    $text = [regex]::Replace($text, "(?ms)^$([regex]::Escape($beginMark)).*?^$([regex]::Escape($endMark))[ \t]*\r?\n?", '')
    # 2) bloque viejo a mano: dos lineas "#-- Oh-my-posh" que encierran el init
    $text = [regex]::Replace($text, '(?ims)^#-- Oh-my-posh[ \t]*\r?\n.*?init pwsh.*?^#-- Oh-my-posh[ \t]*\r?\n?', '')
    # 3) linea suelta de init (p. ej. el profile de Windows PowerShell 5.1)
    $text = [regex]::Replace($text, '(?im)^.*oh-my-posh(\.exe)?.{0,5}\binit pwsh\b.*\r?\n?', '')
    return $text
}

function Update-Profile([string]$path, [bool]$remove) {
    $dir = Split-Path -Parent $path
    $old = if (Test-Path $path) { Get-Content $path -Raw } else { '' }
    $new = Remove-OmpFromText $old

    if (-not $remove) {
        # el prompt va antes de todo lo demas del profile: mantiene el orden que ya tenia el usuario
        $new = (Get-ManagedBlock) + "`n`n" + $new.TrimStart()
    }
    $new = $new.TrimEnd() + "`n"
    if ($old -match "`r`n") { $new = $new -replace "(?<!`r)`n", "`r`n" }   # respeta el fin de linea del profile

    if ($new -eq $old) { Write-Step "sin cambios: $path"; return }

    if ($PSCmdlet.ShouldProcess($path, $(if ($remove) { 'quitar bloque oh-my-posh' } else { 'escribir bloque oh-my-posh' }))) {
        if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
        if ($old) {
            $bak = "$path.bak-$(Get-Date -Format 'yyyyMMdd-HHmmss-fff')"
            Copy-Item $path $bak
            Write-Step "backup: $bak"
        }
        Set-Content -Path $path -Value $new -Encoding utf8 -NoNewline
        Write-Step "$(if ($remove) { 'bloque quitado' } else { 'bloque escrito' }): $path"
    }
}

# --- Perfiles a tocar ----------------------------------------------------------------------
$targets = @()
if ($ProfilePath) {
    $targets += $ProfilePath
}
else {
    $docs = [Environment]::GetFolderPath('MyDocuments')
    $targets += (Join-Path $docs 'PowerShell\Microsoft.PowerShell_profile.ps1')
    if ($WindowsPowerShell) {
        $targets += (Join-Path $docs 'WindowsPowerShell\Microsoft.PowerShell_profile.ps1')
    }
}

Write-Host "oh-my-posh-theme: $(if ($Uninstall) { 'desinstalando' } else { 'instalando' })"

if ($Uninstall) {
    foreach ($t in $targets) { Update-Profile $t $true }
    Write-Host 'Listo. Abri una terminal nueva.'
    return
}

# --- Prerrequisitos ------------------------------------------------------------------------
foreach ($f in $initFile, $themeFile) {
    if (-not (Test-Path $f)) { throw "Falta $f. Repo incompleto?" }
}

if (-not (Get-Command oh-my-posh -ErrorAction SilentlyContinue) -and
    -not (Test-Path (Join-Path $env:LOCALAPPDATA 'Microsoft\WindowsApps\oh-my-posh.exe')) -and
    -not (Test-Path (Join-Path $env:LOCALAPPDATA 'Programs\oh-my-posh\bin\oh-my-posh.exe'))) {
    if (Get-Command winget -ErrorAction SilentlyContinue) {
        if ($PSCmdlet.ShouldProcess('JanDeDobbeleer.OhMyPosh', 'winget install')) {
            Write-Step 'instalando oh-my-posh con winget...'
            winget install JanDeDobbeleer.OhMyPosh -s winget --accept-package-agreements --accept-source-agreements
        }
    }
    else {
        Write-Warning 'oh-my-posh no esta instalado y no hay winget. Ver https://ohmyposh.dev/docs/installation/windows'
    }
}
else { Write-Step 'oh-my-posh: ok' }

if (-not (Get-Module -ListAvailable Terminal-Icons)) {
    if ($PSCmdlet.ShouldProcess('Terminal-Icons', 'Install-Module (CurrentUser)')) {
        Write-Step 'instalando Terminal-Icons...'
        Install-Module Terminal-Icons -Scope CurrentUser -Repository PSGallery -Force
    }
}
else { Write-Step 'Terminal-Icons: ok' }

if (-not $SkipFont) {
    Add-Type -AssemblyName System.Drawing
    $installed = (New-Object System.Drawing.Text.InstalledFontCollection).Families.Name -contains $fontFamily
    if ($installed) { Write-Step "fuente '$fontFamily': ok" }
    elseif ($PSCmdlet.ShouldProcess($fontFamily, 'instalar fuente (usuario actual)')) {
        $fontDir = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Fonts'
        New-Item -ItemType Directory -Path $fontDir -Force | Out-Null
        Copy-Item $fontFile $fontDir -Force
        $regPath = 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts'
        New-ItemProperty -Path $regPath -Name "$fontFamily Regular (TrueType)" -Value (Join-Path $fontDir (Split-Path $fontFile -Leaf)) -PropertyType String -Force | Out-Null
        Write-Step "fuente '$fontFamily' instalada (puede pedir cerrar sesion o reiniciar Windows Terminal)"
    }
}

# --- Profiles ------------------------------------------------------------------------------
foreach ($t in $targets) { Update-Profile $t $false }

Write-Host @"

Listo. Pasos manuales (no se pueden automatizar):
  1. Windows Terminal -> Configuracion -> Valores predeterminados -> Apariencia -> Tipo de fuente: '$fontFamily'
  2. Cerrar y abrir la terminal.
Si algo se ve raro: README.md -> "Solucion de problemas".
"@
