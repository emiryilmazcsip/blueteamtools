param([Parameter(Mandatory=$true)][string[]]$Services, [Parameter(Mandatory=$true)][int[]]$TcpPorts)
$ErrorActionPreference = 'Continue'
foreach ($name in $Services) {
    $service = Get-Service -Name $name -ErrorAction SilentlyContinue
    [pscustomobject]@{Type='Service'; Name=$name; Status=$(if ($service) { $service.Status } else { 'Missing' })}
}
foreach ($port in $TcpPorts) {
    $client = New-Object Net.Sockets.TcpClient
    try {
        $pending = $client.BeginConnect('127.0.0.1',$port,$null,$null)
        $open = $pending.AsyncWaitHandle.WaitOne(2000)
        if ($open) { $client.EndConnect($pending) }
        [pscustomobject]@{Type='Local TCP'; Name=$port; Status=$(if ($open) { 'Open' } else { 'Closed' })}
    } catch { [pscustomobject]@{Type='Local TCP'; Name=$port; Status='Closed'} }
    finally { $client.Close() }
}
