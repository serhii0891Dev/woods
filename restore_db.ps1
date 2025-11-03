param(
    [Parameter(Mandatory=$true)]
    [string]$BackupFile
)

$env:Path += ";C:\Program Files\MySQL\MySQL Server 8.0\bin"
$env:Path += ";C:\Program Files\MariaDB 10.11\bin"
$env:Path += ";C:\xampp\mysql\bin"
$env:Path += ";C:\wamp64\bin\mysql\mysql8.0.37\bin"

if (-not (Test-Path $BackupFile)) {
    Write-Host "Backup file not found: $BackupFile" -ForegroundColor Red
    exit 1
}

$dbName = if ($env:APP_ENV -eq "local") { $env:DB_DATABASE } else { $env:PROD_DB_DATABASE }
if (-not $dbName) { $dbName = "new_woodstre" }

$host = if ($env:APP_ENV -eq "local") { $env:DB_HOST } else { $env:PROD_DB_HOST }
if (-not $host) { $host = "85.198.119.37" }

$port = if ($env:APP_ENV -eq "local") { $env:DB_PORT } else { $env:PROD_DB_PORT }
if (-not $port) { $port = "3306" }

$username = if ($env:APP_ENV -eq "local") { $env:DB_USERNAME } else { $env:PROD_DB_USERNAME }
if (-not $username) { $username = "new_woodstre" }

$password = if ($env:APP_ENV -eq "local") { $env:DB_PASSWORD } else { $env:PROD_DB_PASSWORD }
if (-not $password) { $password = "yHQhKKgWh8QbRcXk" }

Write-Host "WARNING: This will overwrite database: $dbName" -ForegroundColor Yellow
$confirm = Read-Host "Are you sure? Type 'YES' to continue"
if ($confirm -ne "YES") {
    Write-Host "Restore cancelled." -ForegroundColor Gray
    exit 0
}

Write-Host "Restoring database from: $BackupFile" -ForegroundColor Cyan
Write-Host "Target database: $dbName" -ForegroundColor Gray
Write-Host "Host: $host" -ForegroundColor Gray

$env:MYSQL_PWD = $password
mysql -h $host -P $port -u $username $dbName < $BackupFile

if ($LASTEXITCODE -eq 0) {
    Write-Host "Restore completed successfully!" -ForegroundColor Green
} else {
    Write-Host "Restore failed!" -ForegroundColor Red
    exit 1
}

