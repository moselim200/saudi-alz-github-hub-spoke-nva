## Where to run the commands

Execution location: Run the full Terraform installation block in the same PowerShell 7 session. The first-installation block can run from any folder because it uses %LOCALAPPDATA% and the temporary directory, not the package path. If opening a new terminal, restore $tf with: $tf = Join-Path $env:LOCALAPPDATA 'Programs\Terraform\1.14.9\terraform.exe'. Before running .\Start-CustomerBootstrap.ps1, change to the extracted package root containing that script (not config, docs or output), and pass the verified executable through -TerraformPath.

## GitHub platform prerequisites

Before bootstrap, complete [GitHub prerequisites](docs/GITHUB-PREREQUISITES.md), including platform access, two PATs, self-hosted execution, federation and approval controls. This supplements the existing Git/tool instructions; it does not replace them. Published in place on this repository's main branch on 13 December 2026.

## Download and choose regions

Use **Code → Download ZIP** on this repository, extract the archive, and work from its extracted root. The ZIP is the complete package; no release, alternate repository or additional package download is required.

Choose `bootstrap_location` in `config\inputs.yaml` and independently choose `management_group_settings.location` in `config\platform-landing-zone.tfvars`. UAE North is the editable default, not a restriction. Workload resources remain in Saudi Arabia East. Read [region selection](docs/REGION-SELECTION.md) and the included Word guide before deployment. Confirm regional service availability, quota and customer approvals; offline checks are not a deployment guarantee.

This **6 December 2026 update** preserves the existing repository URL and Download ZIP path. It changes launcher/validation region restrictions and documentation, not the deployment module sources or default runtime inputs. Do not move an existing bootstrap backend or state by simply changing regions.

> **Region-portability revision:** Bootstrap and policy identity regions are now
> independent customer inputs. UAE North is only the retained default.
> Read [region selection and existing-state cautions](docs/REGION-SELECTION.md)
> before the historical instructions below. No automatic migration or live region validation is implied.

# GitHub hub-spoke NVA-ready

GitHub hub-spoke NVA-ready: **Customer-reported verified** as of 22 November 2026.

GitHub verification is reported by the package owner. No independent run evidence or NVA traffic/security certification accompanies this publication. Azure DevOps scenarios are not represented as end-to-end verified. No production-readiness or failure-free guarantee.

Historical preparation/test statements in earlier guide sections are superseded by this publication status. No deployment source or input values changed for publication; only documentation/manifests/hashes changed. Inactive tfvars-only scenario candidates were omitted to avoid confusing them with verified active packages.

Read [exact changed files](docs/FILE-CHANGES.md), [current status](docs/PUBLICATION-STATUS.md) and the included Word customer guide. Use the ordinary output folder; do not restart or delete existing state to apply this documentation update.

## Download only this scenario

Select **Code → Download ZIP** on this repository, extract the ZIP to a new folder, and run from the folder containing `Start-CustomerBootstrap.ps1`. This repository contains one scenario at its root; there is no extra `scenarios` directory to select.

The Word guide is in `docs`; exact changes and generated file paths are in [docs/FILE-CHANGES.md](docs/FILE-CHANGES.md). Fill customer inputs locally, never commit PATs/state, and keep existing deployment state when retrying.

