# Examples

Two kinds of example data live here:

## `sample-environment/` (committed, trimmed)

A curated subset of a real `get-k8s-info` capture (namespace `viya-ns`, a SAS
internal test environment, AKS, Long-Term Support 2026.03), kept small enough
to commit and scrubbed of anything genuinely sensitive (see exclusions
below). It contains exactly the files
[`reference/input-glossary.md`](../reference/input-glossary.md) says matter
for update planning:

- `assets/kustomization.yaml` — the live kustomization
- `assets/site-config/**` — every user customization file, including
  `data-access/sas-access.properties` and `backup/sas-backup-config.env` —
  added after a real run's Step C.5 interview found `kustomization.yaml`
  referenced both but get-k8s-info hadn't captured either (see
  `sample-run/` below)
- `versions/*.txt` — component/tool versions, current cadence
- `reports/*.txt` — the kviya summary report, backup/restore status, ingress
  certs

Intentionally **excluded** from this fixture (present in the original capture
but not committed):

- `assets/site.yaml` — the fully-rendered manifest dump (100k+ lines,
  includes rendered `Secret` resources) — too large and too risky to commit.
- `assets/sasdeployment.yaml` — likewise can carry rendered secret material.
- `performance/`, `kubernetes/`, `iac-dac-files/`, `.get-k8s-info/` — not
  needed for the update-planning workflow; large and mostly host/perf detail.
- `assets/site-config/vdm/security/cacerts/source` and
  `assets/site-config/vdm/security/sas-nginx-ingress.{crt,key}` — the actual
  cert/key material referenced by the generators, deliberately left out even
  though a real run surfaced them (see `sample-run/`) — these are real
  TLS secrets and don't belong in git regardless of repo visibility.
- `versions/<namespace>_license.txt` and `versions/<namespace>_order.txt` —
  the license file is a real SAS license payload: site name, site/order
  numbers, and a `clientCert` field carrying what is structurally an
  encrypted certificate/private-key bundle, not just a public cert. Neither
  file is actually needed by the workflow (see
  [`reference/input-glossary.md`](../reference/input-glossary.md) — current
  version comes from the kviya-report/cadence file, this is order-context
  only), so they're left out rather than redacted in place.
- The `Order:` and `Site Number:` fields in `reports/kviya-report_viya-ns.txt`
  are replaced with placeholder values for the same reason — everything else
  in that report is retained as captured.

Use this fixture to dry-run [`PROMPT.md`](../PROMPT.md) end to end without
needing a live environment.

## Full originals (local only, not committed)

If you drop real `get-k8s-info` and deployment-assets archives in this
folder (as `.tgz` files), they're covered by `.gitignore` and stay local —
they're often tens of MB and can contain host-identifying detail beyond what
`get-k8s-info` redacts. Use them the same way you'd use `sample-environment/`:
point the assistant at the extracted contents (into their own scratch
directory, per this repo's standing rule for untrusted archives — see
`PROMPT.md`).

## `sas-bases-sample.tgz` (committed, as shipped by SAS)

A real deployment-assets archive for LTS 2026.09 — just a `sas-bases/` tree,
the same generic base content SAS ships to every Viya customer for that
version. Nothing site-specific in it, safe to commit as-is.

`sample-environment/` is on LTS 2026.03, so the two together are a realistic
pair for dry-running the full workflow: "update this environment (2026.03) to
2026.09" using this file as the deployment assets input.

## `sample-run/` (committed — a real, full run's output)

The actual checklist and proposed diffs `PROMPT.md` produced for
`sample-environment/` + `sas-bases-sample.tgz` (LTS 2026.03 → LTS 2026.09),
including the Step C.5 interview that ran first. Read this if you want to see
what the assistant's output actually looks like before running it yourself.

