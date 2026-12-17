# Review scheduled tasks, auto-start services, startup commands, and Run keys.
$ErrorActionPreference = 'Continue'
# Scheduled tasks are a common route for code to restart.
Write-Host '### Scheduled tasks'
Get-ScheduledTask | Select-Object TaskPath,TaskName,State,Actions | Format-List
Write-Host '### Auto-start services'
Get-CimInstance Win32_Service | Where-Object StartMode -eq 'Auto' | Select-Object Name,State,PathName | Format-Table -Wrap
Write-Host '### Startup commands'
Get-CimInstance Win32_StartupCommand | Select-Object Name,Command,Location,User | Format-Table -Wrap
# Run and RunOnce registry keys launch programs at sign-in.
Write-Host '### Run keys'
foreach ($path in @('HKLM:\Software\Microsoft\Windows\CurrentVersion\Run','HKCU:\Software\Microsoft\Windows\CurrentVersion\Run','HKLM:\Software\Microsoft\Windows\CurrentVersion\RunOnce','HKCU:\Software\Microsoft\Windows\CurrentVersion\RunOnce')) {
    Get-ItemProperty -Path $path -ErrorAction SilentlyContinue | Format-List
}
