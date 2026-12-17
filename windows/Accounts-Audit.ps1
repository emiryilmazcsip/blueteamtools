param([string]$ApprovedUsersFile)
$ErrorActionPreference = 'Continue'
$users = Get-LocalUser
$users | Select-Object Name,Enabled,LastLogon,PasswordRequired,PasswordExpires | Format-Table -AutoSize
Write-Host 'Local Administrators:'
Get-LocalGroupMember -Group Administrators | Format-Table -AutoSize
if ($ApprovedUsersFile) {
    $approved = @(Get-Content -Path $ApprovedUsersFile | Where-Object { $_ -and -not $_.StartsWith('#') })
    Write-Host 'Accounts absent from approved roster (investigate before changing):'
    $users | Where-Object { $approved -notcontains $_.Name } | Select-Object Name,Enabled | Format-Table -AutoSize
}
