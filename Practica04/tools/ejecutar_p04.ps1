# ============================================================================
# PRACTICA 04 - EJECUCION COMPLETA Y GENERACION DE EVIDENCIAS
# Alumno: Rene David Cabrera Gonzalez | Matricula: 240107
# ============================================================================
# Uso recomendado:
#   $env:MYSQL_PWD='...'          # contrasena root
#   .\tools\ejecutar_p04.ps1
#
# Si la base db_test_p04 ya fue preparada:
#   .\tools\ejecutar_p04.ps1 -SkipPrepare
#
# El script:
#   1. Prepara db_test_p04 desde db_test_doc (salvo -SkipPrepare).
#   2. Ejecuta los casos 1, 3 y 5 como AppWeb.
#   3. Ejecuta los casos 2 y 4 como AppMobile.
#   4. Ejecuta la verificacion PASS/FAIL y la evidencia de privilegios.
#   5. Crea la vista consolidada vw_casos y genera su evidencia.
#   6. Ejecuta las consultas de negocio y trazabilidad.
# ============================================================================

[CmdletBinding()]
param(
  [switch]$SkipPrepare,
  [string]$MysqlBin = 'C:\Users\eviux\AppData\Local\Programs\MySQL\mysql-8.0.46-winx64\bin',
  [string]$Server = '127.0.0.1',
  [int]$Port = 40107,
  [string]$RootUser = 'root',
  [string]$Database = 'db_test_p04'
)

$ErrorActionPreference = 'Stop'
$OutputEncoding = [System.Text.Encoding]::UTF8
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$p04Root = Split-Path $PSScriptRoot -Parent
$scripts = Join-Path $p04Root 'scripts'
$evidence = Join-Path $p04Root 'docs\evidencias'
$mysql = Join-Path $MysqlBin 'mysql.exe'
$rootPassword = $env:MYSQL_PWD

if (-not (Test-Path -LiteralPath $mysql)) {
  throw "No se encontro mysql.exe en $MysqlBin"
}
if (-not $rootPassword) {
  throw 'Defina $env:MYSQL_PWD con la contrasena del usuario root antes de ejecutar.'
}
if (-not (Test-Path -LiteralPath $evidence)) {
  New-Item -ItemType Directory -Path $evidence | Out-Null
}

function Invoke-P04Capture {
  param(
    [Parameter(Mandatory = $true)][string]$ScriptPath,
    [Parameter(Mandatory = $true)][string]$User,
    [Parameter(Mandatory = $true)][string]$Password,
    [Parameter(Mandatory = $true)][string]$OutFile
  )

  if (-not (Test-Path -LiteralPath $ScriptPath)) {
    throw "No existe el script: $ScriptPath"
  }

  $previous = $env:MYSQL_PWD
  $env:MYSQL_PWD = $Password
  try {
    $commandLine = '"' + $mysql + '" -h ' + $Server + ' -P ' + $Port +
      ' -u ' + $User + ' --default-character-set=utf8mb4 --table ' +
      $Database + ' -e "source ' + $ScriptPath + '" > "' + $OutFile + '" 2>&1'
    & cmd.exe /d /c $commandLine
    $code = $LASTEXITCODE
  }
  finally {
    $env:MYSQL_PWD = $previous
  }

  if ($code -ne 0) {
    throw "Fallo $ScriptPath con el usuario $User (codigo $code). Revise $OutFile"
  }
  Write-Host "  OK -> $OutFile"
}

