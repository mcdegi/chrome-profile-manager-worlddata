# Both backup publishers use the same last successful capture and the Windows
# Server reservation. A failed job is not a new capture.
function Get-ReserveDecision($Manifest, $Attempt, [long]$Now, [int]$ThresholdHours = 2) {
    if ($ThresholdHours -notin @(2,3) -or $Manifest.World -cne 'de258' -or $Manifest.Schema -ne 1) {
        throw 'Invalid backup configuration or world.'
    }
    $captured = [long]$Manifest.CapturedUtc
    if ($captured -le 0 -or $captured -gt $Now + 300 -or
        $Manifest.Tag -cne [DateTimeOffset]::FromUnixTimeSeconds($captured).UtcDateTime.ToString("'de258-'yyyyMMdd'T'HHmmss'Z'",[Globalization.CultureInfo]::InvariantCulture)) {
        throw 'Invalid capture time.'
    }
    $start = [long]$Attempt.AttemptedUtc
    $until = [long]$Attempt.ReservedUntilUtc
    $completed = [long]$Attempt.CompletedUtc
    if ($start -le 0 -or $until -lt $start -or ($null -ne $Attempt.CompletedUtc -and $completed -lt $start)) {
        throw 'Invalid shared reservation.'
    }
    if ($Now - $captured -le 3600 * $ThresholdHours) { return 'fresh' }
    $last = if ($null -ne $Attempt.CompletedUtc) { $completed } else { $until }
    if ($Now - $last -lt 3600) { return 'reserved' }
    return 'due'
}
