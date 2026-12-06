> **Region-portability revision:** Bootstrap and policy identity regions are now
> independent customer inputs. UAE North is only the retained default.
> Read [region selection and existing-state cautions](REGION-SELECTION.md)
> before the historical instructions below. No automatic migration or live region validation is implied.

# Current publication note

GitHub hub-spoke NVA-ready: **Customer-reported verified** as of 22 November 2026.

GitHub verification is reported by the package owner. No independent run evidence or NVA traffic/security certification accompanies this publication. Azure DevOps scenarios are not represented as end-to-end verified. No production-readiness or failure-free guarantee.

Historical preparation/test statements in earlier guide sections are superseded by this publication status. No deployment source or input values changed for publication; only documentation/manifests/hashes changed. Inactive tfvars-only scenario candidates were omitted to avoid confusing them with verified active packages.

See [exact changed files and generated locations](FILE-CHANGES.md).

## Historical change record

# Hub-spoke NVA-ready package changes

This is a new, independent test template. The vWAN package, active customer test
copy and live deployments were not modified.

**Revision 3:** adds `CUSTOMER-GUIDE-HUB-SPOKE-NVA-READY.docx` with standalone
customer instructions and the review checklist. The revision 2 launcher,
active YAML/tfvars and all Terraform/bootstrap/library sources are unchanged.
No existing customer test or deployment needs to be rerun for this addition.

**Revision 2:** fixes the reported `Find-PSResource` Azure Artifacts credential
provider failure during ALZ's local prerequisite checks. The launcher retains
its exact ALZ 7.1.5 import and uses the official
`-skipAlzModuleVersionRequirementsCheck` switch to avoid only the online
latest-release lookup. Other requirements checks remain enabled. The launcher
regression now rejects an invocation that omits that switch. No installed
modules, PowerShell feed settings, customer inputs or Terraform sources change.

| Area | Prepared change |
| --- | --- |
| Network selection | The active tfvars already select `hub_and_spoke_vnet`; no file swap or topology-selection step is required. |
| Root wiring | The pinned starter's hub-spoke root calls the local complete hub-spoke module, preserving its count, arguments and provider mappings. |
| Hub-spoke module | Complete runtime source for AVM 0.17.2, including both local child modules and license. Its only source change redirects Private DNS 0.23.2 to the supplied Saudi-patched copy. |
| Saudi DNS | Retains Backup `sae`, standard/private regional zones, zone links and auto-registration. Resolver remains disabled. |
| Policy/library | Retains the existing reduced Saudi custom architecture and policy exclusions, Saudi policy-created resource locations and UAE policy identities. Source architecture root remains `exists: false`; bootstrap prepares its generated copy. |
| Defaults | Removes unused disabled-monitoring settings, names and identifiers. Retains the pinned starter/AVM defaults unless a topology choice, customer allocation or Saudi exception requires an override. |
| Launcher | Stages the correct root plus library/modules/tests; checks topology, NVA self-route protection, DNS wiring, workflow guards and formatting. Uses Terraform's provider-free console for the input contract, with no separate HCL parser or Python prerequisite. |
| Bootstrap | Retains the same pinned source and three AzureRM workflow location guards. UAE private state/registry/runners and the ordinary `output` folder are unchanged. |
| Tests | Adds a real staged-root mocked hub-spoke/DNS plan test and seven launcher positive/negative/forwarding cases. No bootstrap/deployment is performed by those tests. |

## What remains the customer's responsibility

Complete the required YAML values, review the marked IPAM/names/DNS/tags, approve
the reduced regional/security baseline and verify Azure/GitHub access, resource
providers, capacity, quotas and naming/management-group availability.

The sample NVA next hop is not allocated. The generated user route table has
default/summary routes toward it, but the appliance subnet is not associated
with that generated table. Supply the actual vendor appliance/HA, licensing,
forwarding, egress/return routing, management isolation and diagnostics before
connecting workload traffic. Spokes/peering and workload-subnet UDRs are not
provided.

No Azure end-to-end bootstrap, authenticated platform plan, apply or functional
inspection test has been performed for this new hub-spoke package. Local checks
are preparation evidence, not proof of regional capacity, governance acceptance,
production readiness or a guaranteed failure-free customer deployment.

See `VALIDATION.md` for the recorded commands, results and scan limitations.
