Complete [GitHub platform prerequisites](docs/GITHUB-PREREQUISITES.md) before bootstrap. Keep the existing Git/tool, Azure and regional checks.

Before bootstrap, [install Git and verify it is on PATH](docs/GIT-PREREQUISITE.md) in the same PowerShell session used for deployment. Downloading this package as a ZIP does not remove this prerequisite.

> **Region-portability revision:** Bootstrap and policy identity regions are now
> independent customer inputs. UAE North is only the retained default.
> Read [region selection and existing-state cautions](docs/REGION-SELECTION.md)
> before the historical instructions below. No automatic migration or live region validation is implied.

# Start testing: Saudi hub-spoke NVA-ready

This package is already wired for hub-spoke NVA-ready networking. **No topology
file swap, module download or overlay assembly is needed.**

1. Extract into a fresh short folder, for example `C:\ALZ\HSNVA`. Do not overwrite
   your vWAN or existing customer test folder. Confirm the chosen tenant,
   management-group IDs, subscriptions and GitHub names are available; a new
   folder/state alone does not avoid management-group ID collisions.
2. Fill the customer placeholders in `config\inputs.yaml`. Keep both PAT
   placeholders unchanged. Review bootstrap IPAM and customer approval settings.
3. Review the `CUSTOMER INPUT` values in `config\platform-landing-zone.tfvars`:
   hub/subnet ranges, future NVA next hop, DNS namespace, names and tags.
   Defaults can remain where approved. Do not edit the module/source folders.
4. Follow `README.md` for prerequisites, including the verified Terraform
   **1.14.9** executable. Reuse your existing verified installation if available.
5. From the extracted folder, run:

```powershell
$tf = Join-Path $env:LOCALAPPDATA 'Programs\Terraform\1.14.9\terraform.exe'
& $tf fmt '.\config\platform-landing-zone.tfvars'
if ($LASTEXITCODE -ne 0) { throw 'Formatting failed.' }
.\Start-CustomerBootstrap.ps1 -CheckOnly -TerraformPath $tf
```

6. After the customer checklist and offline checks pass, authenticate Azure CLI
   to the intended tenant and provide PATs locally as described in the README.
   Run `.\Start-CustomerBootstrap.ps1 -TerraformPath $tf`, reviewing its prompts
   and the fresh bootstrap plan before approval. It retains the normal `output`
   folder and uses the official ALZ bootstrap.
7. Verify runners, run **01 CI**, review the actual platform plan, then use
   **02 CD** under the customer's approval controls. Main pushes can also start
   CD; do not trigger duplicate applies.

**Scope:** networking is prepared; no NVA appliance, HA endpoint or workload
spokes are deployed. Do not carry traffic through the sample next hop until
vendor integration and routing are complete.

**Status:** full local initialization/validation, four mocked Terraform tests
and seven launcher tests passed. No Azure end-to-end deployment has been run.
The Checkov scan was inconclusive (zero policy checks), so security approval
remains outstanding. See `docs\VALIDATION.md`.
