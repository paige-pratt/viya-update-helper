# Sample run: viya-ns, LTS 2026.03 → LTS 2026.09

This is a real, unedited run of [`PROMPT.md`](../../PROMPT.md) against
[`sample-environment/`](../sample-environment/) (current state) and
[`sas-bases-sample.tgz`](../sas-bases-sample.tgz) (target deployment assets),
kept here so you can see what the assistant's output actually looks like
before running it yourself.

## How this run went

1. **Steps A–C** (parse get-k8s-info, resolve `2026.09` → doc version code
   `v_080`, fetch and filter the Deployment Notes) ran without any input from
   the user — everything needed was derivable from the capture, plus two live
   calls to `go.documentation.sas.com`.
2. **Step C.5 (the interview)** surfaced four things the assistant couldn't
   resolve on its own, and asked them in one batch before drafting anything:
   - Whether anything external calls CAS REST with Basic Auth (CAS is
     externally exposed in this environment) — answered **"not sure."**
   - Whether `odbc.ini`-based SAS/ACCESS connections (Redshift/Greenplum/SQL
     Server) or `PROC ACCELERATOR` against Azure Synapse are in use —
     answered **"neither applies."**
   - Whether a mirror registry is used — answered **"no mirror registry."**
   - `kustomization.yaml` referenced 4 files not present in the get-k8s-info
     capture (`data-access/sas-access.properties`, `backup/sas-backup-config.env`,
     and two `vdm/security` cert/key files) — the user chose to supply them
     via a supplemental `site-config` tarball rather than proceed blind.
3. Reviewing the supplied files **resolved one open item with evidence**
   (confirmed no active Redshift/Greenplum/SQL Server config in
   `sas-access.properties`) and **surfaced one unrelated finding** (an orphaned,
   unreferenced backup-schedule file that doesn't match the schedule actually
   in effect) — both folded into the final checklist below rather than left as
   loose ends.
4. Only then did Steps D–F produce the two deliverables, with no unresolved
   "open questions" left in them — the one genuinely-unresolved item (CAS REST
   Basic Auth usage) was converted into a concrete self-check-and-decide
   checklist step instead of a question bounced back to the assistant.

## Files

- [`pre-update-checklist.md`](pre-update-checklist.md) — Step F deliverable 1.
- [`proposed-changes.md`](proposed-changes.md) — Step F deliverable 2.

## Caveats

This is a snapshot from one run against one version pair — a different
target version, a different environment, or SAS revising its docs later will
all change the actual output. Treat this as "what the shape of the output
looks like," not as living guidance for an actual 2026.03 → 2026.09 update.
