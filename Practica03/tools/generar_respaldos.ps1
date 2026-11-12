# ============================================================================
# Genera los respaldos progresivos de la Practica 03.
# Alumno: Rene David Cabrera Gonzalez | Matricula: 240107
# ----------------------------------------------------------------------------
# Requiere la instancia MySQL en 127.0.0.1:40107 y la variable MYSQL_PWD.
# Cada respaldo es un archivo .zip que contiene un .sql restaurable:
#   * 01: estructura completa (25 tablas, triggers, vistas, rutinas, eventos)
#   * 02: estructura + catalogos base y las 8 cuentas iniciales
#   * 03: + los 7,500 usuarios simulados y sus datos personales
#   * 04: + los 7,000 productos, categorias, vendedores e inventario
#   * 05: + direcciones y 400 operaciones comerciales
#   * 06: respaldo final completo, incluida la bitacora tb_logs
# ============================================================================

$ErrorActionPreference = 'Stop'

$mysqldump = 'C:\Program Files\MySQL\MySQL Server 8.0\bin\mysqldump.exe'
$host_     = '127.0.0.1'
$port      = '40107'
$user      = 'root'
$db        = 'db_test'
$fecha     = '20261112'
$dir       = Join-Path $PSScriptRoot '..\docs\respaldos'
$dir       = [System.IO.Path]::GetFullPath($dir)
New-Item -ItemType Directory -Force -Path $dir | Out-Null

$opciones = @(
  "-h", $host_, "-P", $port, "-u", $user,
  "--default-character-set=utf8mb4",
  "--single-transaction",
  "--routines", "--triggers", "--events",
  "--skip-comments"
)

function Invoke-Dump {
  param(
    [string]$archivo,
    [string[]]$extra = @(),
    [string[]]$tablas = @()
  )
  & $mysqldump @opciones @extra "--result-file=$archivo" $db @tablas
  if ($LASTEXITCODE -ne 0) { throw "mysqldump fallo al generar $archivo" }
}

function Unir-Archivos {
  param([string]$salida, [string[]]$partes)
  $bytes = New-Object System.Collections.Generic.List[byte]
  foreach ($parte in $partes) {
    $bytes.AddRange([System.IO.File]::ReadAllBytes($parte))
    $bytes.AddRange([System.Text.Encoding]::ASCII.GetBytes("`r`n"))
  }
  [System.IO.File]::WriteAllBytes($salida, $bytes.ToArray())
}

function Comprimir {
  param([string]$sql, [string]$zip)
  Compress-Archive -Path $sql -DestinationPath $zip -Force
  Remove-Item $sql -Force
}

$schema = Join-Path $dir '_schema.sql'
Invoke-Dump -archivo $schema -extra @('--no-data')

$base = @(
  'tb_countries','tb_roles','tb_suppliers','tb_warehouses','tb_carriers',
  'tb_coupons','tbc_categories'
)

# ----------------------------------------------------------------------------
# 01. Estructura completa
# ----------------------------------------------------------------------------
$stage01 = Join-Path $dir '_stage01.sql'
Copy-Item $schema $stage01 -Force
Comprimir -sql $stage01 -zip (Join-Path $dir "db_test_${fecha}_01_esquema_completo.zip")

# ----------------------------------------------------------------------------
# 02. Catalogos base + 8 cuentas iniciales
# ----------------------------------------------------------------------------
$data02 = Join-Path $dir '_data02.sql'
$partes = @()
$p1 = Join-Path $dir '_p1.sql'
$p2 = Join-Path $dir '_p2.sql'
$p3 = Join-Path $dir '_p3.sql'
$p4 = Join-Path $dir '_p4.sql'
Invoke-Dump -archivo $p1 -extra @('--no-create-info','--skip-triggers') -tablas $base
$partes += $p1
Invoke-Dump -archivo $p2 -extra @('--no-create-info','--skip-triggers','--where=ID <= 8') -tablas @('tb_users')
$partes += $p2
Invoke-Dump -archivo $p3 -extra @('--no-create-info','--skip-triggers','--where=ID <= 8') -tablas @('tb_people')
$partes += $p3
Invoke-Dump -archivo $p4 -extra @('--no-create-info','--skip-triggers','--where=user_ID <= 8') -tablas @('tbd_users_roles')
$partes += $p4
Unir-Archivos -salida $data02 -partes $partes
Remove-Item $p1,$p2,$p3,$p4 -Force

