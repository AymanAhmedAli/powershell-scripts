#requires -Version 5.1
[CmdletBinding(SupportsShouldProcess)]
param()
$ErrorActionPreference = 'Stop'
$actual = @(& (Join-Path $PSScriptRoot 'Get-PilotReport.ps1'))
$expected = @(
    'North/Model-A/Ready/-'
    'North/Model-B/Blocked/Domain'
    'Central/Model-A/Blocked/Apps'
    'Central/Model-B/Ready/-'
    'South/Model-A/Incomplete/Windows'
    'South/Model-B/Untested/Boot'
)
if ($actual.Count -ne $expected.Count) { throw 'Unexpected matrix size' }
for ($i = 0; $i -lt $actual.Count; $i++) {
    $r = $actual[$i]
    $key = @($r.Site,$r.Model,$r.Status,$r.Review) -join '/'
    if ($key -ne $expected[$i]) { throw "Unexpected result $key" }
}
'Six matrix checks passed.'
