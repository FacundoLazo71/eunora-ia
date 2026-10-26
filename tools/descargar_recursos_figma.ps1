# Descarga los recursos de Inicio que aún falten, reutilizando la navegación común.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$icons = Join-Path $root 'assets\images\inicio'
$fonts = Join-Path $root 'assets\fonts'
New-Item -ItemType Directory -Force -Path $icons, $fonts | Out-Null
$base = 'https://www.figma.com/api/mcp/asset/1ed182a1-e9f3-4284-8c6b-69479bd00aca/'
$files = [ordered]@{
  'inicio_fondo.png' = '544cc.png'
  'indicador_habitos.png' = '4cb63.png'
  'indicador_tiempo.png' = '5194f.png'
  'indicador_energia.png' = '8ecca.png'
  'loto_pausa.png' = 'ec7a9.png'
  'indicador_uso_consciente.png' = 'f4fc3.png'
  'logo_eunora.png' = '4b196.png'
  'intencion_brujula.png' = '15f04.png'
}
foreach ($name in $files.Keys) {
  $output = Join-Path $icons $name
  if ((Test-Path -LiteralPath $output) -and (Get-Item -LiteralPath $output).Length -gt 100) { continue }
  & curl.exe --fail --location --retry 2 --silent --show-error --output $output ($base + $files[$name])
  if ($LASTEXITCODE -ne 0 -or !(Test-Path -LiteralPath $output) -or (Get-Item -LiteralPath $output).Length -lt 100) {
    throw "Fallo al descargar $name. Es posible que el enlace de Figma haya caducado."
  }
}
& (Join-Path $PSScriptRoot 'organizar_recursos_compartidos.ps1')
if (!$?) { throw 'No se pudo completar la navegacion comun.' }
$fontPath = Join-Path $fonts 'Inter.ttf'
if (!(Test-Path $fontPath) -or (Get-Item $fontPath).Length -lt 10000) {
  $fontSources = @(
    'https://raw.githubusercontent.com/google/fonts/main/ofl/inter/Inter%5Bopsz%2Cwght%5D.ttf',
    'https://github.com/google/fonts/raw/refs/heads/main/ofl/inter/Inter%5Bopsz%2Cwght%5D.ttf'
  )
  $downloaded = $false
  foreach ($url in $fontSources) {
    & curl.exe --fail --location --retry 1 --silent --show-error --output $fontPath $url
    if ($LASTEXITCODE -eq 0 -and (Test-Path $fontPath) -and (Get-Item $fontPath).Length -gt 10000) {
      $downloaded = $true; break
    }
  }
  if (!$downloaded) { throw 'No se pudo descargar la tipografia Inter.' }
}
Write-Host 'Recursos de Inicio y navegacion compartida listos.' -ForegroundColor Green
