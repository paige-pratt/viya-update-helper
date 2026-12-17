---
marp: true
theme: default
paginate: true
---

# SAS Viya Update Assistant

Turning generic update docs into a personalized update plan

---

## The problem today

Updating SAS Viya means, by hand:

1. Reading the full **Deployment Notes** for every version between current and target
2. Working through SAS's generic **Pre-Update Checklist**
3. Figuring out what any of it means for *your* `kustomization.yaml` / `site-config/`

Time-consuming, easy to miss something that doesn't obviously apply — or miss something that does.

---

## What this tool does

Give it:

- Your `get-k8s-info` output (current environment)
- The Viya version you're updating to
- The deployment assets for that target version

It gives back:

- A **personalized checklist** — only what applies to your environment, cited
- **Proposed diffs** for `kustomization.yaml` / `site-config/` changes

Nothing is applied for you — diffs only, you review and apply.

---

## How it works, briefly

1. **Read your environment** — parse get-k8s-info (version, k8s, CAS/Postgres mode, ingress, every customization file)
2. **Fetch the right docs** — resolves target version via SAS's doc API, pulls just the relevant Deployment Notes chapter
3. **Filter notes against your environment** — relevant / not applicable / needs confirmation
4. **Interview you** — one batched round of questions for anything it can't resolve alone
5. **Produce the two deliverables** — checklist + diffs, each citing its source

---

## Guardrails

- **Propose, don't apply** — always diffs/snippets, never silent file edits
- **Cite sources** — every item traces back to a specific deployment note or observed config
- **Ask, don't guess** — unknowns get batched into one upfront interview, not buried in the output
- **Flag high-risk items** — major version bumps, CRD changes, storage/auth changes called out distinctly
- **Always reminds you to back up** first

---

## How to use it

**In Claude Code:** it's a skill — just point it at your inputs and it runs `PROMPT.md` end to end, with archive extraction and web fetch wired in.

**With any other AI:** paste `PROMPT.md` as the system/first message, then provide the three inputs. No browsing? Run `scripts/fetch-release-docs.sh <version>` yourself and hand over the PDFs.

---

## See it in action

`examples/sample-run/` has a real, unedited run:

- `sample-environment/` + `sas-bases-sample.tgz` as inputs (LTS 2026.03 → LTS 2026.09)
- The actual interview questions it asked
- The resulting checklist and proposed diffs

Start here if you want to see the output shape before running it yourself.

---

## Try it

Repo: `viya-update-helper` (private, `Tucker-Thames_sasinst`)

- `PROMPT.md` — the whole instruction set, start here
- `README.md` — overview and quick start
- `examples/sample-run/` — a worked example
