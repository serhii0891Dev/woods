$env:Path += ";C:\Program Files\MySQL\MySQL Server 8.0\bin"
$env:Path += ";C:\Program Files\MariaDB 10.11\bin"
$env:Path += ";C:\xampp\mysql\bin"
$env:Path += ";C:\wamp64\bin\mysql\mysql8.0.37\bin"

$backupDir = "storage\backups"
if (-not (Test-Path $backupDir)) {
    New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
}

$timestamp = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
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

$backupFile = "$backupDir\backup_$dbName`_$timestamp.sql"

Write-Host "Backing up database: $dbName" -ForegroundColor Cyan
Write-Host "Host: $host" -ForegroundColor Gray
Write-Host "Backup file: $backupFile" -ForegroundColor Gray

$env:MYSQL_PWD = $password
mysqldump -h $host -P $port -u $username --single-transaction --routines --triggers $dbName > $backupFile

if ($LASTEXITCODE -eq 0) {
    $fileSize = (Get-Item $backupFile).Length / 1MB
    Write-Host "Backup completed successfully!" -ForegroundColor Green
    Write-Host "File: $backupFile ($([math]::Round($fileSize, 2)) MB)" -ForegroundColor Green
    
    Get-ChildItem $backupDir -Filter "backup_*.sql" | Sort-Object LastWriteTime -Descending | Select-Object -Skip 10 | Remove-Item -Force
    Write-Host "Old backups cleaned (kept last 10)" -ForegroundColor Gray
} else {
    Write-Host "Backup failed!" -ForegroundColor Red
    exit 1
}

