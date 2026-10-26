# Recursos originales específicos de la pantalla 02.1 Enfoque, nodo Figma 1:292.
# La barra inferior usa los recursos compartidos: assets/images/shared.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$dest = Join-Path $root 'assets\images\enfoque'
New-Item -ItemType Directory -Force -Path $dest | Out-Null
$base = 'https://www.figma.com/api/mcp/asset/b2341903-dfbc-4d08-9238-507433e001ec/'
$files = [ordered]@{
  'enfoque_fondo.png' = 'cc57e.png'
  'sugerencia_agenda.png' = 'd10a4.png'
  'opcion_agenda.png' = 'd4565.png'
  'opcion_objetivo.png' = 'bd8d4.png'
  'opcion_libre.png' = 'eea98.png'
  'volver.svg' = '2a641.svg'
}
foreach ($name in $files.Keys) {
  $output = Join-Path $dest $name
  $valid = $false
  if (Test-Path -LiteralPath $output -PathType Leaf) {
    $bytes = [System.IO.File]::ReadAllBytes($output)
    $valid = ($bytes.Length -gt 100)
    if ($valid -and $name.EndsWith('.png')) {
      $valid = $bytes[0] -eq 137 -and $bytes[1] -eq 80 -and $bytes[2] -eq 78 -and $bytes[3] -eq 71
    } elseif ($valid) {
      $valid = [System.Text.Encoding]::UTF8.GetString($bytes) -match '<svg'
    }
  }
  if ($valid) {
    Write-Host "Ya existe: $name"
    continue
  }
  Write-Host "Descargando: $name"
  & curl.exe --fail --location --retry 2 --silent --show-error --output $output ($base + $files[$name])
  if ($LASTEXITCODE -ne 0 -or !(Test-Path -LiteralPath $output) -or (Get-Item -LiteralPath $output).Length -lt 100) {
    Remove-Item -LiteralPath $output -Force -ErrorAction SilentlyContinue
    throw "Fallo al descargar $name. Es posible que el enlace de Figma haya caducado."
  }
}
& (Join-Path $PSScriptRoot 'organizar_recursos_compartidos.ps1')
if (!$?) { throw 'No se pudieron preparar los iconos de navegacion.' }
Write-Host 'Recursos de Enfoque y barra de navegacion listos.' -ForegroundColor Green
