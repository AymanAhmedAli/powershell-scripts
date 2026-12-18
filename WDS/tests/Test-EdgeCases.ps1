#requires -Version 5.1
[CmdletBinding(SupportsShouldProcess)]
param()
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$report = Join-Path $root 'Get-PilotReport.ps1'
$summary = & (Join-Path $root 'Get-DeploymentSummary.ps1')
if ($summary.Expected -ne 6 -or $summary.Recorded -ne 5 -or $summary.Ready -ne 2 -or
    $summary.Blocked -ne 2 -or $summary.Incomplete -ne 1 -or
    $summary.Untested -ne 1 -or $summary.AllPairsReady) { throw 'Unexpected sample totals' }
$fixture = Get-Content -LiteralPath (Join-Path $root 'pilot.csv')
function Assert-Rejected {
    param([string[]]$Lines, [string]$Expected)
    $file = [IO.Path]::GetTempFileName()
    try {
        [IO.File]::WriteAllLines($file, $Lines)
        try { $null = & $report -Path $file }
        catch {
            if ($_.Exception.Message -like "*$Expected*") { return }
            throw
        }
        throw "Input should have failed with $Expected"
    } finally {
        [IO.File]::Delete($file)
    }
}
Assert-Rejected -Lines @($fixture[0],$fixture[1],$fixture[1]) -Expected 'Select one run'
Assert-Rejected -Lines @($fixture[0],'North,Model-A,01,Fail,Pass,Pending,Pending,Pending') -Expected 'Out-of-order'
Assert-Rejected -Lines @($fixture[0],'North,Model-A,01,Oops,Pass,Pass,Pass,Pass') -Expected 'Bad value'
Assert-Rejected -Lines @($fixture[0],'East,Model-A,01,Pass,Pass,Pass,Pass,Pass') -Expected 'Unknown site'
'Summary and four rejection cases passed.'
