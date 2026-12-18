#requires -Version 5.1
[CmdletBinding(SupportsShouldProcess)]
param()
$ErrorActionPreference = 'Stop'
$actual = @(& (Join-Path $PSScriptRoot 'Get-PilotReport.ps1'))
$expected = @(
    'North/Dell/Ready/-'
    'North/Lenovo/Blocked/Domain'
    'Central/Dell/Blocked/Apps'
    'Central/Lenovo/Ready/-'
    'South/Dell/Incomplete/Windows'
    'South/Lenovo/Untested/Boot'
)
if ($actual.Count -ne $expected.Count) { throw 'Unexpected matrix size' }
for ($i = 0; $i -lt $actual.Count; $i++) {
    $r = $actual[$i]
    $key = @($r.Site,$r.Model,$r.Status,$r.Review) -join '/'
    if ($key -ne $expected[$i]) { throw "Unexpected result $key" }
}
'Six matrix checks passed.'
