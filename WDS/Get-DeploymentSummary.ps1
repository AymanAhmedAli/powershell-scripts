#requires -Version 5.1
[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$Path = (Join-Path $PSScriptRoot 'pilot.csv'),
    [string[]]$Sites = @('North','Central','South'),
    [string[]]$Models = @('Model-A','Model-B')
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$report = @(& (Join-Path $PSScriptRoot 'Get-PilotReport.ps1') -Path $Path -Sites $Sites -Models $Models)
$total = $report.Count
$ready = @($report | Where-Object Status -eq 'Ready').Count
$missing = @($report | Where-Object Status -eq 'Untested').Count
[pscustomobject]@{
    Expected = $total
    Recorded = $total - $missing
    Ready = $ready
    Blocked = @($report | Where-Object Status -eq 'Blocked').Count
    Incomplete = @($report | Where-Object Status -eq 'Incomplete').Count
    Untested = $missing
    AllPairsReady = ($total -gt 0 -and $ready -eq $total)
}
