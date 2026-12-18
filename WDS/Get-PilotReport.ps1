#requires -Version 5.1
[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$Path = (Join-Path $PSScriptRoot 'pilot.csv'),
    [string[]]$Sites = @('North', 'Central', 'South'),
    [string[]]$Models = @('Model-A', 'Model-B')
)
Set-StrictMode -Version Latest
foreach ($axis in @('Sites','Models')) {
    $values = @(Get-Variable -Name $axis -ValueOnly)
    if (!$values.Count -or @($values | Where-Object { [string]::IsNullOrWhiteSpace($_) }).Count -or
        @($values | Sort-Object -Unique).Count -ne $values.Count) {
        throw "Provide unique nonblank entries for $axis"
    }
}
$rows = @(Import-Csv -LiteralPath $Path -ErrorAction Stop)
$stages = 'Boot','Windows','Domain','Apps','Validation'
if (!$rows.Count) { throw 'Empty pilot file.' }
foreach ($field in (@('Site','Model','Run') + $stages)) {
    if ($field -notin $rows[0].PSObject.Properties.Name) { throw "Missing column $field" }
}
foreach ($row in $rows) {
    if ($row.Site -notin $Sites -or $row.Model -notin $Models -or
        [string]::IsNullOrWhiteSpace($row.Run)) { throw 'Unknown site, model or missing run ID.' }
}
foreach ($site in $Sites) {
    foreach ($model in $Models) {
        $matchesForPair = @($rows | Where-Object { $_.Site -eq $site -and $_.Model -eq $model })
        if ($matchesForPair.Count -gt 1) { throw "Select one run for $site / $model" }
        $status = 'Untested'
        $next = 'Boot'
        $run = '-'
        if ($matchesForPair.Count) {
            $item = $matchesForPair[0]
            $run = $item.Run
            $status = 'Ready'
            $next = '-'
            foreach ($stage in $stages) {
                $value = $item.$stage
                if ($value -notin 'Pass','Fail','Pending') { throw "Bad value at $run / $stage" }
                if ($status -ne 'Ready') {
                    if ($value -ne 'Pending') { throw "Out-of-order evidence at $run / $stage" }
                    continue
                }
                if ($value -ne 'Pass') {
                    $next = $stage
                    $status = if ($value -eq 'Fail') { 'Blocked' } else { 'Incomplete' }
                }
            }
        }
        [pscustomobject]@{Site=$site; Model=$model; Run=$run; Status=$status; Review=$next}
    }
}
