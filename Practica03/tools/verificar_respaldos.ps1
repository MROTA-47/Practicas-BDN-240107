# ============================================================================
# Verifica la integridad de los respaldos progresivos de la Practica 03.
# Alumno: Rene David Cabrera Gonzalez | Matricula: 240107
# ----------------------------------------------------------------------------
# 1. Calcula la huella SHA-256 de cada .zip.
# 2. Restaura el respaldo 02 en una base temporal y cuenta sus objetos.
# 3. Restaura el respaldo final 06 en otra base temporal y cuenta sus objetos.
# 4. Elimina las bases temporales al terminar.
# ============================================================================

$ErrorActionPreference = 'Stop'

$mysql   = 'C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe'
$host_   = '127.0.0.1'
$port    = '40107'
$user    = 'root'
$dir     = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\docs\respaldos'))
$tmpRoot = 'C:\Users\PC-28\AppData\Local\Temp\opencode'

function Exec-Sql {
  param([string]$base, [string]$sql)
  & $mysql -h $host_ -P $port -u $user --default-character-set=utf8mb4 -D $base -e $sql
  if ($LASTEXITCODE -ne 0) { throw "Fallo SQL en $base" }
}

function Restaurar {
  param([string]$zip, [string]$baseTemporal, [int]$indice)
  $tmp = Join-Path $tmpRoot "restore_p03_$indice"
  Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
  New-Item -ItemType Directory -Force -Path $tmp | Out-Null
  Expand-Archive -Path $zip -DestinationPath $tmp -Force
  $sql = (Get-ChildItem $tmp -Filter *.sql | Select-Object -First 1).FullName
  & $mysql -h $host_ -P $port -u $user --default-character-set=utf8mb4 `
    -e "DROP DATABASE IF EXISTS $baseTemporal; CREATE DATABASE $baseTemporal CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;"
  & $mysql -h $host_ -P $port -u $user --default-character-set=utf8mb4 -D $baseTemporal -e "source $sql"
  if ($LASTEXITCODE -ne 0) { throw "No se pudo restaurar $zip" }
}

Write-Output '== 7.1 ARCHIVOS DE RESPALDO Y HUELLA SHA-256 =='
Get-ChildItem $dir -Filter '*.zip' | Sort-Object Name | ForEach-Object {
  $hash = (Get-FileHash $_.FullName -Algorithm SHA256).Hash
  "{0}`t{1} MB`t{2}" -f $_.Name, [math]::Round($_.Length / 1MB, 2), $hash
}

Write-Output ''
Write-Output '== 7.2 RESTAURACION DEL RESPALDO 02 (DATOS BASE) =='
Restaurar -zip (Join-Path $dir 'db_test_20261112_02_datos_base.zip') -baseTemporal 'db_test_restore_stage02' -indice 2
& $mysql -h $host_ -P $port -u $user --default-character-set=utf8mb4 --table -D db_test_restore_stage02 `
  -e "SELECT (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA='db_test_restore_stage02' AND TABLE_TYPE='BASE TABLE') AS tablas, (SELECT COUNT(*) FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA='db_test_restore_stage02') AS triggers, (SELECT COUNT(*) FROM information_schema.VIEWS WHERE TABLE_SCHEMA='db_test_restore_stage02') AS vistas, (SELECT COUNT(*) FROM tb_users) AS usuarios, (SELECT COUNT(*) FROM tb_products) AS productos, (SELECT COUNT(*) FROM tbc_categories) AS categorias;"

Write-Output ''
Write-Output '== 7.3 RESTAURACION DEL RESPALDO FINAL 06 =='
Restaurar -zip (Join-Path $dir 'db_test_20261112_06_final_completo.zip') -baseTemporal 'db_test_restore_final' -indice 6
& $mysql -h $host_ -P $port -u $user --default-character-set=utf8mb4 --table -D db_test_restore_final `
  -e "SELECT (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA='db_test_restore_final' AND TABLE_TYPE='BASE TABLE') AS tablas, (SELECT COUNT(*) FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA='db_test_restore_final') AS triggers, (SELECT COUNT(*) FROM information_schema.VIEWS WHERE TABLE_SCHEMA='db_test_restore_final') AS vistas, (SELECT COUNT(*) FROM information_schema.ROUTINES WHERE ROUTINE_SCHEMA='db_test_restore_final') AS rutinas, (SELECT COUNT(*) FROM tb_users) AS usuarios, (SELECT COUNT(*) FROM tb_products) AS productos, (SELECT COUNT(*) FROM tb_orders) AS ordenes, (SELECT COUNT(*) FROM tb_logs) AS bitacora;"

& $mysql -h $host_ -P $port -u $user -e "DROP DATABASE db_test_restore_stage02; DROP DATABASE db_test_restore_final;"
Remove-Item (Join-Path $tmpRoot 'restore_p03_2'), (Join-Path $tmpRoot 'restore_p03_6') -Recurse -Force -ErrorAction SilentlyContinue
