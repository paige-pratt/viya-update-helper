# Viya Update Checklist — viya-ns → LTS 2026.09

Generated from: get-k8s-info capture (namespace `viya-ns`, captured 2026-12-03, deployed version **Long-Term Support 2026.03**), target **LTS 2026.09** (doc version code `v_080`), [Deployment Notes](https://go.documentation.sas.com/doc/en/sasadmincdc/v_080/dplynotes/titlepage.htm) + [Updating Software Tasks](https://go.documentation.sas.com/doc/en/sasadmincdc/v_080/k8sag/titlepage.htm) fetched live 2026-12-03, plus the full `site-config/` tarball shared during the Step C.5 interview to resolve 4 files get-k8s-info had omitted.

**Deployment method:** DaC (`viya4-deployment` / `sas-orchestration`). *"The viya4-deployment GitHub project does not perform software updates"* — the underlying `sas-orchestration update` steps still have to run.

## Before you start
- [ ] Deployment running, 127/127 pods healthy (the capture's baseline).
- [ ] Standard Support confirmed (API: `supportedInd: true`); LTS 2026.03 → LTS 2026.09 is a direct, single-hop Standard Support path.
- [ ] Kubernetes v1.34.9 — this hop doesn't require a forced k8s upgrade per SAS's Update Paths table.
- [ ] Backup — check `reports/backup-status_viya-ns.txt` last-run status; take a fresh one if stale. Separately, Crunchy Postgres needs its own pgBackRest backup (see below).
- [ ] Consul configuration snapshot — take one manually if not current.
- [ ] Deployment assets for LTS 2026.09 — provided.
- [ ] Mirror registry — confirmed not in use, skip the mirror-registry update step entirely.
- [ ] ingress-nginx → Contour — already on Contour HTTPProxy, no action.
- [ ] Custom transformers/pod-name exposure — all transformers target by `kind`+`name` (not raw pod names), so they're not exposed to this release's pod renames. FYI only: `sas-drive-app` pod is removed in 2026.06 (on the way to 2026.09) — nothing in this config targets it, but drop it from any external monitoring.
- [ ] Inform users of the outage window(s) — CAS restart and a possible Consul-wide stop/start are both in scope below.
- [ ] Run the [inventory collector job](https://go.documentation.sas.com/doc/en/sasadmincdc/v_080/calinventory/titlepage.htm) in scan mode on `viya-ns` before proceeding, and again (comparison mode) after the update, to validate the result.

## Deployment-note items relevant to this environment

- [ ] **Upgrade to PostgreSQL 17 (Crunchy 16→17).** Internal Crunchy Postgres, so this applies. Via DaC/`sas-orchestration`, skip the manual Kubernetes-command steps. Do manually: pgBackRest backup first, and note the `pg-storage` class is NFS-backed (`nfs-subdir-external-provisioner`) — SAS flags NFS as a *"potential PostgreSQL upgrade issue"*; decide now whether to accept that risk or move to block storage first. After update: verify `psql -c "select version()"` shows 17.x per cluster. _Source: [Deployment Notes, "Upgrade to PostgreSQL 17" / "PostgreSQL 17 Post-Upgrade Processing"](https://go.documentation.sas.com/doc/en/sasadmincdc/v_080/dplynotes/titlepage.htm)_
- [ ] **Verify OpenSearch is on 3.x.** Internal OpenDistro in use. This note repeats from 2026.03 — may already be done; re-verify: `kubectl get opendistrocluster -n viya-ns` → `UPGRADE-STATUS: up-to-date`, `SEARCH-ENGINE-VERSION: opensearch 3.x`. _Source: [Deployment Notes, "Ensure OpenSearch Successfully Upgraded to 3.x"](https://go.documentation.sas.com/doc/en/sasadmincdc/v_080/dplynotes/titlepage.htm)_
- [ ] **Revise `site-config/sas-pyconfig/change-configuration.yaml`.** Referenced directly in `kustomization.yaml`. See the concrete merge diff in `proposed-changes.md`. _Source: [Deployment Notes, "Revised SAS Configurator for Open Source Transformer"](https://go.documentation.sas.com/doc/en/sasadmincdc/v_080/dplynotes/titlepage.htm)_
- [ ] **CAS Backing Store now default.** No kustomization-file action (no reference to the old enable-backing-store transformer), but CAS disk cache is currently `emptyDir` — confirm CAS nodes have headroom for the new default backing store. _Source: [Deployment Notes, "CAS Backing Store Now the Default"](https://go.documentation.sas.com/doc/en/sasadmincdc/v_080/dplynotes/titlepage.htm)_
- [ ] **CAS REST API Authentication (Basic Auth retiring) — action needed.** Unconfirmed whether anything external calls CAS REST (not just the binary protocol) with Basic Auth. Before updating, check with integration owners and/or grep client code for CAS REST + Basic Auth usage. Then: if **yes**, either migrate those callers to OAuth tokens now, or add `sas-bases/overlays/sas-programming-environment/enable-admin-script-access.yaml` to `transformers` and set `cas.ALLOWRESTBASICAUTH=true` via Environment Manager as a temporary bridge. If **no**, no action needed beyond the CAS restart below. _Source: [Deployment Notes, "CAS REST API Authentication"](https://go.documentation.sas.com/doc/en/sasadmincdc/v_080/dplynotes/titlepage.htm)_
- [ ] **Restart CAS servers after the update.** No `cas-auto-restart.yaml`/state transfer in use, so: `kubectl -n viya-ns delete pods -l app.kubernetes.io/managed-by=sas-cas-operator` (same command as the CAS REST Basic Auth note's Step 5 — don't run it twice). Outage-causing, plan the window. _Source: [Deployment Notes, "Update CAS Servers" / "CAS REST API Authentication"](https://go.documentation.sas.com/doc/en/sasadmincdc/v_080/dplynotes/titlepage.htm)_
- [ ] **(Optional, no action required)** SAS Certframe can now self-generate its RSA key pair for JWT/SAML signing. Keep using the existing Consul-stored key unless opting in (requires a full outage).

## Items reviewed and determined not applicable
- **AWS + FIPS** — _not applicable: Azure/AKS, internal Postgres, not AWS RDS._
- **Revised `database-transformer.yaml`** — _not applicable: internal Postgres, note explicitly skips this case._
- **Revised Container Security Transformer File** — _not applicable: `container-security/configmap-inputs.yaml` not referenced anywhere._
- **Removal of Process Orchestration / internal Apache Airflow** — _not applicable: no `airflow` string in kustomization.yaml or site-config, no such pods._
- **SAS Detection Architecture — Password Properties Moved to Secrets** — _not applicable: no `site-config/sas-detection` directory (SAS's own self-check)._
- **SAS Model Repository — New Security Context Constraint** — _not applicable: OpenShift-only note; this is AKS._
- **SAS/ACCESS to Redshift/Greenplum/SQL Server (`odbc.ini`) and PROC ACCELERATOR + Azure Synapse** — _not applicable, confirmed both by the user and by direct inspection of `site-config/data-access/sas-access.properties`: `ODBCINI` path is set, but the Greenplum section is fully commented out and no Redshift or SQL Server section exists at all._
- **Mirror registry update step** — _not applicable: confirmed no mirror registry in use._
- **FERMI Redis topology change** — _not applicable: no Risk-solution/FERMI pods or references; self-check if certainty is wanted: `kubectl get statefulset sas-fermi-redis-server -n viya-ns` → expect `NotFound`._

## Housekeeping (not update-related, found while reviewing)
- `site-config/backup/sas-scheduled-backup-job-change-default-backup-transformer.yaml` (Friday 18:00 schedule) isn't referenced anywhere in `kustomization.yaml` — the schedule actually in effect comes from `sas-backup-config.env`'s `scheduleJob=30 18 * * 4` (Thursday 18:00) via the SAS base `ReplacementTransformer`. The orphaned file is harmless but worth deleting or reconciling so the next person isn't misled about which day backups run.

## Risk callout
**High risk / outage-causing:** PostgreSQL 16→17 upgrade (not idempotent — don't retry on failure, contact SAS Support instead), CAS server restart, CAS REST Basic Auth retirement if anything depends on it. **Confirm a current backup and Consul snapshot before proceeding.**
