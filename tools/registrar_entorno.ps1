# Genera un diagnóstico local reproducible sin modificar SDK/IDE.
$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $PSScriptRoot
$dest = Join-Path $root 'docs\ENTORNO_LOCAL_GENERADO.txt'
New-Item -ItemType Directory -Force -Path (Split-Path $dest) | Out-Null
$adb = Join-Path $env:LOCALAPPDATA 'Android\Sdk\platform-tools\adb.exe'
$lines = [System.Collections.Generic.List[string]]::new()
$lines.Add('Eunora - diagnóstico de entorno local')
$lines.Add(('Fecha: ' + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss zzz')))
foreach ($command in @('flutter --version', 'dart --version', 'flutter doctor -v', 'flutter emulators', 'flutter devices', 'java -version')) {
  $lines.Add(('=== ' + $command + ' ==='))
  $result = & cmd.exe /d /c ($command + ' 2>&1') 2>&1 | Out-String
  $lines.Add($result)
}
if (Test-Path $adb) {
  foreach ($property in @('ro.build.version.release','ro.build.version.sdk')) {
    $lines.Add(('=== Android emulador: ' + $property + ' ==='))
    $lines.Add((& $adb -s emulator-5554 shell getprop $property 2>&1 | Out-String))
  }
}
[System.IO.File]::WriteAllLines($dest, $lines, (New-Object System.Text.UTF8Encoding($false)))
Write-Host "Diagnóstico guardado en: $dest" -ForegroundColor Green