$stage02 = Join-Path $dir '_stage02.sql'
Unir-Archivos -salida $stage02 -partes @($schema, $data02)
Comprimir -sql $stage02 -zip (Join-Path $dir "db_test_${fecha}_02_datos_base.zip")

# ----------------------------------------------------------------------------
# 03. Usuarios simulados
# ----------------------------------------------------------------------------
$data03 = Join-Path $dir '_data03.sql'
$partes = @()
$p = Join-Path $dir '_p.sql'
Invoke-Dump -archivo $p -extra @('--no-create-info','--skip-triggers') -tablas ($base + @('tb_users','tb_people','tbd_users_roles'))
$partes += $p
Unir-Archivos -salida $data03 -partes $partes

$stage03 = Join-Path $dir '_stage03.sql'
Unir-Archivos -salida $stage03 -partes @($schema, $data03)
Comprimir -sql $stage03 -zip (Join-Path $dir "db_test_${fecha}_03_usuarios_7500.zip")

# ----------------------------------------------------------------------------
# 04. Productos, categorias e inventario
# ----------------------------------------------------------------------------
$data04 = Join-Path $dir '_data04.sql'
$partes = @()
Invoke-Dump -archivo $p -extra @('--no-create-info','--skip-triggers') -tablas ($base + @(
  'tb_users','tb_people','tbd_users_roles',
  'tb_products','tbd_products_categories','tbd_products_users_providers','tb_inventory'))
$partes += $p
Unir-Archivos -salida $data04 -partes $partes

$stage04 = Join-Path $dir '_stage04.sql'
Unir-Archivos -salida $stage04 -partes @($schema, $data04)
Comprimir -sql $stage04 -zip (Join-Path $dir "db_test_${fecha}_04_productos_7000.zip")

# ----------------------------------------------------------------------------
# 05. Direcciones y operaciones comerciales
# ----------------------------------------------------------------------------
$data05 = Join-Path $dir '_data05.sql'
$partes = @()
Invoke-Dump -archivo $p -extra @('--no-create-info','--skip-triggers') -tablas ($base + @(
  'tb_users','tb_people','tbd_users_roles',
  'tb_products','tbd_products_categories','tbd_products_users_providers','tb_inventory',
  'tb_addresses','tb_carts','tbd_carts_products','tb_orders','tbd_orders_products',
  'tb_payments','tb_transactions','tb_shipments','tb_reviews','tbd_users_wishlist_products'))
$partes += $p
Unir-Archivos -salida $data05 -partes $partes

$stage05 = Join-Path $dir '_stage05.sql'
Unir-Archivos -salida $stage05 -partes @($schema, $data05)
Comprimir -sql $stage05 -zip (Join-Path $dir "db_test_${fecha}_05_operaciones_400.zip")

# ----------------------------------------------------------------------------
# 06. Respaldo final completo (incluye tb_logs)
# ----------------------------------------------------------------------------
$final = Join-Path $dir "db_test_${fecha}_06_final_completo.sql"
Invoke-Dump -archivo $final
Comprimir -sql $final -zip (Join-Path $dir "db_test_${fecha}_06_final_completo.zip")

# ----------------------------------------------------------------------------
# Limpieza de temporales
# ----------------------------------------------------------------------------
Remove-Item $schema,$data02,$data03,$data04,$data05,$p -Force -ErrorAction SilentlyContinue

Get-ChildItem $dir -Filter '*.zip' |
  Sort-Object Name |
  Select-Object Name, @{N='MB';E={[math]::Round($_.Length/1MB,2)}} |
  Format-Table -AutoSize
