#!/usr/bin/env bash
# Download the SAS Viya update-related documentation for one release as PDFs,
# using the documentation.sas.com docs API (see reference/docs-api.md).
#
# Usage:
#   ./fetch-release-docs.sh <target-version> [output-dir]
#
#   <target-version>  e.g. 2026.10  (matched against the API's softwareVersion)
#   [output-dir]       default: ./docs-<target-version>
#
# Requires: curl. Uses python3 if present for JSON parsing, else falls back to grep/sed.
set -euo pipefail

TARGET_VERSION="${1:-}"
if [[ -z "$TARGET_VERSION" ]]; then
  echo "Usage: $0 <target-version e.g. 2026.10> [output-dir]" >&2
  exit 1
fi
OUTDIR="${2:-docs-${TARGET_VERSION}}"

COLLECTION="sasadmincdc"
BASE="https://go.documentation.sas.com"
DOCSETS=(dplynotes k8sag itopsplan itopsup)

mkdir -p "$OUTDIR"

echo "Resolving doc version code for ${COLLECTION} ${TARGET_VERSION}..."
VERSIONS_JSON="$(curl -sS "${BASE}/api/collections/${COLLECTION}/versions")"

VERSION_CODE="$(
  printf '%s' "$VERSIONS_JSON" \
  | tr '{' '\n' \
  | grep "\"softwareVersion\":\"${TARGET_VERSION}\"" \
  | sed -n 's/.*"version":"\([^"]*\)".*/\1/p' \
  | head -n1
)"

if [[ -z "$VERSION_CODE" ]]; then
  echo "Error: could not find softwareVersion '${TARGET_VERSION}' in ${COLLECTION} versions list." >&2
  echo "Raw response saved to ${OUTDIR}/versions.json for inspection." >&2
  printf '%s' "$VERSIONS_JSON" > "${OUTDIR}/versions.json"
  exit 1
fi

echo "Target version '${TARGET_VERSION}' -> doc version code '${VERSION_CODE}'"
printf '%s' "$VERSIONS_JSON" > "${OUTDIR}/versions.json"

for DOCSET in "${DOCSETS[@]}"; do
  URL="${BASE}/api/collections/${COLLECTION}/${VERSION_CODE}/docsets/${DOCSET}/content/${DOCSET}.pdf?locale=en"
  OUT="${OUTDIR}/${DOCSET}.pdf"
  echo "Fetching ${DOCSET} -> ${OUT}"
  if ! curl -sS -f -o "$OUT" "$URL"; then
    echo "  warning: failed to fetch ${DOCSET} (it may not exist for this version) — skipping" >&2
    rm -f "$OUT"
  fi
done

echo
echo "Done. PDFs are in ${OUTDIR}/:"
echo "  dplynotes.pdf  - Deployment Notes"
echo "  k8sag.pdf      - Updating Software Tasks (includes the Pre-update Checklist)"
echo "  itopsplan.pdf  - Upcoming Critical Changes (optional context)"
echo "  itopsup.pdf    - Versions in Standard Support and Update Paths (optional context)"
echo
echo "Hand these PDFs to your AI assistant along with your get-k8s-info output"
echo "and the deployment assets for ${TARGET_VERSION}."
