# Figma 02.3 (nodo 1:199): un único recurso gráfico nuevo: fondo del temporizador.
# Reutiliza la campana y el icono volver de 02.2 / 02.1; no duplica navegación.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$dest = Join-Path $root 'assets\images\enfoque'
New-Item -ItemType Directory -Force -Path $dest | Out-Null
function IsPng([string]$path) {
    if (!(Test-Path -LiteralPath $path -PathType Leaf)) { return $false }
    $bytes = [IO.File]::ReadAllBytes($path)
    return $bytes.Length -gt 100 -and $bytes[0] -eq 137 -and $bytes[1] -eq 80 -and $bytes[2] -eq 78 -and $bytes[3] -eq 71
}
foreach ($f in @('preparar_campana.png')) {
    if (!(IsPng (Join-Path $dest $f))) {
        throw "Falta el icono ya compartido: $f. Ejecuta antes el script de recursos 02.2."
    }
}
if (!(Test-Path -LiteralPath (Join-Path $dest 'volver.svg'))) {
    throw 'Falta volver.svg. Debes conservar los recursos descargados de 02.1.'
}
$url = 'https://www.figma.com/api/mcp/asset/4717212a-84ed-4b26-9048-453054950677/00d98.png'
$target = Join-Path $dest 'temporizador_fondo.png'
if (!(IsPng $target)) {
    Write-Host 'Descargando fondo original del temporizador 02.3...'
    & curl.exe --fail --location --retry 2 --silent --show-error --output $target $url
    if ($LASTEXITCODE -ne 0 -or !(IsPng $target)) {
        Remove-Item -LiteralPath $target -Force -ErrorAction SilentlyContinue
        throw 'No se descargó el fondo. El enlace de Figma podría haber caducado; solicita un enlace actualizado.'
    }
}
Write-Host 'Recursos del temporizador listos: un fondo nuevo, iconos compartidos.' -ForegroundColor Green
