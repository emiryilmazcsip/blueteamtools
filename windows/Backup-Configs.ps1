param([Parameter(Mandatory=$true)][string]$Destination, [string[]]$Paths = @('C:\Windows\System32\drivers\etc'))
$ErrorActionPreference = 'Stop'
New-Item -ItemType Directory -Path $Destination -Force | Out-Null
$archive = Join-Path $Destination "backup-$env:COMPUTERNAME-$(Get-Date -Format 'yyyyMMddTHHmmss').zip"
Compress-Archive -Path $Paths -DestinationPath $archive -ErrorAction Stop
Get-FileHash -Algorithm SHA256 $archive | Format-List | Out-File "$archive.sha256.txt"
Write-Host "Created $archive"
