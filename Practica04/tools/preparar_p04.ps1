# ============================================================================
# PRACTICA 04 - PREPARACION REPRODUCIBLE DE LA BASE
# Alumno: Rene David Cabrera Gonzalez | Matricula: 240107
# ============================================================================
# Crea db_test_p04 como copia de db_test_doc y aplica:
#   * extension P04 (tablas de apoyo, etiqueta de direccion, metodos de pago)
#   * vista consolidada vw_casos para revisar los cinco escenarios
#   * procedimientos de reserva/inventario/roles
#   * usuarios de conexion AppWeb y AppMobile
#
# Requisitos:
#   $env:MYSQL_PWD = contrasena del usuario root de MySQL
#   MySQL 8.0.46 en la ruta indicada (o pasar -MysqlBin)
#
# Uso:
#   $env:MYSQL_PWD='...'
#   .\tools\preparar_p04.ps1
# ============================================================================

[CmdletBinding()]
param(
  [string]$MysqlBin = 'C:\Users\eviux\AppData\Local\Programs\MySQL\mysql-8.0.46-winx64\bin',
  [string]$Server = '127.0.0.1',
  [int]$Port = 40107,
  [string]$RootUser = 'root',
  [string]$SourceDatabase = 'db_test_doc',
  [string]$TargetDatabase = 'db_test_p04'
)

$ErrorActionPreference = 'Stop'
$p04Root = Split-Path $PSScriptRoot -Parent
$mysql = Join-Path $MysqlBin 'mysql.exe'
$mysqldump = Join-Path $MysqlBin 'mysqldump.exe'
$dumpFile = Join-Path $env:TEMP "$SourceDatabase`_p04.sql"

if (-not (Test-Path -LiteralPath $mysql)) {
  throw "No se encontro mysql.exe en $MysqlBin"
}
if (-not (Test-Path -LiteralPath $mysqldump)) {
  throw "No se encontro mysqldump.exe en $MysqlBin"
}
if (-not $env:MYSQL_PWD) {
  throw 'Defina $env:MYSQL_PWD con la contrasena del usuario root antes de ejecutar.'
}

function Invoke-P04Script {
  param(
    [Parameter(Mandatory = $true)][string]$ScriptPath,
    [Parameter(Mandatory = $true)][string]$Database
  )

  if (-not (Test-Path -LiteralPath $ScriptPath)) {
    throw "No existe el script: $ScriptPath"
  }

  & $mysql -h $Server -P $Port -u $RootUser --default-character-set=utf8mb4 `
    $Database -e "source $ScriptPath"
  if ($LASTEXITCODE -ne 0) {
    throw "Fallo el script $ScriptPath (codigo $LASTEXITCODE)"
  }
}

Write-Host "[1/7] Respaldando $SourceDatabase..."
& $mysqldump -h $Server -P $Port -u $RootUser --default-character-set=utf8mb4 `
  --routines --triggers --events --single-transaction --no-create-db `
  "--ignore-table=$SourceDatabase.vw_casos" `
  "--result-file=$dumpFile" $SourceDatabase
if ($LASTEXITCODE -ne 0) {
  throw "Fallo mysqldump (codigo $LASTEXITCODE)"
}

Write-Host "[2/7] Recreando $TargetDatabase..."
& $mysql -h $Server -P $Port -u $RootUser --default-character-set=utf8mb4 `
  -e "DROP DATABASE IF EXISTS $TargetDatabase; CREATE DATABASE $TargetDatabase CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;"
if ($LASTEXITCODE -ne 0) {
  throw "No se pudo recrear $TargetDatabase (codigo $LASTEXITCODE)"
}

Write-Host "[3/7] Restaurando datos..."
& $mysql -h $Server -P $Port -u $RootUser --default-character-set=utf8mb4 `
  $TargetDatabase -e "source $dumpFile"
if ($LASTEXITCODE -ne 0) {
  throw "Fallo la restauracion (codigo $LASTEXITCODE)"
}

Write-Host "[4/7] Aplicando extension P04..."
Invoke-P04Script -ScriptPath (Join-Path $p04Root 'scripts\00_extension_p04.sql') -Database $TargetDatabase

Write-Host "[5/7] Creando vista consolidada vw_casos..."
Invoke-P04Script -ScriptPath (Join-Path $p04Root 'scripts\10_vista_casos.sql') -Database $TargetDatabase

Write-Host "[6/7] Creando procedimientos P04..."
Invoke-P04Script -ScriptPath (Join-Path $p04Root 'scripts\02_procedimientos_p04.sql') -Database $TargetDatabase

Write-Host "[7/7] Creando usuarios de conexion y privilegios..."
Invoke-P04Script -ScriptPath (Join-Path $p04Root 'scripts\01_usuarios_app_p04.sql') -Database $TargetDatabase

Remove-Item -LiteralPath $dumpFile -Force -ErrorAction SilentlyContinue

Write-Host ''
Write-Host 'Base preparada correctamente.'
& $mysql -h $Server -P $Port -u $RootUser --default-character-set=utf8mb4 -t -e @"
SELECT '$TargetDatabase' AS base, COUNT(*) AS tablas
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = '$TargetDatabase' AND TABLE_TYPE = 'BASE TABLE';
SELECT COUNT(*) AS usuarios FROM $TargetDatabase.tb_users;
SELECT COUNT(*) AS productos FROM $TargetDatabase.tb_products;
SELECT COUNT(*) AS ordenes FROM $TargetDatabase.tb_orders;
"@
if ($LASTEXITCODE -ne 0) {
  throw "No se pudo verificar la base preparada (codigo $LASTEXITCODE)"
}
