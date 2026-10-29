# Recursos originales Figma: 02.4 Descanso entre bloques (nodo 1:175).
# Ejecutar desde la raíz del proyecto Flutter:
# powershell -ExecutionPolicy Bypass -File .\tools\descargar_recursos_descanso.ps1
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$projectRoot = Split-Path -Parent $PSScriptRoot
$target = Join-Path $projectRoot 'assets\images\enfoque'
New-Item -ItemType Directory -Path $target -Force | Out-Null

$files = @(
  @{
    Name = 'descanso_fondo.png'
    Url = 'https://www.figma.com/api/mcp/asset/bb0fedf2-d26d-4a5c-9baf-d934abf9b1e1/78eb0.png'
  },
  @{
    Name = 'descanso_notificacion.png'
    Url = 'https://www.figma.com/api/mcp/asset/bb0fedf2-d26d-4a5c-9baf-d934abf9b1e1/59b12.png'
  }
)

function Test-Png([string]$Path) {
  if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { return $false }
  $file = Get-Item -LiteralPath $Path
  if ($file.Length -lt 70) { return $false }
  $stream = [System.IO.File]::OpenRead($Path)
  try {
    [byte[]]$header = New-Object byte[] 8
    if ($stream.Read($header, 0, 8) -ne 8) { return $false }
    return ($header[0] -eq 137 -and $header[1] -eq 80 -and
            $header[2] -eq 78 -and $header[3] -eq 71 -and
            $header[4] -eq 13 -and $header[5] -eq 10 -and
            $header[6] -eq 26 -and $header[7] -eq 10)
  } finally {
    $stream.Close()
  }
}

foreach ($item in $files) {
  $destination = Join-Path $target $item.Name
  if (Test-Png $destination) {
    Write-Host "Reutilizado: $($item.Name)"
    continue
  }
  $tmp = "$destination.tmp"
  try {
    Write-Host "Descargando desde Figma: $($item.Name)"
    Invoke-WebRequest -Uri $item.Url -OutFile $tmp -UseBasicParsing
    if (-not (Test-Png $tmp)) {
      throw "Figma no devolvió una imagen PNG válida."
    }
    Move-Item -LiteralPath $tmp -Destination $destination -Force
  } catch {
    Remove-Item -LiteralPath $tmp -ErrorAction SilentlyContinue
    throw "No se pudo obtener $($item.Name). El enlace temporal de Figma puede haber caducado; solicita nuevos recursos. Detalle: $_"
  }
}
$sharedBack = Join-Path $target 'volver.svg'
if (-not (Test-Path -LiteralPath $sharedBack)) {
  Write-Warning 'Falta enfoque/volver.svg. Debes instalar los recursos anteriores de Enfoque.'
}
Write-Host 'Descanso 02.4: recursos descargados y verificados.'
