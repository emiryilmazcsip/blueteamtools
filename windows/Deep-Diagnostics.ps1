# Review routing, listeners, stopped automatic services, and recent system errors.
$ErrorActionPreference = 'Continue'
Write-Host '### Network configuration'
Get-NetIPConfiguration | Format-List
Get-NetRoute -AddressFamily IPv4 | Select-Object DestinationPrefix,NextHop,InterfaceAlias,RouteMetric | Format-Table -AutoSize
# A listening port only proves local availability.
Write-Host '### Listening TCP ports'
Get-NetTCPConnection -State Listen | Select-Object LocalAddress,LocalPort,OwningProcess | Format-Table -AutoSize
Write-Host '### Automatic services not running'
Get-CimInstance Win32_Service | Where-Object { $_.StartMode -eq 'Auto' -and $_.State -ne 'Running' } | Select-Object Name,State,PathName | Format-Table -Wrap
# Recent system errors can explain outages after a change.
Write-Host '### Recent errors'
Get-WinEvent -FilterHashtable @{LogName='System';Level=2;StartTime=(Get-Date).AddHours(-1)} -MaxEvents 50 | Select-Object TimeCreated,Id,ProviderName,Message | Format-List
