#requires -Version 5.1
# Run locally on a lab WDS server with permission to read the service and files.
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$BootWim,
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$InstallWim
)
Set-StrictMode -Version Latest
function Get-CheckResult {
    param([string]$Name, [scriptblock]$Probe)
    try {
        $ok = & $Probe
        $state = if ($ok) { 'Pass' } else { 'Fail' }
        $reason = if ($ok) { '-' } else { 'Review prerequisite' }
    } catch {
        $state = 'Unknown'
        $reason = $_.Exception.GetType().Name
    }
    [pscustomobject]@{Check=$Name; Result=$state; Detail=$reason}
}
Get-CheckResult 'WDSServer running' {
    (Get-Service -Name WDSServer -ErrorAction Stop).Status -eq 'Running'
}
foreach ($entry in @(@{Name='Boot';Path=$BootWim},@{Name='Install';Path=$InstallWim})) {
    Get-CheckResult "$($entry.Name) WIM metadata" {
        $file = Get-Item -LiteralPath $entry.Path -ErrorAction Stop
        !$file.PSIsContainer -and $file.Extension -eq '.wim' -and $file.Length -gt 0
    }
}
