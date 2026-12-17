# Write separate host evidence reports without making defensive changes.
param([string]$OutputDirectory = ".\triage-$env:COMPUTERNAME-$(Get-Date -Format 'yyyyMMddTHHmmss')")
$ErrorActionPreference = 'Continue'
New-Item -ItemType Directory -Path $OutputDirectory -Force | Out-Null
# Capture one report at a time; an individual failure does not halt the rest.
function Save-Report($Name, [scriptblock]$Command) {
    try { & $Command | Out-File -FilePath (Join-Path $OutputDirectory "$Name.txt") -Encoding utf8 -Width 300 }
    catch { $_ | Out-File -FilePath (Join-Path $OutputDirectory "$Name-error.txt") -Encoding utf8 }
}
Save-Report 'identity' { whoami /all }
Save-Report 'local-users' { Get-LocalUser | Format-List * }
Save-Report 'administrators' { Get-LocalGroupMember Administrators | Format-Table -AutoSize }
# Process and socket snapshots help correlate suspicious activity.
Save-Report 'processes' { Get-CimInstance Win32_Process | Select-Object ProcessId,ParentProcessId,Name,CommandLine | Format-Table -Wrap }
Save-Report 'connections' { Get-NetTCPConnection | Sort-Object State,LocalPort | Format-Table -AutoSize }
Save-Report 'services' { Get-CimInstance Win32_Service | Select-Object Name,State,StartMode,PathName | Format-Table -Wrap }
Save-Report 'tasks' { Get-ScheduledTask | Select-Object TaskName,TaskPath,State,Actions | Format-List }
Save-Report 'startup' { Get-CimInstance Win32_StartupCommand | Format-List * }
Save-Report 'firewall' { Get-NetFirewallProfile | Format-List *; Get-NetFirewallRule -Enabled True | Select-Object DisplayName,Direction,Action,Profile | Format-Table -AutoSize }
# Recent authentication and system events establish a short incident timeline.
Save-Report 'recent-security' { Get-WinEvent -FilterHashtable @{LogName='Security';StartTime=(Get-Date).AddHours(-2)} -MaxEvents 300 | Select-Object TimeCreated,Id,ProviderName,Message | Format-List }
Save-Report 'recent-system' { Get-WinEvent -FilterHashtable @{LogName='System';StartTime=(Get-Date).AddHours(-2)} -MaxEvents 300 | Select-Object TimeCreated,Id,ProviderName,Message | Format-List }
Write-Host "Saved triage to $OutputDirectory"
