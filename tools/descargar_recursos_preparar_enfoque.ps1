# Pantalla 02.2 Figma nodo 1:222: solo tres assets NUEVOS.
# Reutiliza diana `opcion_objetivo.png` y `volver.svg` de 02.1.
# No modifica ni pubspec.yaml ni los iconos de navegación compartidos.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$dest = Join-Path $root 'assets\images\enfoque'
New-Item -ItemType Directory -Force -Path $dest | Out-Null

function Test-Png([string]$path) {
    if (!(Test-Path -LiteralPath $path -PathType Leaf)) { return $false }
    $file = [System.IO.File]::ReadAllBytes($path)
    return $file.Length -gt 100 -and $file[0] -eq 137 -and $file[1] -eq 80 -and $file[2] -eq 78 -and $file[3] -eq 71
}

$existing = Join-Path $dest 'opcion_objetivo.png'
if (!(Test-Png $existing)) {
    throw 'Falta opcion_objetivo.png de 02.1. Conserva/recupera los recursos de Enfoque anteriores.'
}
if (!(Test-Path -LiteralPath (Join-Path $dest 'volver.svg') -PathType Leaf)) {
    throw 'Falta volver.svg de 02.1. Conserva/recupera los recursos de Enfoque anteriores.'
}

$base = 'https://www.figma.com/api/mcp/asset/028b0fff-2f0a-4ba8-a07c-d864ea378d57/'
$assets = [ordered]@{
    'preparar_mensaje_fondo.png' = '1f765.png'
    'preparar_aura.png' = '4837b.png'
    'preparar_campana.png' = '27141.png'
}
foreach ($file in $assets.Keys) {
    $target = Join-Path $dest $file
    if (Test-Png $target) {
        Write-Host "Reutilizado: $file"
        continue
    }
    Write-Host "Descargando $file desde el frame 02.2..."
    & curl.exe --fail --location --retry 2 --silent --show-error --output $target ($base + $assets[$file])
    if ($LASTEXITCODE -ne 0 -or !(Test-Png $target)) {
        Remove-Item -LiteralPath $target -Force -ErrorAction SilentlyContinue
        throw "Falló $file. Puede haber caducado el enlace temporal de Figma."
    }
}
Write-Host 'Recursos 02.2 listos, sin duplicar assets de 02.1 ni la barra de navegacion.' -ForegroundColor Green
