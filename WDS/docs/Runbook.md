# Deployment runbook

[Project overview](../README.md) · [Pilot data](../pilot.csv) · [Lab exercise](Case-study.md)

## Design decisions

Each fictional site has its service and image locations. A hardware family owns its WinPE driver checks. The same five acceptance stages apply across both dimensions. A change to one driver set can therefore be tested across simulated sites without changing what qualifies as a successful handover.

| Layer | Varies by | Evidence before advancing |
| --- | --- | --- |
| WDS host | Site | Service running, expected image release, local image metadata |
| PXE and custom WinPE | Site and model | Correct boot menu, storage and wired network visible |
| Windows | Image and driver set | First boot reaches the intended edition with required devices present |
| Domain | Site and identity | Computer account in intended OU, expected membership and healthy trust after restart |
| Applications | Package set | Installer outcome, version and launch check |
| Handover | Shared checklist | Policy result, update source, restart and user sign-in checked |

## 1. Establish a baseline

Use an isolated lab. Record an opaque run ID, OS build, image revision and driver revision privately. Retain the last known-good release. Keep media, unattended setup files, deployment credentials and raw logs outside this project.

Run on the lab server with permission to read service and file metadata.

~~~powershell
./Test-WdsHost.ps1 -BootWim 'D:\Lab\boot.wim' -InstallWim 'D:\Lab\install.wim'
~~~

Stop on Fail or Unknown. Check image integrity and boot menu registration separately. A server-side check cannot confirm client-side share access. Verify read access with the deployment identity and restrict write access to maintainers.

## 2. Pilot a single device

Select a disposable test device. Confirm the selected model and boot image. If WinPE cannot see the local drive, investigate storage drivers before troubleshooting Windows installation. If the deployment share is unavailable, separate network adapter visibility, address assignment, name resolution and file access.

After Windows deployment and restart, run from elevated Windows PowerShell on the client. Substitute lab values.

~~~powershell
./Get-EndpointReadiness.ps1 -ExpectedDomain 'lab.example' -RequiredFile 'C:\Program Files\Example\Example.exe'
~~~

File numbers follow input order. An omitted file list skips application evidence. Validate version and launch independently. Resolve Unknown and Skipped results before recording a pass. Verify the computer OU separately in the directory.

## 3. Review the release

Copy the example CSV outside the repository. Keep one current run per site and model, retaining older attempts in a private archive. Mark the first unsuccessful stage Fail or Pending and every later stage Pending. Omit untested combinations entirely.

~~~powershell
$options = @{
    Path = './pilot.csv'
    Sites = @('North','Central','South')
    Models = @('Model-A','Model-B')
}
./Get-PilotReport.ps1 @options | Format-Table
./Get-DeploymentSummary.ps1 @options
~~~

If the report throws, discard the run. Treat AllPairsReady as evidence about the supplied CSV only. Require independent review before any rollout. For a regression, pause expansion, preserve the failing run and retest the affected pair with the last known-good image in the lab. These tools never initiate deployment or rollback.
