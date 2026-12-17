# SAS documentation site API (verified)

These endpoints back Step B of [PROMPT.md](../PROMPT.md). Verified live against
`sasadmincdc` (SAS Viya Platform Administration) on 2026-12-03. Host must be
`go.documentation.sas.com` — the bare `documentation.sas.com` host serves the
HTML site but 404s on these API paths.

## 1. List every published version of a collection

```
GET https://go.documentation.sas.com/api/collections/{collection}/versions
```

Returns an array, newest first:

```json
[
  {"name":"sasadmincdc","version":"v_081","versionGroup":"Viya4","softwareVersion":"2026.10","lts":false,"supportedInd":true,...},
  {"name":"sasadmincdc","version":"v_080","versionGroup":"Viya4","softwareVersion":"2026.09","lts":true,"supportedInd":true,...},
  ...
]
```

Use this to resolve a user-supplied target version string (e.g. `"2026.10"`,
matched against `softwareVersion`) to the version code SAS uses in doc paths
(e.g. `"v_081"`). This is the authoritative mapping — don't hand-derive it
from an anchor + monthly-increment formula. `lts` tells you if it's a
Long-Term Support release; `supportedInd` tells you if it's still in standard
support (relevant to the checklist's Limited Support branch).

## 2. List the docsets (books) in a collection version

```
GET https://go.documentation.sas.com/api/collections/{collection}/{version}/docsets
```

Returns `{"language":"en","docsets":[{"id":"...","version":"v_0NN","title":{"short":"...","medium":"...","long":"..."},...}, ...]}`.
Each docset has its *own* independent version/iteration counter — don't
confuse a docset's own `version` field with the collection version in the URL.

Relevant docset ids inside `sasadmincdc` (confirmed present as of this
writing):

| docset id    | title                                                          | contains |
|--------------|-----------------------------------------------------------------|----------|
| `dplynotes`  | SAS Viya Platform: Deployment Notes                              | per-release breaking changes |
| `k8sag`      | SAS Viya Platform Operations: Updating Software Tasks            | **Pre-update Checklist** (ch. 1) + update procedure |
| `itopsplan`  | Upcoming Critical Changes for SAS Viya Platform                  | forward-looking warnings |
| `itopsup`    | SAS Viya Platform Operations: Versions in Standard Support and Update Paths | k8s/tooling support matrix |

Docset ids are stable across collection versions (they're the book, not the
release) — only their content and their own internal `version` changes
release to release.

## 3. Download a docset as PDF

```
GET https://go.documentation.sas.com/api/collections/{collection}/{version}/docsets/{docsetId}/content/{docsetId}.pdf?locale=en
```

Returns `application/pdf` directly, full book, no auth required. Preferred
over scraping individual `.htm` topic pages: topic hash IDs in URLs like
`.../dplynotes/p1mz08ti98whkin0zeliogfhf5m8.htm` are not guaranteed stable
across releases, but the docset-level PDF endpoint is.

Example (verified 2026-12-03):

```bash
curl -sS -o dplynotes_v080.pdf \
  "https://go.documentation.sas.com/api/collections/sasadmincdc/v_080/docsets/dplynotes/content/dplynotes.pdf?locale=en"
# -> 200, application/pdf, ~3.6MB

curl -sS -o k8sag_v080.pdf \
  "https://go.documentation.sas.com/api/collections/sasadmincdc/v_080/docsets/k8sag/content/k8sag.pdf?locale=en"
# -> 200, application/pdf, ~0.5MB, contains "Pre-update Checklist" / "Complete the Checklist"
```

## Fallback: single-topic HTML pages

The human-facing URL pattern (what you get from "copy link" in the doc site)
is:

```
https://go.documentation.sas.com/doc/en/{collection}/{version}/{docsetId}/{topicId}.htm
```

e.g. `https://go.documentation.sas.com/doc/en/sasadmincdc/v_080/dplynotes/p1mz08ti98whkin0zeliogfhf5m8.htm`.
This works (confirmed 200), but `{topicId}` can shift between releases, and a
single topic page won't give you the whole book. Prefer the PDF API above;
use this form only if the user hands you a specific link to open.
