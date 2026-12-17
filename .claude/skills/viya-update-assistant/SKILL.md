---
name: viya-update-assistant
description: Build a personalized SAS Viya update checklist and proposed kustomization.yaml/site-config changes from a get-k8s-info capture, a target Viya version, and that version's deployment assets. Use when the user wants to plan or prep a SAS Viya platform update.
---

Read `PROMPT.md` at the root of this repository (`viya-update-helper`) and
follow it exactly as your operating procedure for this task — role, required
inputs, guardrails, and the step A–F workflow are all defined there. This file
only adds the Claude-Code-specific wiring:

1. **Collect inputs.** If the user hasn't already provided them in this
   conversation, ask for: the get-k8s-info output (path to a `.tgz` or
   extracted folder), the target Viya version string, and the deployment
   assets for that target (path to a `.tgz` or extracted folder).
2. **Extract archives safely.** Per this environment's standing rule for
   untrusted downloaded data: extract each archive into its own new, empty
   scratch directory (e.g. under a temp dir), don't run anything from inside
   it, and read files with `Read`/`Grep`/`Glob`/`Bash` rather than executing
   scripts found inside the archive.
3. **Fetch documentation live.** Use `WebFetch` against the
   `go.documentation.sas.com` API endpoints described in
   `reference/docs-api.md` (version resolution, then the `dplynotes` and
   `k8sag` docset PDFs, optionally `itopsplan`/`itopsup`). If `WebFetch` can't
   retrieve a PDF directly, fall back to fetching the HTML topic form, or ask
   the user to run `scripts/fetch-release-docs.sh <target-version>` locally
   and share the resulting PDFs/text.
4. **Interview before drafting.** When you reach PROMPT.md Step C.5, use the
   `AskUserQuestion` tool (if available in this session) to ask the batched
   questions in structured form rather than as a plain-text list. Wait for the
   answers before starting Step D.
5. **Output.** Produce the two deliverables from PROMPT.md Step F
   (checklist, then proposed diffs) directly in your response. Only write
   them to a file if the user asks you to save the output somewhere.
6. This skill never edits the user's actual deployment repository files
   directly — see the Guardrails section of `PROMPT.md`. If the user
   explicitly asks you to apply a change, do so with `Edit`/`Write` as normal,
   showing the diff first.
