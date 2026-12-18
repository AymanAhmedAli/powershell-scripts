#requires -Version 5.1
<#
.SYNOPSIS
Collect read-only checks on a Windows client after deployment and reboot.
.DESCRIPTION
Use an elevated Windows PowerShell session on a workstation. Supply the expected
domain and optional absolute local file paths. Output omits host and domain names.
A file check cannot establish application health or version.
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)]
    [ValidateNotNullOrEmpty()]
    [string]$ExpectedDomain,
    [string[]]$RequiredFile = @()
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
function New-Result {
    param([string]$Check, [string]$Result, [string]$Review)
    [pscustomobject]@{ Check = $Check; Result = $Result; Review = $Review }
}
$pc = Get-CimInstance -ClassName Win32_ComputerSystem
if ($pc.DomainRole -notin 0,1) { throw 'Run on a client workstation only.' }

$joined = $pc.PartOfDomain -and ($pc.Domain -eq $ExpectedDomain.Trim())
if ($joined) {
    New-Result 'Expected domain' 'Pass' '-'
    try {
        if (Test-ComputerSecureChannel -ErrorAction Stop) {
            New-Result 'Secure channel' 'Pass' '-'
        } else {
            New-Result 'Secure channel' 'Fail' 'Review DC connectivity and trust'
        }
    } catch {
        New-Result 'Secure channel' 'Unknown' 'Check permissions and DC reachability'
    }
} else {
    New-Result 'Expected domain' 'Fail' 'Review join evidence after reboot'
    New-Result 'Secure channel' 'Skipped' 'Resolve membership first'
}

$index = 0
foreach ($file in $RequiredFile) {
    $index++
    $label = "File $index"
    if ($file -notmatch '^[A-Za-z]:\\') { throw 'Supply absolute local Windows paths.' }
    try {
        if (Test-Path -LiteralPath $file -PathType Leaf -ErrorAction Stop) {
            New-Result $label 'Pass' '-'
        } else {
            New-Result $label 'Fail' 'Review package installation'
        }
    } catch {
        New-Result $label 'Unknown' 'Check file access'
    }
}
