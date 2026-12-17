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
| `calinventory` | SAS Viya Platform: Inventory                                   | inventory collector CronJob (scan/comparison reports) — always recommend running this before an update, see PROMPT.md Step D |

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

## 4. Stable whole-book landing page (for citation links)

```
https://go.documentation.sas.com/doc/en/{collection}/{version}/{docsetId}/titlepage.htm
```

Confirmed 200 for every docset/version combination tried (`dplynotes`, `k8sag`,
`calinventory`, all under `v_080`) — and confirmed this isn't just a SPA
fallback serving 200 for anything: a bogus topic path and a bogus docset id
both correctly 404 under the same collection/version. This is the link to use
whenever PROMPT.md asks you to cite a source with a "working link" and you
don't have a specific, confirmed topic URL — it always resolves to the right
book, at the right version, with zero guessing.

## Fallback: single-topic HTML pages

The human-facing URL pattern (what you get from "copy link" in the doc site)
is:

```
https://go.documentation.sas.com/doc/en/{collection}/{version}/{docsetId}/{topicId}.htm
```

e.g. `https://go.documentation.sas.com/doc/en/sasadmincdc/v_080/dplynotes/p1mz08ti98whkin0zeliogfhf5m8.htm`.
This works (confirmed 200), but `{topicId}` is an opaque hash with no derivable
relationship to the topic title or section number — it **cannot be
guessed or pattern-matched** from a heading alone, and it can also shift
between releases. Only use a `{topicId}` link if you've actually obtained it
(the user handed it to you, or you fetched/browsed the page yourself and
confirmed it resolves) — never fabricate one. Otherwise use the `titlepage.htm`
pattern above.
