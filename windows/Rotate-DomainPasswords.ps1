# Rotate explicitly named AD users; no passwords change without -Apply.
param([Parameter(Mandatory=$true)][string[]]$Users, [switch]$Apply, [Parameter(Mandatory=$true)][string]$OutputCsv)
$ErrorActionPreference = 'Stop'
Import-Module ActiveDirectory -ErrorAction Stop
# Reject several common protected identities; review event-specific service accounts too.
$protected = @('krbtgt','Administrator','Guest','whiteteam')
foreach ($name in $Users) {
    if ($name -notmatch '^[A-Za-z0-9_.-]+$' -or $protected -contains $name) { throw "Refusing protected or invalid account: $name" }
    Get-ADUser -Identity $name | Out-Null
}
# Dry run and account existence checks precede every reset.
if (-not $Apply) { Write-Host "Dry run: would rotate $($Users -join ', ')"; exit 0 }
if (Test-Path $OutputCsv) { throw "Refusing to overwrite $OutputCsv" }
$parent = Split-Path -Parent $OutputCsv
if ($parent -and -not (Test-Path $parent -PathType Container)) { throw "Output directory missing: $parent" }
# Use a cryptographic random generator and save each new secret to a restricted CSV.
$rng = [Security.Cryptography.RandomNumberGenerator]::Create()
$count = 0
foreach ($name in $Users) {
    $bytes = New-Object byte[] 32
    $rng.GetBytes($bytes)
    $password = 'A1!a' + [Convert]::ToBase64String($bytes).TrimEnd('=').Replace('+','A').Replace('/','B')
    Set-ADAccountPassword -Identity $name -Reset -NewPassword (ConvertTo-SecureString $password -AsPlainText -Force)
    $row = [pscustomobject]@{Domain=$env:USERDOMAIN; Username=$name; Password=$password}
    if ($count -eq 0) {
        $row | Export-Csv -Path $OutputCsv -NoTypeInformation -Encoding UTF8
        $acl = Get-Acl $OutputCsv
        $acl.SetAccessRuleProtection($true,$false)
        $acl.SetAccessRule((New-Object Security.AccessControl.FileSystemAccessRule(([Security.Principal.WindowsIdentity]::GetCurrent().Name),'FullControl','Allow')))
        Set-Acl -Path $OutputCsv -AclObject $acl
    }
    else { $row | Export-Csv -Path $OutputCsv -NoTypeInformation -Encoding UTF8 -Append }
    $count++
}
$acl = Get-Acl $OutputCsv
$acl.SetAccessRuleProtection($true,$false)
$acl.SetAccessRule((New-Object Security.AccessControl.FileSystemAccessRule(([Security.Principal.WindowsIdentity]::GetCurrent().Name),'FullControl','Allow')))
Set-Acl -Path $OutputCsv -AclObject $acl
Write-Host "Rotated $count domain accounts. Import $OutputCsv to a vault and remove it from this host."
