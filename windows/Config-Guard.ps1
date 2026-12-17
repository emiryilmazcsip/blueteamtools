# Snapshot file hashes or compare current files with a trusted manifest.
param([Parameter(Mandatory=$true)][ValidateSet('Snapshot','Verify')][string]$Mode,
      [Parameter(Mandatory=$true)][string]$Manifest,
      [string[]]$Paths = @('C:\Windows\System32\drivers\etc'))
$ErrorActionPreference = 'Stop'
# Create a baseline only from a confirmed clean state.
if ($Mode -eq 'Snapshot') {
    if (Test-Path $Manifest) { throw "Refusing to overwrite $Manifest" }
    $items = foreach ($path in $Paths) { Get-ChildItem -LiteralPath $path -File -Recurse -ErrorAction Stop }
    $items | ForEach-Object { [pscustomobject]@{Path=$_.FullName; SHA256=(Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash} } |
        Export-Csv -LiteralPath $Manifest -NoTypeInformation -Encoding UTF8
    Write-Host "Wrote $Manifest; store a trusted copy off host."
} else {
    # Verify files already listed in the manifest; inspect newly created files separately.
    Import-Csv -LiteralPath $Manifest | ForEach-Object {
        $actual = if (Test-Path -LiteralPath $_.Path) { (Get-FileHash -LiteralPath $_.Path -Algorithm SHA256).Hash } else { 'MISSING' }
        if ($actual -ne $_.SHA256) { [pscustomobject]@{Path=$_.Path; Expected=$_.SHA256; Actual=$actual} }
    }
}
