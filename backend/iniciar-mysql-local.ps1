param(
  [string]$Base = 'D:\laragon\bin\mysql\mysql-8.0.30-winx64'
)

$ErrorActionPreference = 'Stop'
$data = Join-Path $PSScriptRoot '.mysql\data'
$server = Join-Path $Base 'bin\mysqld.exe'

if (!(Test-Path -LiteralPath $server -PathType Leaf)) {
  throw 'Indica la carpeta de MySQL con -Base.'
}
if (!(Test-Path -LiteralPath (Join-Path $data 'mysql.ibd') -PathType Leaf)) {
  throw 'Este directorio de MySQL todavía no está preparado. Consulta el README.'
}

Push-Location -LiteralPath $data
try {
  & $server --no-defaults "--basedir=$Base" "--datadir=$data" "--innodb-undo-directory=$data" --port=3307 --bind-address=127.0.0.1 --mysqlx=OFF --innodb-buffer-pool-size=96M --console
  $status = $LASTEXITCODE
} finally {
  Pop-Location
}
exit $status
