# Input file glossary

Grounded in an actual `get-k8s-info` capture and deployment-assets archive.
Paths are relative to the archive root after extraction.

## get-k8s-info output

Script source (if you need to run it yourself):
[sascommunities/technical-support-code](https://github.com/sascommunities/technical-support-code/tree/main/fact-gathering/get-k8s-info-vk).

```
<root>/
├── assets/
│   ├── kustomization.yaml       <- THE current kustomization. Start here.
│   ├── site.yaml, sasdeployment.yaml
│   ├── sas-bases/                <- current (pre-update) SAS base content
│   └── site-config/              <- all user customizations. Read every file.
├── versions/
│   ├── <namespace>_cadence.txt            <- "VERSION Long-Term Support 2026.03 RELEASE ..." — current version, one line
│   ├── <namespace>_order.txt              <- order number
│   ├── <namespace>_license.txt            <- JSON incl. encrypted license blob; its "cadence" field is the ORIGINAL ORDER cadence, not current — don't use for "current version"
│   ├── kubernetes.txt                     <- client/server k8s version + kustomize version (YAML)
│   ├── ingress-nginx_ingress-controller-version.txt   <- image ref, only present if ingress-nginx is in use
│   ├── projectcontour_contour-version.txt             <- image ref, only present if Contour is in use
│   ├── monitoring_v4m-version.txt
│   └── nfs-client_nfs-provisioner-version.txt
├── reports/
│   ├── kviya-report_<namespace>.txt   <- BEST single summary: platform, region, k8s version, namespace, current Viya version, order, site number, license expiry, CAS mode, postgres mode, TLS mode, ingress controller, ingress cert source, storage classes, then node list + pod list
│   ├── backup-status_<namespace>.txt
│   ├── restore-status_<namespace>.txt
│   └── ingress-certificates.txt
├── performance/   <- per-node proc/cpu/mem/disk dumps. Large. Not needed for update planning.
├── kubernetes/    <- raw manifest/resource dumps by category. Only needed if a deployment note sends you looking for a specific resource.
├── iac-dac-files/
└── .get-k8s-info/ <- tool's own run metadata
```

Presence/absence of a `versions/<component>_*.txt` file tells you whether that
optional component is in use at all (e.g. no `ingress-nginx_*` file usually
means Contour is the ingress controller instead, or vice versa) — cross-check
against the kviya-report's "Ingress Controller:" line.

## Deployment assets archive (target version)

```
<root>/
└── sas-bases/   <- the ENTIRE new sas-bases tree for the target version. Nothing else.
```

This replaces the current `sas-bases/` wholesale. It never contains
`site-config/` — that's always the user's own, carried forward unchanged
unless a deployment note says otherwise (see PROMPT.md Step E).

## Current-version resolution priority

When determining "what version is this environment on right now," use, in
order:

1. `reports/kviya-report_<namespace>.txt` → `Version:` line
2. `versions/<namespace>_cadence.txt`
3. (last resort, and only for order/entitlement context, not current version) `versions/<namespace>_license.txt` → `cadence` field

These should agree on the cadence name (e.g. "Long-Term Support") but the
license file's version number is the order baseline and can legitimately lag
behind what's actually deployed.
