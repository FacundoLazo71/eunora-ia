# Migración de iconos de navegación: un archivo compartido por icono/estado.
# Primero aprovecha imágenes ya instaladas. Descarga solo las que falten.
# Se puede ejecutar de nuevo sin duplicar archivos.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$target = Join-Path $root 'assets\images\shared'
New-Item -ItemType Directory -Force -Path $target | Out-Null

function Test-Png([string]$path) {
    if (!(Test-Path -LiteralPath $path -PathType Leaf)) { return $false }
    $b = [System.IO.File]::ReadAllBytes($path)
    return ($b.Length -gt 100 -and $b[0] -eq 137 -and $b[1] -eq 80 -and $b[2] -eq 78 -and $b[3] -eq 71)
}

$homeBase = 'https://www.figma.com/api/mcp/asset/1ed182a1-e9f3-4284-8c6b-69479bd00aca/'
$focusBase = 'https://www.figma.com/api/mcp/asset/b2341903-dfbc-4d08-9238-507433e001ec/'
$items = @(
    @{ target='nav_inicio_activo.png'; old='inicio\nav_inicio.png'; url=($homeBase+'8e175.png') },
    @{ target='nav_inicio_inactivo.png'; old='enfoque\nav_inicio_inactivo.png'; url=($focusBase+'531f1.png') },
    @{ target='nav_enfoque_inactivo.png'; old='inicio\nav_enfoque.png'; url=($homeBase+'192d1.png') },
    @{ target='nav_enfoque_activo.png'; old='enfoque\nav_enfoque_activo.png'; url=($focusBase+'ec75b.png') },
    @{ target='nav_analitica_inactiva.png'; old='inicio\nav_analitica.png'; url=($homeBase+'7a843.png') },
    @{ target='nav_perfil_inactivo.png'; old='inicio\nav_perfil.png'; url=($homeBase+'61044.png') }
)

foreach ($item in $items) {
    $dest = Join-Path $target $item.target
    $old = Join-Path (Join-Path $root 'assets\images') $item.old
    if (Test-Png $dest) {
        Write-Host "Ya existe: $($item.target)"
    } elseif (Test-Png $old) {
        Copy-Item -LiteralPath $old -Destination $dest -Force
        Write-Host "Reutilizado desde Inicio/Enfoque: $($item.target)"
    } else {
        Write-Host "Descargando de Figma: $($item.target)"
        & curl.exe --fail --location --retry 2 --silent --show-error --output $dest $item.url
        if ($LASTEXITCODE -ne 0 -or !(Test-Png $dest)) {
            Remove-Item -LiteralPath $dest -Force -ErrorAction SilentlyContinue
            throw "Falta $($item.target): descarga fallida o enlace temporal de Figma caducado."
        }
    }
}

# Borrar antiguos iconos de navegación, ya no referenciados en Flutter.
# La versión única permanece en assets/images/shared.
$obsolete = @(
  'inicio\nav_inicio.png', 'inicio\nav_enfoque.png',
  'inicio\nav_analitica.png', 'inicio\nav_perfil.png',
  'enfoque\nav_inicio_inactivo.png', 'enfoque\nav_enfoque_activo.png',
  'enfoque\nav_analitica_inactiva.png'
)
foreach ($file in $obsolete) {
  $oldPath = Join-Path (Join-Path $root 'assets\images') $file
  if (Test-Path -LiteralPath $oldPath) {
    Remove-Item -LiteralPath $oldPath -Force
  }
}
# Registrar la carpeta compartida en el manifiesto EXISTENTE,
# sin reemplazar las dependencias que ya tiene el usuario.
$pubspecPath = Join-Path $root 'pubspec.yaml'
if (!(Test-Path -LiteralPath $pubspecPath)) { throw 'No se encontró pubspec.yaml.' }
$pubspec = [System.IO.File]::ReadAllText($pubspecPath, [System.Text.Encoding]::UTF8)
if ($pubspec -notmatch '(?m)^[ \t]*-[ \t]*assets/images/shared/[ \t]*$') {
    $match = [regex]::Match($pubspec, '(?m)^([ \t]*-[ \t]*assets/images/enfoque/[ \t]*)(\r?\n)')
    if (!$match.Success) { throw 'No se encontró assets/images/enfoque/ en pubspec.yaml. Agrega manualmente assets/images/shared/.' }
    $linebreak = $match.Groups[2].Value
    $insert = $match.Groups[1].Value + $linebreak + '    - assets/images/shared/' + $linebreak
    $pubspec = $pubspec.Substring(0, $match.Index) + $insert + $pubspec.Substring($match.Index + $match.Length)
    [System.IO.File]::WriteAllText($pubspecPath, $pubspec, (New-Object System.Text.UTF8Encoding($false)))
    Write-Host 'pubspec.yaml actualizado, manteniendo las dependencias existentes.'
}
Write-Host 'Navegacion compartida lista. No quedan iconos de navegacion duplicados.' -ForegroundColor Green
