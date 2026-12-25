$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'reserve.ps1')
$now = 1800000000
function Test-Reserve([int]$Age, [int]$Hours, $Finished, [string]$Expected) {
    $time = $now - $Age
    $feed = @{World='de258';Schema=1;CapturedUtc=$time;Tag=[DateTimeOffset]::FromUnixTimeSeconds($time).UtcDateTime.ToString("'de258-'yyyyMMdd'T'HHmmss'Z'")}
    $last = @{AttemptedUtc=$now-4200;ReservedUntilUtc=$now-3600;CompletedUtc=$Finished}
    $result = Get-ReserveDecision $feed $last $now $Hours
    if ($result -cne $Expected) { throw "At $Age seconds expected $Expected, got $result." }
}
Test-Reserve 0 2 ($now-4000) fresh
Test-Reserve 7200 2 ($now-4000) fresh
Test-Reserve 7201 2 ($now-4000) due
Test-Reserve 10800 3 ($now-4000) fresh
Test-Reserve 10801 3 ($now-4000) due
Test-Reserve 12000 2 ($now-3599) reserved
Test-Reserve 12000 3 ($now-3599) reserved
Test-Reserve 12000 2 ($now-3600) due
Test-Reserve 12000 2 $null due
$manifest = @{World='de258';Schema=1;CapturedUtc=1799988000;Tag='unused'}
$manifest.Tag = [DateTimeOffset]::FromUnixTimeSeconds($manifest.CapturedUtc).UtcDateTime.ToString("'de258-'yyyyMMdd'T'HHmmss'Z'")
$active = @{AttemptedUtc=$now-600;ReservedUntilUtc=$now+1;CompletedUtc=$null}
if ((Get-ReserveDecision $manifest $active $now) -ne 'reserved') { throw 'Concurrent access allowed.' }
foreach ($fault in 'start','until','completed','tag','world') {
    $feed=$manifest.Clone()
    $claim=$active.Clone()
    switch ($fault) {
        start { $claim.AttemptedUtc=0 }
        until { $claim.ReservedUntilUtc=$now-3000 }
        completed { $claim.CompletedUtc=$now-4000 }
        tag { $feed.Tag='invalid' }
        world { $feed.World='de256' }
    }
    $rejected=$false
    try { $null=Get-ReserveDecision $feed $claim $now }
    catch { $rejected=$true }
    if (!$rejected) { throw "Unexpected acceptance of $fault." }
}
Write-Host 'PASS: 15 synthetic reserve checks'