The combined [scenario catalogue](https://github.com/moselim200/saudi-alz-scenario-packages) remains available with all four scenarios and release downloads. Original third-party licenses/notices are preserved; the top-level license applies to repository-authored adaptations.

## Existing customer instructions

# Saudi hub-spoke NVA-ready customer test package

**Word instructions:** open `docs\CUSTOMER-GUIDE-HUB-SPOKE-NVA-READY.docx`.
It contains the customer setup steps, commands and review checklist; reading
Markdown is not required. Package revision 3 retains the revision 2 launcher fix.

This is a **prewired, source-only hub-and-spoke package** for Saudi Arabia East,
prepared on 18 November 2026. The hub-spoke module, Saudi-compatible Private DNS
call, custom policy library, bootstrap workflow fixes and launcher are already
connected. **Do not assemble overlays or switch topology yourself.**

Use this package in a fresh folder with a separately approved deployment/state
boundary. It is not a migration or an update to an existing vWAN deployment.
The existing vWAN template and customer test folder were not changed.

**NVA-ready means networking only.** The hub VNet, appliance subnet, Bastion,
private zones/links and generated route tables are in scope. No NVA appliance,
license, HA endpoint, workload spokes or functioning inspection path is supplied.
Do not associate workload routes with the sample next hop until a real
vendor-supported appliance/HA endpoint and return/egress routing are ready.

**This is not a production-ready security baseline.** Central monitoring,
Azure Firewall, Resolver, DDoS and gateways remain disabled. Policy identities
and the entire private-runner bootstrap remain in UAE North. Customer security,
compliance, residency and network owners must approve those inherited choices.
Saudi-only processing or another security baseline needs a separate design.

## What you edit

You normally edit **two files**, not the module code:

| File | Customer edits |
| --- | --- |
| `config\inputs.yaml` | Required parent/subscription/GitHub/naming inputs and approval controls. Review the sample bootstrap IP ranges. Keep PAT placeholders; enter tokens through the documented environment variables. |
| `config\platform-landing-zone.tfvars` | Review hub/NVA/Bastion IPAM, the actual future NVA next hop, DNS namespace, names and tags. Existing example names can remain if approved and collision-free. Keep the Saudi exceptions unless separately redesigned. |

The topology is already selected. There is no scenario-file replacement step.
You do not need to fill every optional AVM parameter or download Terraform
modules manually. Optional management-group display-name branding is in
`config\lib`; renaming management-group IDs needs coordinated changes and is
not a routine customer edit.

## Defaults and compatibility

The package uses the pinned **v17.7.0** starter and **0.17.2** hub-spoke module.
Unused disabled-monitoring settings/names were removed so their starter defaults
apply. Module defaults are retained unless a topology choice, customer allocation
or documented Saudi compatibility exception requires an explicit value.

The only source change to the vendored hub-spoke module is its Private DNS
source redirect to the existing patched **0.23.2** module. The root overlay
selects that local hub-spoke copy. Other upstream child-module/dependency pins
are unchanged. See [change summary](docs/CHANGE-SUMMARY.md) and
[third-party notices](docs/THIRD-PARTY-NOTICES.md).

## What the folders do

```text
config\
  inputs.yaml                         Customer Azure/GitHub/bootstrap parameters
  platform-landing-zone.tfvars         Active hub-spoke NVA-ready parameters
  lib\                                Custom architecture and policy exclusions
overlays\
  main.connectivity.hub.and.spoke.virtual.network.tf
                                      Root wiring to the local hub-spoke module
  modules\vendor\                      Pinned hub-spoke and Saudi Private DNS roots
  tests\                              Regression tests published with the platform
sources\
  bootstrap\                          Pinned upstream bootstrap with patched job templates
Start-CustomerBootstrap.ps1            Local checks and official bootstrap invocation
docs\                                 Change history and customer review checklist
checks\main.tf                        Provider-free pre-bootstrap profile contract
PACKAGE-MANIFEST.json                  Source/dependency pins and package scope
FILES.sha256                          Transport-integrity hashes before customer edits
```

`overlays` is a **staging folder for platform files**. The launcher passes its
root Terraform file, `modules` and `tests`, plus `config\lib`, as four explicit
additional-file entries. ALZ copies their contents into the generated platform
repository. There is no `overlays` directory in the deployed architecture and
the whole customer folder must never be published as starter content.

`sources\bootstrap` is the **bootstrap generator's source**, not deployed
platform resources. Its two workflow-template files contain three job-level
AzureRM location-validation settings: CI plan, CD plan and CD apply. The
launcher selects this local source so the reusable-workflows repository is born
with the fix. Unrelated upstream files and original licenses are retained.

**Keep both folders for this profile.** Removing `overlays` loses the Saudi
backup DNS compatibility patch and its wiring/tests; removing `sources` loses
the pre-bootstrap workflow fix. Using only the default wizard folders would
not preserve these changes. The names are local conventions, not special ALZ
keywords; changing them requires updating the launcher. Retire the overrides
only after testing upstream fixes and reviewing a complete Terraform plan.

Example RFC1918 ranges are **samples requiring IPAM approval**, not universally
safe defaults. The default names and management-group IDs are also examples
requiring collision checks. The NVA sample next hop is `10.0.4.68` inside
`10.0.4.64/26`; it is not allocated to an appliance by this package.

Do not edit `overlays` or `sources` for ordinary customer identity/name/IP
changes. They are the compatibility layer. Do not copy a previous customer's
`output`, `.terraform`, state, plans, runtime tfvars, tokens or local Git history.
Use one copy of this template per customer/deployment boundary.
Use a short extraction path such as `C:\ALZ\HSNVA`. A different folder, state or
GitHub repository does not avoid tenant-wide management-group ID collisions:
if IDs such as `alz`, `platform` or `connectivity` already exist, stop and agree
the test environment/ownership or coordinated ID changes first. Do not delete
or move the existing deployment just to clear a collision.

## Prerequisites and approvals

### Install and verify Git (Windows)

Git is required on the workstation running the bootstrap, including when this package is downloaded as a ZIP and when the target is Azure DevOps. The bootstrap uses Git and Terraform downloads Git-sourced child modules. Downloading the ZIP does not install Git. GitHub Desktop, GitHub CLI (gh) and Azure CLI are not substitutes for the git executable.

Install through your approved software process or, where permitted:

```powershell
winget install --id Git.Git --exact --source winget
if ($LASTEXITCODE -ne 0) { throw "Git installation failed." }
```

Alternatively use https://git-scm.com/downloads/win and select
**Git from the command line and also from 3rd-party software** for PATH.

After installing Git, close and reopen PowerShell 7 and any VS Code or Windows Terminal windows used for bootstrap so they inherit the updated PATH. Run the verification commands in the same user account and terminal that will run Start-CustomerBootstrap.ps1. Expect an executable path and a version such as git version 2.x.y.windows.z. Stop if Git cannot be found or returns an error; do not start bootstrap until it works.

```powershell
Get-Command git -CommandType Application -ErrorAction Stop | Select-Object Source
git --version
if ($LASTEXITCODE -ne 0) { throw "Git verification failed." }
```

Allow organization-approved HTTPS access to the package's upstream Git repositories, including github.com, even for Azure DevOps deployments. Use the approved proxy/corporate CA configuration where required; never disable TLS certificate verification. This local Git prerequisite is separate from GitHub/Azure DevOps permissions and PAT requirements; do not put tokens in Git URLs or documentation.


Follow the [official ALZ accelerator prerequisites](https://azure.github.io/Azure-Landing-Zones/accelerator/1_prerequisites/)
and [customer checklist](docs/CUSTOMER-CHECKLIST.md). Install PowerShell 7,
Git, Azure CLI, ALZ PowerShell **7.1.5**, its `powershell-yaml` dependency and
Terraform **1.14.9** for workflow-matching local checks. Internet access is
needed for module/provider downloads. No executables or dependency caches are
distributed here. **For this launcher's pre-bootstrap checks, Terraform must
already be available.** Follow the installation section below, or reuse an
existing verified 1.14.9 executable. You do not need to modify PATH.

Use PowerShell 7.4+ and the same user/session that will run the launcher. The block registers the default PSGallery repository only if it is missing; PowerShellGet and PSResourceGet use separate repository registrations. Approve the PSGallery prompt only if your organization permits that public feed. If registration or installation fails, stop and use the approved repository process; do not bypass TLS, execution policy or managed-device controls.

Windows may mark downloaded ZIPs/documents as originating from the Internet. After verifying the source and published SHA256, if organizational policy permits, use the downloaded ZIP's Properties > Unblock before extracting it to a new folder. Do not disable Word Protected View or Trust Center settings. An unreadable-content/recovery warning is a separate document-integrity issue: use the corrected guide from release v2026.11.23-docs or the Markdown instructions, rather than accepting recovery for an unknown document.

```powershell
# Run prerequisite installation through your organization's approved process.
$ErrorActionPreference = "Stop"

if (-not (Get-PSRepository -Name PSGallery -ErrorAction SilentlyContinue)) {
    Register-PSRepository -Default
}

Get-PSRepository -Name PSGallery

Install-Module ALZ -RequiredVersion 7.1.5 -Repository PSGallery -Scope CurrentUser
Install-Module powershell-yaml -Repository PSGallery -Scope CurrentUser

Import-Module ALZ -RequiredVersion 7.1.5
Import-Module powershell-yaml

Get-Module ALZ, powershell-yaml | Select-Object Name, Version
```

The launcher imports exactly **ALZ 7.1.5** and passes the supported
`-skipAlzModuleVersionRequirementsCheck` switch. This skips only the online
"is ALZ the latest release?" lookup, not the remaining software, login or
connectivity checks. The unscoped upstream `Find-PSResource -Name ALZ` can
otherwise fail when an unrelated registered Azure Artifacts feed needs a
credential provider. No feed settings or signed installed modules are changed.
If you see that error with revision 1, replace only
`Start-CustomerBootstrap.ps1` with revision 2 and rerun the same command; retain
your edited configuration, `output` and repositories.

Authenticate Azure CLI to the intended customer tenant and verify every
subscription's tenant, access, provider registration and management-group
placement. Never delete or move existing customer resources to clear a collision.
The deployment owner needs the official bootstrap and role-assignment permissions;
the generated plan and apply identities have separate permission requirements.

GitHub Free is compatible with the tested public-repository lab, but **the
bootstrap selects public repositories on GitHub Free**. Public privileged
self-hosted runners are not production hardened. Require approval for all
outside contributors, inspect workflow changes, and never approve untrusted
fork runs. Private endpoints do not protect a runner from malicious workflow
code. Review repository visibility and isolation with the customer; use the
appropriate GitHub plan/design where private repositories are required.

`apply_approvers: []` preserves the tested lab input and does not enforce human
CD approval. Configure the customer's required approval controls **before
bootstrap**. The local launch confirmation is not a replacement for CD approvals.
The standard CI pull-request/manual and CD main-push/manual triggers are unchanged.

## Install Terraform before the first launch (Windows x64)

**Yes: for a fresh customer copy, download Terraform first and give the launcher
its executable path.** This is a prerequisite of the included launcher's local
formatting checks, not a requirement to generate the Terraform configuration by
hand.

| Item | Purpose and timing |
| --- | --- |
| `terraform.exe` | The Terraform CLI program. The launcher needs version **1.14.9 before it calls bootstrap**. Download it below or reuse an existing verified copy. |
| `output\.tools` | ALZ manages its own downloaded bootstrap tools here when bootstrap runs. A fresh customer package does not contain this directory, so it cannot supply the launcher's first preflight check. |
| `output\starter\v17.7.0\platform_landing_zone` | Generated Terraform configuration. Bootstrap creates/populates it from the pinned starter, input files and staged overlays. Do not create or repair it manually. |

### First installation

Run this in **PowerShell 7 on Windows x64**. It downloads the pinned Windows
AMD64 ZIP from [HashiCorp's official 1.14.9 release page](https://releases.hashicorp.com/terraform/1.14.9/),
checks its published SHA256, extracts into a per-user versioned tools folder,
and verifies the executable/version. **No administrator rights or PATH changes
are needed.** It refuses to overwrite an existing destination; if you already
have 1.14.9, use the reuse option below instead.

```powershell
$ErrorActionPreference = 'Stop'
if (-not $IsWindows -or
    [Runtime.InteropServices.RuntimeInformation]::OSArchitecture.ToString() -ne 'X64') {
  throw 'These instructions require Windows x64. Review an approved platform-specific installation.'
}

$version = '1.14.9'
$installFolder = Join-Path $env:LOCALAPPDATA "Programs\Terraform\$version"
$tf = Join-Path $installFolder 'terraform.exe'
if (Test-Path -LiteralPath $installFolder) {
  throw "Destination already exists: $installFolder. Verify/reuse its executable or choose an approved unused tools folder."
}

$archive = Join-Path ([IO.Path]::GetTempPath()) ("terraform-{0}.zip" -f [guid]::NewGuid())
$url = "https://releases.hashicorp.com/terraform/$version/terraform_${version}_windows_amd64.zip"
# Published SHA256 for this exact Windows x64 archive; not the extracted EXE.
$expectedHash = '5518b04ea610115b17b427b57d8ec1d50a42a2ad63ab2d7a453b788d6c804d14'
try {
  Invoke-WebRequest -Uri $url -OutFile $archive
  if ((Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash -ne $expectedHash) {
    throw 'Terraform archive checksum mismatch. Stop; do not extract or execute it.'
  }
  Expand-Archive -LiteralPath $archive -DestinationPath $installFolder
  $details = & $tf version -json
  if ($LASTEXITCODE -ne 0) { throw 'Terraform executable verification failed.' }
  $details = $details | ConvertFrom-Json
  if ($details.terraform_version -ne $version -or $details.platform -ne 'windows_amd64') {
    throw 'The downloaded Terraform executable has an unexpected version or platform.'
  }
} finally {
  if (Test-Path -LiteralPath $archive) {
    Remove-Item -LiteralPath $archive
  }
}

# Keep this variable for the launch commands below.
Write-Output "Terraform 1.14.9 ready: $tf"
```

The checksum above was obtained from the official
[1.14.9 SHA256SUMS file](https://releases.hashicorp.com/terraform/1.14.9/terraform_1.14.9_SHA256SUMS).
It checks download integrity. Where organizational policy requires publisher
authentication, also verify the signed checksum manifest with a trusted
HashiCorp signing key through the approved software-distribution process.
Do not bypass a blocked download, signature policy or application-control rule;
use an approved distribution channel for the same version.

### Reuse an existing installation, or reopen PowerShell

Skip the download if you already have a verified Terraform 1.14.9 executable.
Set `$tf` to its actual path and verify it:

```powershell
# Default per-user location used by the download block above.
$tf = Join-Path $env:LOCALAPPDATA 'Programs\Terraform\1.14.9\terraform.exe'
# Alternatively, set $tf to an existing verified 1.14.9 executable.
if (-not (Test-Path -LiteralPath $tf -PathType Leaf)) {
  throw 'Terraform is not at the selected path. Complete installation or select its actual executable.'
}
$details = & $tf version -json
if ($LASTEXITCODE -ne 0) { throw 'Cannot run the selected Terraform executable.' }
if (($details | ConvertFrom-Json).terraform_version -ne '1.14.9') {
  throw 'Select Terraform 1.14.9, not another installed version.'
}
```

For an **already bootstrapped copy**, a possible existing executable is
`.\output\.tools\terraform_1.14.9\terraform.exe`, relative to that preparation
folder. Use it only if present and verified; it is not present in the
source-only customer ZIP. Selecting an existing file does not require rerunning
bootstrap or copying its output into a fresh customer package.

`-TerraformPath $tf` selects the program for the launcher's local checks. ALZ
still manages its own bootstrap tools under `output\.tools`. Keep
`terraform_version: "1.14.9"` in `config\inputs.yaml`; the local executable
selection does not change that workflow pin or the normal output location.

## Run from the prepared copy

There is **no need to rerun the configuration wizard**: this package already
contains the prepared wizard inputs. The ALZ 7.1.5 wizard saver can corrupt
Windows-path quoting and lists; always use the included explicit-input launcher.
Do not run it with `-Verbose` or debug transcription that could disclose inputs.

```powershell
# CUSTOMER INPUT: Enter the extracted folder; paths inside the launcher are relocation-safe.
Set-Location 'C:\ALZ\HSNVA'

# PREREQUISITE: Install/verify Terraform using the section above.
# This selects that executable; it does not download it or generate Terraform files.
$tf = Join-Path $env:LOCALAPPDATA 'Programs\Terraform\1.14.9\terraform.exe'
# If reusing another verified 1.14.9 location, set $tf to that actual path instead.

# Normalize after ALL edits, including comment-only customer annotations.
& $tf fmt '.\config\platform-landing-zone.tfvars'
if ($LASTEXITCODE -ne 0) { throw 'Customer tfvars formatting failed.' }

# Offline profile evaluation; no provider initialization, cloud plan or deployment.
.\Start-CustomerBootstrap.ps1 -CheckOnly -TerraformPath $tf

# Enter tokens locally; never paste credentials into YAML, source control or chat.
$env:TF_VAR_github_personal_access_token = Read-Host 'Bootstrap PAT' -MaskInput
$env:TF_VAR_github_runners_personal_access_token = Read-Host 'Runner-registration PAT' -MaskInput

# Uses official Deploy-Accelerator, the local patched sources and the standard output folder.
.\Start-CustomerBootstrap.ps1 -TerraformPath $tf
```

The launcher rejects unresolved required placeholders, invalid/duplicate
subscription GUIDs, saved PAT values, stale source-path overrides, altered
profile/tool pins, wrong topology, broken local DNS wiring and formatting failures.
It evaluates a provider-free Terraform input contract without requiring an
HCL-parser executable, Python or an Azure sign-in. It clears the legacy
`ARM_PROVIDER_ENHANCED_VALIDATION` process variable and sets only
`ARM_PROVIDER_ENHANCED_VALIDATION_LOCATIONS=false`. Do not define both.

The launcher intentionally supplies paths on the command line. Do not add
empty path keys to `inputs.yaml`: ALZ 7.1.5 file values take precedence over CLI
values. Its path-override environment variables are rejected to prevent a copy
from accidentally selecting another customer's source/output folder.

### Before confirming bootstrap apply

Review the **new** saved plan, both generated repositories' intended visibility,
UAE private runner/backend settings, Saudi workload settings, custom library,
local module wiring and all three workflow guards. Verify no unexpected
updates/deletes/replacements or existing-name collisions.

In another terminal, run the exact CI formatting check on generated content:

```powershell
& $tf "-chdir=$PWD\output\starter\v17.7.0\platform_landing_zone" fmt -check
if ($LASTEXITCODE -ne 0) { throw 'Stop: correct source and regenerate before applying.' }
```

Do not edit generated caches as the fix and do not apply an old saved plan.
The normal bootstrap copies the corrected source tfvars into the generated
`.auto.tfvars` on each invocation. Keep local state private and preserve it for
future management of the same deployment.

### After bootstrap

Verify the two runners are online. Run **01 CI** for formatting, initialization,
validation and an authenticated platform plan. After review, run **02 CD** with
`apply`, observing customer approval controls. Official instructions also allow
starting with 02 because it includes its own plan; 01 is the extra review gate
used here. A push to `main` can start CD automatically: do not push merely to
inspect a plan or start duplicate runs.

CI is not a guarantee of apply-time capacity, policy acceptance, RBAC propagation,
compliance or production readiness. See [the complete change summary](docs/CHANGE-SUMMARY.md)
and [third-party notices](docs/THIRD-PARTY-NOTICES.md).
