#Requires -Version 7.0
[CmdletBinding()]
param(
  [Parameter(Mandatory)]
  [string]$TerraformPath,
  [Parameter(Mandatory)]
  [string]$ScratchPath
)

$ErrorActionPreference = "Stop"
$source = Split-Path -Parent $PSScriptRoot
if (Test-Path -LiteralPath $ScratchPath) { throw "Use a new empty scratch path." }
Copy-Item -LiteralPath $source -Destination $ScratchPath -Recurse
$launcher = Join-Path $ScratchPath "Start-CustomerBootstrap.ps1"
$inputs = Join-Path $ScratchPath "config\inputs.yaml"
$platform = Join-Path $ScratchPath "config\platform-landing-zone.tfvars"
$passed = 0
$global:HubNvaTestCalls = [System.Collections.Generic.List[object]]::new()

function Assert-Rejected {
  param([scriptblock]$Action, [string]$Message)
  $rejected = $false
  try { & $Action | Out-Null }
  catch {
    if ($_.Exception.Message -notmatch $Message) { throw }
    $rejected = $true
  }
  if (-not $rejected) { throw "Expected rejection matching '$Message'." }
}

function Import-Module {
  param([string]$Name, [string]$RequiredVersion, [string]$ErrorAction)
  if ($Name -ne "ALZ") { Microsoft.PowerShell.Core\Import-Module @PSBoundParameters }
}
function Deploy-Accelerator {
  param($inputs, $starterAdditionalFiles, $bootstrapModuleOverrideFolderPath, $output,
    [switch]$skipAlzModuleVersionRequirementsCheck)
  if (-not $skipAlzModuleVersionRequirementsCheck) {
    throw "The pinned launcher must not invoke the online ALZ latest-version lookup."
  }
  $global:HubNvaTestCalls.Add($PSBoundParameters)
}

Assert-Rejected { & $launcher -CheckOnly -TerraformPath $TerraformPath } "Set customer input"
$passed++
$yaml = Get-Content -LiteralPath $inputs -Raw
$replacements = @{
  "<parent-management-group-id>" = "synthetic-validation-parent"
  "<management-subscription-id>" = "00000000-0000-0000-0000-000000000002"
  "<identity-subscription-id>" = "00000000-0000-0000-0000-000000000004"
  "<connectivity-subscription-id>" = "00000000-0000-0000-0000-000000000003"
  "<security-subscription-id>" = "00000000-0000-0000-0000-000000000005"
  "<bootstrap-subscription-id>" = "00000000-0000-0000-0000-000000000002"
  "<customer-service-name>" = "example-test"
  "<customer-environment-name>" = "test"
  "<github-organization>" = "example-customer"
}
foreach ($key in $replacements.Keys) { $yaml = $yaml.Replace($key, $replacements[$key]) }
[IO.File]::WriteAllText($inputs, $yaml)

& $launcher -CheckOnly -TerraformPath $TerraformPath
if ($global:HubNvaTestCalls.Count -ne 0) { throw "CheckOnly invoked bootstrap." }
if (Test-Path -LiteralPath (Join-Path $ScratchPath "output")) { throw "CheckOnly generated output." }
$passed++

$originalPlatform = Get-Content -LiteralPath $platform -Raw
try {
  [IO.File]::WriteAllText($platform, $originalPlatform.Replace('connectivity_type = "hub_and_spoke_vnet"', 'connectivity_type = "virtual_wan"'))
  Assert-Rejected { & $launcher -CheckOnly -TerraformPath $TerraformPath } "hub-spoke topology"
  $passed++
} finally { [IO.File]::WriteAllText($platform, $originalPlatform) }

$hubFile = Join-Path $ScratchPath "overlays\modules\vendor\hub-and-spoke-vnet\main.tf"
$originalHub = Get-Content -LiteralPath $hubFile -Raw
try {
  [IO.File]::WriteAllText($hubFile, $originalHub.Replace('"../private-dns-zones"', '"Azure/avm-ptn-network-private-link-private-dns-zones/azurerm"'))
  Assert-Rejected { & $launcher -CheckOnly -TerraformPath $TerraformPath } "Private-DNS Saudi compatibility wiring"
  $passed++
} finally { [IO.File]::WriteAllText($hubFile, $originalHub) }

$child = Join-Path $ScratchPath "overlays\modules\vendor\hub-and-spoke-vnet\modules\hub-virtual-network-mesh\main.tf"
try {
  Move-Item -LiteralPath $child -Destination "$child.test-backup"
  Assert-Rejected { & $launcher -CheckOnly -TerraformPath $TerraformPath } "pinned hub-spoke module source is missing"
  $passed++
} finally { Move-Item -LiteralPath "$child.test-backup" -Destination $child }

$previousOverride = $env:ALZ_output_folder_path
$previousPat = $env:TF_VAR_github_personal_access_token
$previousRunnerPat = $env:TF_VAR_github_runners_personal_access_token
$previousLegacy = $env:ARM_PROVIDER_ENHANCED_VALIDATION
$previousLocations = $env:ARM_PROVIDER_ENHANCED_VALIDATION_LOCATIONS
try {
  $env:ALZ_output_folder_path = "unexpected-path"
  Assert-Rejected { & $launcher -CheckOnly -TerraformPath $TerraformPath } "Remove output_folder_path"
  $passed++
  $env:ALZ_output_folder_path = $null
  $env:TF_VAR_github_personal_access_token = "synthetic-not-a-token"
  $env:TF_VAR_github_runners_personal_access_token = "synthetic-not-a-token"
  $env:ARM_PROVIDER_ENHANCED_VALIDATION = "false"
  & $launcher -TerraformPath $TerraformPath -Confirm:$false | Out-Null
  if ($global:HubNvaTestCalls.Count -ne 1) { throw "Expected one mocked bootstrap invocation." }
  $captured = $global:HubNvaTestCalls[0]
  if (-not $captured.skipAlzModuleVersionRequirementsCheck.IsPresent -or
      @($captured.starterAdditionalFiles).Count -ne 4 -or
      $captured.starterAdditionalFiles[1] -ne (Join-Path $ScratchPath "overlays\main.connectivity.hub.and.spoke.virtual.network.tf") -or
      $captured.output -ne (Join-Path $ScratchPath "output") -or
      $captured.bootstrapModuleOverrideFolderPath -ne (Join-Path $ScratchPath "sources\bootstrap") -or
      (Test-Path Env:\ARM_PROVIDER_ENHANCED_VALIDATION) -or
      $env:ARM_PROVIDER_ENHANCED_VALIDATION_LOCATIONS -ne "false") {
    throw "The mocked bootstrap invocation did not receive the exact reviewed wiring."
  }
  $passed++
} finally {
  $env:ALZ_output_folder_path = $previousOverride
  $env:TF_VAR_github_personal_access_token = $previousPat
  $env:TF_VAR_github_runners_personal_access_token = $previousRunnerPat
  $env:ARM_PROVIDER_ENHANCED_VALIDATION = $previousLegacy
  $env:ARM_PROVIDER_ENHANCED_VALIDATION_LOCATIONS = $previousLocations
  Remove-Variable -Name HubNvaTestCalls -Scope Global
}
Write-Output "PASS: $passed launcher cases; bootstrap was stubbed and no Azure/GitHub operation was performed."
