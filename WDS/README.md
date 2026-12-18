![Ayman Ahmed — Multi-site Windows deployment across three sites and two laptop families](assets/overview.jpg)

# Multi-site Windows deployment with WDS

**Ayman Ahmed · Windows Server · PowerShell · Active Directory**

How do you decide which laptops are ready for handover when three branches use two hardware families? A successful network boot answers only the first question. This lab models the remaining checks and highlights missing pilot coverage.

[Run the lab](docs/Runbook.md) · [Investigate a failed domain join](docs/Case-study.md) · [Inspect sample runs](pilot.csv)

## What the pilot revealed

**6 expected pairs · 5 recorded runs · 2 ready for handover**  
Synthetic example. Two pairs failed, one is incomplete and one has no evidence.

| Tool | Runs on | Answers |
| --- | --- | --- |
| [Test-WdsHost](Test-WdsHost.ps1) | Windows lab server | Is WDS running and are both WIM files present and nonempty? |
| [Get-EndpointReadiness](Get-EndpointReadiness.ps1) | Windows workstation | Does domain membership match, is trust healthy and are selected files present? |
| [Get-PilotReport](Get-PilotReport.ps1) | Offline | Which site and model need attention, and where did progress stop? |
| [Get-DeploymentSummary](Get-DeploymentSummary.ps1) | Offline | Does every expected pair have a complete passing run? |

## Deployment design

I worked on a Windows Server 2022 lab and Windows Server 2025 deployments across three branches. The design uses custom WinPE images, Windows installation media, domain integration and application provisioning. This independent public edition covers **host checks, endpoint verification and pilot reporting**. All sample results are synthetic. No production files or OS media are included.

```mermaid
flowchart TD
  A[Select site and model] --> B[PXE and custom WinPE]
  B --> C[Apply Windows and verify first boot]
  C --> D{Domain join verified?}
  D -->|No| E[Review DNS, routes and join log]
  D -->|Yes| F[Install applications]
  F --> G{Required apps present?}
  G -->|No| H[Check execution identity and installer logs]
  G -->|Yes| I[Verify handover checklist]
```

## Try the offline example

From this folder in PowerShell 5.1 or later, run the following commands. No domain, server or administrator rights are needed for the CSV example.

```powershell
./Get-PilotReport.ps1 | Format-Table
./Get-DeploymentSummary.ps1
./Test-PilotReport.ps1
./tests/Test-EdgeCases.ps1
```

Expected results for [pilot.csv](pilot.csv)

| Site | Dell | Lenovo |
| --- | --- | --- |
| North | Ready | Blocked at domain join |
| Central | Blocked at apps | Ready |
| South | Incomplete at Windows | Untested |

Five recorded runs produce six rows. An omitted pair remains visible. Use one run per pair and mark every stage after the first failure or pending step as Pending. Duplicate pairs and contradictory evidence raise errors. Discard partial output if an error occurs.

## Run the optional host checks

On a Windows lab server, replace both paths with your own local WIM paths.

```powershell
./Test-WdsHost.ps1 -BootWim 'D:\Lab\boot.wim' -InstallWim 'D:\Lab\install.wim'
```

This read-only check inspects service state and file metadata. Unknown requires investigation. A pass still needs a real PXE boot, WIM integrity checks, client access verification and a hardware pilot.

## How to investigate a blocked pilot

| Last successful step | Evidence to collect before retrying |
| --- | --- |
| WinPE | Record storage visibility, image selection and setup logs. |
| Windows | Compare active adapters, DNS and routes with the timestamp in NetSetup.log. |
| Domain | Identify the installer account, package access and exit code. |
| Apps | Verify domain trust, policy results and application launch after reboot. |

In one join incident the retry succeeded with Wi-Fi disabled and Ethernet connected. That observation narrowed the investigation. Establishing a cause would require comparing both network states.

**Validation status** · The fixture was independently checked against its six expected outcomes. PowerShell execution and a live WDS pilot of these public scripts are pending. The scripts do not partition disks, apply images or change domain membership.

[Microsoft domain join troubleshooting](https://learn.microsoft.com/en-us/troubleshoot/windows-server/active-directory/domain-join-networking-errors)
