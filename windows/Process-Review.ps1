# Correlate process parent IDs, command lines, sockets, and sessions.
$ErrorActionPreference = 'Continue'
Write-Host '### Processes and command lines'
# Parent IDs and command lines help trace an unexpected executable.
Get-CimInstance Win32_Process | Select-Object ProcessId,ParentProcessId,Name,ExecutablePath,CommandLine | Format-Table -Wrap
Write-Host '### TCP connections'
# OwningProcess maps a TCP connection back to a process ID.
Get-NetTCPConnection | Select-Object LocalAddress,LocalPort,RemoteAddress,RemotePort,State,OwningProcess | Format-Table -AutoSize
Write-Host '### Logon sessions'
query user 2>&1
