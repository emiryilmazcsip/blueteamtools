$ErrorActionPreference = 'Continue'
Write-Host '### Processes and command lines'
Get-CimInstance Win32_Process | Select-Object ProcessId,ParentProcessId,Name,ExecutablePath,CommandLine | Format-Table -Wrap
Write-Host '### TCP connections'
Get-NetTCPConnection | Select-Object LocalAddress,LocalPort,RemoteAddress,RemotePort,State,OwningProcess | Format-Table -AutoSize
Write-Host '### Logon sessions'
query user 2>&1
