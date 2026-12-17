# Create a ZIP of selected files and a checksum for off-host backup.
param([Parameter(Mandatory=$true)][string]$Destination, [string[]]$Paths = @('C:\Windows\System32\drivers\etc'))
$ErrorActionPreference = 'Stop'
New-Item -ItemType Directory -Path $Destination -Force | Out-Null
# Use a timestamped archive name so previous backups remain available.
$archive = Join-Path $Destination "backup-$env:COMPUTERNAME-$(Get-Date -Format 'yyyyMMddTHHmmss').zip"
Compress-Archive -Path $Paths -DestinationPath $archive -ErrorAction Stop
# The checksum detects copy errors; this does not make an application-consistent DB backup.
Get-FileHash -Algorithm SHA256 $archive | Format-List | Out-File "$archive.sha256.txt"
Write-Host "Created $archive"
