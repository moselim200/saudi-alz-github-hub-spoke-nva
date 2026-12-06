> **Region-portability revision:** Bootstrap and policy identity regions are now
> independent customer inputs. UAE North is only the retained default.
> Read [region selection and existing-state cautions](REGION-SELECTION.md)
> before the historical instructions below. No automatic migration or live region validation is implied.

# Current validation boundary

GitHub hub-spoke NVA-ready: **Customer-reported verified** as of 22 November 2026.

GitHub verification is reported by the package owner. No independent run evidence or NVA traffic/security certification accompanies this publication. Azure DevOps scenarios are not represented as end-to-end verified. No production-readiness or failure-free guarantee.

Historical preparation/test statements in earlier guide sections are superseded by this publication status. No deployment source or input values changed for publication; only documentation/manifests/hashes changed. Inactive tfvars-only scenario candidates were omitted to avoid confusing them with verified active packages.

Local preparation evidence remains historical. Azure DevOps packages passed native bootstrap init/validate, stubbed launcher checks and local rendered YAML checks; these do not prove live Azure DevOps execution. Customer environments require separate regional capacity, inheritance, state ownership, quota and security review.

# Preparation validation and limits

## What ran

The actual official starter at commit
`971521667191010072a3e0a3d8f300a72c701c08` was copied into an isolated test
directory. The four additional-file entries were merged using the installed
ALZ 7.1.5 `New-Bootstrap.ps1` staging behavior. The active source tfvars was
copied as the starter's `.auto.tfvars`. No `Deploy-Accelerator` or live Azure
bootstrap was run.

Terraform **1.14.9**, full downloaded provider/module graph:

```text
terraform init -backend=false -input=false -no-color
Terraform has been successfully initialized!
Exit: 0

terraform validate -no-color
Success! The configuration is valid.
Exit: 0

terraform test -json -verbose
Success! 4 passed, 0 failed.
Exit: 0
```

The complete staged root also passed `terraform fmt -check -recursive -no-color`.

The test result includes the new hub-spoke scenario and three tests inherited
from the pinned starter. The inherited invalid-input case deliberately checks
rejection of a blank ignore-body path; its expected diagnostic is not a failed
test. The new test exercises the actual hub-spoke module and its actual local
Private DNS dependency, not a substitute configuration engine.

Its mocked plan contains **192 managed creations**. Additional inspection
confirmed that the appliance subnet has no route-table association and that
the generated user routes for `0.0.0.0/0` and `10.0.0.0/16` use the configured
sample `10.0.4.68` next hop. The actual final Backup zone is
`privatelink.sae.backup.windowsazure.com`.

Provider/client/region lookups were mocked and telemetry disabled. Management
group creation was disabled in the mock test; the retained library/policy
settings were checked, but live governance acceptance is not established.

PowerShell launcher regression output:

```text
PASS: 7 launcher cases; bootstrap was stubbed and no Azure/GitHub operation was performed.
```

The cases cover required-input rejection, successful offline checks with no
generated output, wrong topology, broken DNS wiring, missing local child,
stale output-path override and exact argument forwarding/legacy-variable
removal with a stubbed `Deploy-Accelerator`. Both authored PowerShell scripts
also passed syntax parsing.

### Revision 2: ALZ online-version lookup

The customer run reached the installed ALZ prerequisite checks and failed in
`Find-PSResource -Name ALZ` because the Azure Artifacts credential provider
could not be located. This happened after the package's offline checks; the
original stubbed launcher test did not exercise ALZ's internal online lookup.

The launcher now passes the official
`-skipAlzModuleVersionRequirementsCheck` switch while retaining
`Import-Module ALZ -RequiredVersion 7.1.5`. Only the online latest-release check
is skipped. The other software/login/connectivity checks remain enabled.

All seven launcher cases were rerun successfully, with the forwarding stub now
rejecting a call that omits this switch. The actual installed ALZ 7.1.5 command
metadata confirmed that the alias is supported. A controlled test of its actual
private checker replaced only the lookup/logging functions inside an isolated
test invocation: enabling the version check reproduced a synthetic feed error;
disabling it made zero lookup calls and returned no failure.

```text
PASS: 7 launcher cases; bootstrap was stubbed and no Azure/GitHub operation was performed.
PASS: actual ALZ 7.1.5 checker avoids the failing lookup when version checking is disabled; enabled control reproduces it.
PASS: official narrow-switch alias verified; no deployment or feed/module-file changes performed.
```

No signed installed script or machine repository registration was edited.
This avoids an unnecessary lookup for this pinned package; it does not repair
authentication for other uses of the customer's Azure Artifacts feed. Terraform
sources are unchanged, so the recorded full-root results above still apply.

## Windows validation note

Initial optional local module initialization hit Windows Git's long-path limit
inside the deeply nested session test directory. Retrying with process-only
`core.longpaths=true` configuration succeeded. No machine/global Git settings
were changed. Use a short customer extraction path, such as `C:\ALZ\HSNVA`.
The generated GitHub runners use their normal Linux workflow paths.

## Security scan is not a pass

Checkov **3.4.4** was installed in an isolated tool environment and run offline,
with no API key or source upload. The raw-module source scan did not finish in
the bounded run and was stopped. An offline plan scan using the concrete
mocked resource values was also attempted. The direct plan runner reported:

```text
passed: 0
failed: 0
skipped: 0
parsing_errors: 0
resource_count: 192
```

**Zero checks is not a clean security assessment.** CLI discovery attempts also
produced zero-check reports and were explicitly rejected as validation proof.
No finding was suppressed and no high/critical clearance is claimed.
The security-scan gate remains incomplete; complete an effective customer
security review before production use.

The reduced monitoring/inspection baseline, Standard public Bastion, lack of
an appliance/vendor management design and privileged public self-hosted-runner
risks remain explicit test-profile exceptions. Private bootstrap networking
and OIDC/RBAC are retained from the existing package; no secrets are bundled.

## Completion self-check

| Result | Check |
| --- | --- |
| PASS | Full staged-root initialization and provider/schema validation completed, outputs above. |
| PASS | Real hub-spoke/local-DNS mocked plan, topology/exclusion tests and launcher tests completed. |
| INCOMPLETE | Security scan did not execute applicable policies; no security certification or high/critical clearance. |
| REVIEW REQUIRED | Inherited regional/security reductions must be approved; no production secure-by-default claim. |
| PASS | Original vWAN preparation/test copies and live resources were not modified or recreated. |
| PASS | Self-contained source files are under `infra\customer-templates\hub-spoke-nva`; upstream provenance/licenses retained. |
| NOT RUN | Authenticated bootstrap/platform plans, Azure applies, actual NVA/HA, traffic, DNS/failover and diagnostics acceptance. |

This package is for the user's next customer-environment test, not evidence that
Azure deployment has succeeded. Run the required customer checks, review fresh
plans and obtain approval before applying; never reuse an existing vWAN state.
