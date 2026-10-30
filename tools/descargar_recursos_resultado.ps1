# Recursos exactos Figma 02.5 Resultado (nodo 1:125).
# Ejecutar desde la raíz de Eunora, dentro de los 7 días posteriores a generar el paquete.
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$target = Join-Path (Split-Path -Parent $PSScriptRoot) 'assets\images\enfoque'
New-Item -ItemType Directory -Path $target -Force | Out-Null
$prefix = 'https://www.figma.com/api/mcp/asset/30fde966-a1ed-4cfd-a4d7-4e25d26871ca'
$files = @(
  @{ Name='resultado_fondo.png'; Url="$prefix/cc57e.png" },
  @{ Name='resultado_banner.png'; Url="$prefix/31d15.png" },
  @{ Name='resultado_check.png'; Url="$prefix/65ea3.png" },
  @{ Name='resultado_reloj.png'; Url="$prefix/fbe70.png" },
  @{ Name='resultado_objetivo.png'; Url="$prefix/bd8d4.png" },
  @{ Name='resultado_circulo_verde.svg'; Url="$prefix/e30e1.svg" },
  @{ Name='resultado_circulo_azul.svg'; Url="$prefix/fe636.svg" },
  @{ Name='resultado_tarea_completa.svg'; Url="$prefix/c3e95.svg" },
  @{ Name='resultado_tarea_en_progreso.svg'; Url="$prefix/8b596.svg" },
  @{ Name='resultado_tarea_pendiente.svg'; Url="$prefix/bcbb7.svg" }
)

function Test-Asset([string]$file) {
  if (-not (Test-Path -LiteralPath $file -PathType Leaf)) { return $false }
  if ((Get-Item -LiteralPath $file).Length -lt 50) { return $false }
  if ($file.ToLower().EndsWith('.svg')) {
    $value = Get-Content -LiteralPath $file -Raw
    return $value -match '<svg' -and $value -match '</svg>'
  }
  $stream = [System.IO.File]::OpenRead($file)
  try {
    [byte[]]$header = New-Object byte[] 8
    if ($stream.Read($header, 0, 8) -ne 8) { return $false }
    return ($header[0] -eq 137 -and $header[1] -eq 80 -and
            $header[2] -eq 78 -and $header[3] -eq 71 -and
            $header[4] -eq 13 -and $header[5] -eq 10 -and
            $header[6] -eq 26 -and $header[7] -eq 10)
  } finally { $stream.Dispose() }
}

foreach ($asset in $files) {
  $destination = Join-Path $target $asset.Name
  if (Test-Asset $destination) {
    Write-Host "Reutilizado: $($asset.Name)"
    continue
  }
  $temp = "$destination.tmp"
  try {
    Write-Host "Figma 02.5: descargando $($asset.Name)"
    Invoke-WebRequest -Uri $asset.Url -OutFile $temp -UseBasicParsing
    # La validación de extensión debe funcionar aun con la extensión .tmp.
    if ($asset.Name.EndsWith('.svg')) {
      $value = Get-Content -LiteralPath $temp -Raw
      if ($value -notmatch '<svg' -or $value -notmatch '</svg>') {
        throw 'La respuesta no contiene SVG válido.'
      }
    } else {
      if ((Get-Item $temp).Length -lt 70) { throw 'PNG vacío.' }
      $stream = [System.IO.File]::OpenRead($temp)
      try {
        [byte[]]$magic = New-Object byte[] 8
        [void]$stream.Read($magic,0,8)
        if ($magic[0] -ne 137 -or $magic[1] -ne 80 -or $magic[2] -ne 78 -or
            $magic[3] -ne 71) { throw 'La respuesta no es PNG.' }
      } finally { $stream.Dispose() }
    }
    Move-Item -LiteralPath $temp -Destination $destination -Force
  } catch {
    Remove-Item -LiteralPath $temp -ErrorAction SilentlyContinue
    throw "Error al descargar $($asset.Name). Puede haber caducado el enlace temporal de Figma. Detalle: $_"
  }
}
if (-not (Test-Path -LiteralPath (Join-Path $target 'volver.svg'))) {
  throw 'Falta volver.svg. Primero instala los recursos existentes de Enfoque.'
}
Write-Host 'Recursos originales de 02.5 descargados y verificados.'
