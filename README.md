# Viya Update Helper

Turns the manual "read all the SAS Viya deployment notes and match them to my
environment" process into a personalized, AI-driven update plan: a checklist
built specifically for your deployment, plus proposed `kustomization.yaml` /
site-config changes to carry it to the target version.

## Why

Today, updating SAS Viya means:

1. Reading the full [Deployment Notes](https://go.documentation.sas.com/doc/en/sasadmincdc/v_080/dplynotes/p1mz08ti98whkin0zeliogfhf5m8.htm)
   for every version between your current one and the target, and manually
   figuring out which entries apply to your environment.
2. Working through SAS's generic
   [Pre-Update Checklist](https://go.documentation.sas.com/doc/en/sasadmincdc/v_080/k8sag/p1sv25bpu9fl2xn1ecj5j89dxubt.htm)
   by hand.
3. Figuring out, yourself, what that means for your actual
   `kustomization.yaml` and `site-config/`.

This repo packages an AI agent that does steps 1–3 for you, given three
inputs: your `get-k8s-info` output, the version you're updating to, and the
deployment assets for that version.

## Use it

**[`PROMPT.md`](PROMPT.md)** is the whole thing — a portable instruction set
you can hand to any AI assistant with file access (and ideally web/fetch
access). Give it:

1. Your `get-k8s-info` output (archive or extracted folder). Don't have the
   script? It's at
   [sascommunities/technical-support-code](https://github.com/sascommunities/technical-support-code/tree/main/fact-gathering/get-k8s-info-vk).
2. The Viya version you want to update to (e.g. `2026.10`).
3. The deployment assets archive/folder for that version.
4. Answers to whatever clarifying questions it asks.

It will fetch the right version of SAS's Deployment Notes and Pre-Update
Checklist, filter the notes down to what's actually relevant to your
environment, interview you about anything it can't resolve on its own, and
hand back a personalized checklist plus proposed YAML diffs — see
[`PROMPT.md`](PROMPT.md) for the exact workflow, output format, and
guardrails (it proposes changes, it never silently edits your files).

See [`examples/sample-run/`](examples/sample-run/) for a real, unedited run's
output, including the interview.

### In Claude Code

A thin wrapper at
[`.claude/skills/viya-update-assistant/SKILL.md`](.claude/skills/viya-update-assistant/SKILL.md)
runs this as a skill (`/viya-update-assistant` once this repo is on your
`CLAUDE.md`/skills path) — it just points Claude Code at `PROMPT.md` and adds
tool-specific wiring (archive extraction, `WebFetch`).

### With another AI (Copilot, ChatGPT, Gemini, etc.)

Paste the contents of `PROMPT.md` as your system/first message, then provide
the three inputs above. If your assistant can't browse the web, run
[`scripts/fetch-release-docs.sh`](scripts/fetch-release-docs.sh) yourself
first and hand it the resulting PDFs instead (see below).

## Fetching the docs yourself

```bash
./scripts/fetch-release-docs.sh 2026.10
```

Downloads the Deployment Notes and Updating Software Tasks (which contains
the Pre-Update Checklist) as PDFs for the given target version, using SAS's
documentation API — see [`reference/docs-api.md`](reference/docs-api.md) for
how that API works and why it's preferred over scraping individual doc pages.

## Repo layout

```
PROMPT.md                              the portable instruction set (start here)
.claude/skills/viya-update-assistant/  Claude Code wrapper around PROMPT.md
reference/docs-api.md                  the SAS documentation.sas.com API, verified
reference/input-glossary.md            where to find what, inside get-k8s-info output
scripts/fetch-release-docs.sh          downloads release docs as PDFs via the API
examples/sample-run/                   a real run's output, interview included
```
