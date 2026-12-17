# Rotate explicitly named local users; no passwords change without -Apply.
param(
    [Parameter(Mandatory=$true)][string[]]$Users,
    [switch]$Apply,
    [string]$OutputCsv = ".\rotated-$env:COMPUTERNAME-$(Get-Date -Format 'yyyyMMddTHHmmss').csv"
)
$ErrorActionPreference = 'Stop'
foreach ($name in $Users) {
    if ($name -notmatch '^[A-Za-z0-9_.-]+$') { throw "Invalid local username: $name" }
    Get-LocalUser -Name $name | Out-Null
}
# Dry run and user existence checks precede every change.
if (-not $Apply) { Write-Host "Dry run: would rotate $($Users -join ', ')"; exit 0 }
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { throw 'Run elevated' }
if (Test-Path $OutputCsv) { throw "Refusing to overwrite $OutputCsv" }
$parent = Split-Path -Parent $OutputCsv
if ($parent -and -not (Test-Path $parent -PathType Container)) { throw "Output directory missing: $parent" }
# Generate random passwords and record each one for handoff to an encrypted vault.
$rng = [Security.Cryptography.RandomNumberGenerator]::Create()
$count = 0
foreach ($name in $Users) {
    $bytes = New-Object byte[] 32
    $rng.GetBytes($bytes)
    $password = 'A1!a' + [Convert]::ToBase64String($bytes).TrimEnd('=').Replace('+','A').Replace('/','B')
    Set-LocalUser -Name $name -Password (ConvertTo-SecureString $password -AsPlainText -Force)
    $row = [pscustomobject]@{ Hostname=$env:COMPUTERNAME; Username=$name; Password=$password }
    if ($count -eq 0) {
        $row | Export-Csv -Path $OutputCsv -NoTypeInformation -Encoding UTF8
        # Restrict the temporary credential CSV to the current operator.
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
$rule = New-Object Security.AccessControl.FileSystemAccessRule(([Security.Principal.WindowsIdentity]::GetCurrent().Name),'FullControl','Allow')
$acl.SetAccessRule($rule)
Set-Acl -Path $OutputCsv -AclObject $acl
Write-Host "Rotated $count account(s). Store $OutputCsv in an encrypted vault and delete the CSV."
