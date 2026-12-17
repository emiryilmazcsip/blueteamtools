# Plan and optionally apply reviewed inbound TCP firewall rules.
param([Parameter(Mandatory=$true)][int[]]$AllowTcpPorts, [switch]$Apply)
$ErrorActionPreference = 'Stop'
foreach ($port in $AllowTcpPorts) { if ($port -lt 1 -or $port -gt 65535) { throw "Invalid port: $port" } }
Write-Host "Plan: enable firewall; block default inbound; allow TCP ports $($AllowTcpPorts -join ', ')"
# The plan is a dry run until -Apply is supplied.
if (-not $Apply) { exit 0 }
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { throw 'Run elevated' }
# Enable the firewall and block default inbound only after confirming required ports.
Set-NetFirewallProfile -Profile Domain,Private,Public -Enabled True -DefaultInboundAction Block
foreach ($port in $AllowTcpPorts) {
    $name = "CTF Blue allow TCP $port"
    if (-not (Get-NetFirewallRule -DisplayName $name -ErrorAction SilentlyContinue)) {
        New-NetFirewallRule -DisplayName $name -Direction Inbound -Action Allow -Protocol TCP -LocalPort $port -Profile Any | Out-Null
    }
}
Get-NetFirewallProfile | Select-Object Name,Enabled,DefaultInboundAction
