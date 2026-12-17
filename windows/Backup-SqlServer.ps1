# Back up one SQL Server database through integrated authentication.
param([Parameter(Mandatory=$true)][string]$Database,
      [Parameter(Mandatory=$true)][string]$Destination,
      [string]$Server = 'localhost')
$ErrorActionPreference = 'Stop'
if ($Database -notmatch '^[A-Za-z0-9_-]+$') { throw 'Invalid database name' }
if (-not (Get-Command sqlcmd -ErrorAction SilentlyContinue)) { throw 'sqlcmd is required' }
New-Item -ItemType Directory -Path $Destination -Force | Out-Null
$file = Join-Path (Resolve-Path $Destination) "$Database-$(Get-Date -Format 'yyyyMMddTHHmmss').bak"
$escaped = $file.Replace("'", "''")
# COPY_ONLY avoids disrupting a normal backup chain; VERIFYONLY is not a full restore test.
$query = "BACKUP DATABASE [$Database] TO DISK = N'$escaped' WITH COPY_ONLY, CHECKSUM; RESTORE VERIFYONLY FROM DISK = N'$escaped' WITH CHECKSUM;"
& sqlcmd -S $Server -E -b -Q $query
if ($LASTEXITCODE -ne 0) { throw "sqlcmd failed with exit code $LASTEXITCODE" }
# Record a checksum before transferring the backup to isolated storage.
Get-FileHash -Algorithm SHA256 -Path $file | Format-List | Out-File "$file.sha256.txt"
Write-Host "Created and verified $file. Copy off host and test restore on an isolated instance."