function Invoke-P04Query {
  param(
    [Parameter(Mandatory = $true)][string]$Query,
    [Parameter(Mandatory = $true)][string]$OutFile
  )

  $previous = $env:MYSQL_PWD
  $env:MYSQL_PWD = $rootPassword
  try {
    $output = & $mysql -h $Server -P $Port -u $RootUser --default-character-set=utf8mb4 `
      --table $Database -e $Query 2>&1
    $code = $LASTEXITCODE
  }
  finally {
    $env:MYSQL_PWD = $previous
  }

  $output | Out-File -LiteralPath $OutFile -Encoding utf8
  if ($code -ne 0) {
    throw "Fallo la consulta de preparacion (codigo $code)"
  }
}

if (-not $SkipPrepare) {
  Write-Host '[PREPARACION] Creando db_test_p04 desde db_test_doc...'
  $prepareScript = Join-Path $PSScriptRoot 'preparar_p04.ps1'
  try {
    $prepareOutput = & $prepareScript -MysqlBin $MysqlBin -Server $Server `
      -Port $Port -RootUser $RootUser -TargetDatabase $Database *>&1
    $prepareOutput | Out-File -LiteralPath (Join-Path $evidence '00_preparacion.txt') -Encoding utf8
  }
  catch {
    $_ | Out-String | Out-File -LiteralPath (Join-Path $evidence '00_preparacion.txt') -Encoding utf8
    throw
  }
  Write-Host '  OK -> docs\evidencias\00_preparacion.txt'
}
else {
  Write-Host '[PREPARACION] Omitida (-SkipPrepare).'
  Invoke-P04Query -Query @"
SELECT '$Database' AS base, COUNT(*) AS tablas
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = '$Database' AND TABLE_TYPE = 'BASE TABLE';
SELECT COUNT(*) AS usuarios FROM tb_users;
SELECT COUNT(*) AS productos FROM tb_products;
SELECT COUNT(*) AS ordenes FROM tb_orders;
"@ -OutFile (Join-Path $evidence '00_preparacion.txt')
}

Write-Host '[CASO 1] AppWeb - compra exitosa'
Invoke-P04Capture -ScriptPath (Join-Path $scripts '03_caso_1_compra_exitosa.sql') `
  -User 'AppWeb' -Password 'AppWeb#240107' `
  -OutFile (Join-Path $evidence '01_caso_1_compra_exitosa.txt')

Write-Host '[CASO 2] AppMobile - credito, reclamo y reenvio'
Invoke-P04Capture -ScriptPath (Join-Path $scripts '04_caso_2_reclamo_reenvio.sql') `
  -User 'AppMobile' -Password 'AppMobile#240107' `
  -OutFile (Join-Path $evidence '02_caso_2_reclamo_reenvio.txt')

Write-Host '[CASO 3] AppWeb - cancelacion parcial y reembolso'
Invoke-P04Capture -ScriptPath (Join-Path $scripts '05_caso_3_cancelacion_parcial.sql') `
  -User 'AppWeb' -Password 'AppWeb#240107' `
  -OutFile (Join-Path $evidence '03_caso_3_cancelacion_parcial.txt')

Write-Host '[CASO 4] AppMobile - punto de recoleccion'
Invoke-P04Capture -ScriptPath (Join-Path $scripts '06_caso_4_punto_recoleccion.sql') `
  -User 'AppMobile' -Password 'AppMobile#240107' `
  -OutFile (Join-Path $evidence '04_caso_4_punto_recoleccion.txt')

Write-Host '[CASO 5] AppWeb - sin inventario y reasignacion de cupon'
Invoke-P04Capture -ScriptPath (Join-Path $scripts '07_caso_5_sin_inventario.sql') `
  -User 'AppWeb' -Password 'AppWeb#240107' `
  -OutFile (Join-Path $evidence '05_caso_5_sin_inventario.txt')

Write-Host '[VERIFICACION] PASS/FAIL de los cinco casos'
Invoke-P04Capture -ScriptPath (Join-Path $scripts '08_verificacion_p04.sql') `
  -User $RootUser -Password $rootPassword `
  -OutFile (Join-Path $evidence '06_verificacion_general.txt')

Write-Host '[EVIDENCIA] Conexiones y privilegios'
Invoke-P04Capture -ScriptPath (Join-Path $scripts '09_conexiones_privilegios.sql') `
  -User $RootUser -Password $rootPassword `
  -OutFile (Join-Path $evidence '07_conexiones_privilegios.txt')

Write-Host '[VISTA] Creando vista consolidada de los cinco casos'
Invoke-P04Capture -ScriptPath (Join-Path $scripts '10_vista_casos.sql') `
  -User $RootUser -Password $rootPassword `
  -OutFile (Join-Path $evidence '09_vista_casos.txt')

Write-Host '[EVIDENCIA] Consultas de negocio y trazabilidad'
Invoke-P04Capture -ScriptPath (Join-Path $p04Root 'queries\consultas_negocio_p04.sql') `
  -User $RootUser -Password $rootPassword `
  -OutFile (Join-Path $evidence '08_consultas_negocio.txt')

Write-Host ''
Write-Host 'Ejecucion terminada. Evidencias en:'
Get-ChildItem -LiteralPath $evidence -Filter '*.txt' |
  Sort-Object Name |
  Select-Object Name, Length
