@echo off
if "%~1"=="" (
    echo Usage: restore_db.bat backup_file.sql
    echo Example: restore_db.bat storage\backups\backup_new_woodstre_2025-01-20_15-30-45.sql
    exit /b 1
)
powershell -ExecutionPolicy Bypass -File "%~dp0restore_db.ps1" -BackupFile "%~1"

