$ErrorActionPreference = 'Continue'
Write-Host '### Local accounts'
Get-LocalUser | Select-Object Name,Enabled,LastLogon,PasswordRequired | Format-Table -AutoSize
Write-Host '### Active sessions'
query user 2>&1
Write-Host '### Service identities (no passwords)'
Get-CimInstance Win32_Service | Select-Object Name,State,StartName | Format-Table -AutoSize
Write-Host '### Scheduled task principals'
Get-ScheduledTask | Select-Object TaskName,TaskPath,@{N='UserId';E={$_.Principal.UserId}} | Format-Table -AutoSize
Write-Host '### Machine certificate metadata'
Get-ChildItem Cert:\LocalMachine\My | Select-Object Subject,Thumbprint,NotAfter,HasPrivateKey | Format-Table -AutoSize
Write-Host '### Local administrators'
Get-LocalGroupMember Administrators | Format-Table -AutoSize
