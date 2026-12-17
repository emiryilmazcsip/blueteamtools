$ErrorActionPreference = 'Continue'
Get-NetFirewallProfile | Select-Object Name,Enabled,DefaultInboundAction,DefaultOutboundAction | Format-Table -AutoSize
Get-NetFirewallRule -Enabled True | ForEach-Object {
    $rule = $_
    $port = $rule | Get-NetFirewallPortFilter
    $address = $rule | Get-NetFirewallAddressFilter
    [pscustomobject]@{Name=$rule.DisplayName; Direction=$rule.Direction; Action=$rule.Action; Protocol=$port.Protocol; LocalPort=($port.LocalPort -join ','); RemoteAddress=($address.RemoteAddress -join ',')}
} | Format-Table -Wrap
