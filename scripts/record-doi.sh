#!/usr/bin/env bash
# Record a minted DOI into every place it must appear, from ONE source value.
# Usage: bash scripts/record-doi.sh 10.5281/zenodo.NNNNNNNN [concept-doi]
#
# Hardened per the transeg rung-5 defect: the old gate used [0-9]* which matches ZERO
# digits, so a truncated "10.5281/zenodo." passed and a placeholder survived while the
# script exited 0. Here the exit code reflects the STATE OF THE TREE, not that the
# script ran.
# © 1993–2026 Abhishek Choudhary. All rights reserved.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

DOI_RE='^10\.5281/zenodo\.[0-9]{6,}$'
DOI="${1:-}"
CONCEPT="${2:-$DOI}"

[ -n "$DOI" ] || { echo "record-doi: no DOI given" >&2; exit 2; }
[[ "$DOI" =~ $DOI_RE ]] || { echo "record-doi: refusing malformed DOI '$DOI'" >&2; exit 2; }
[[ "$CONCEPT" =~ $DOI_RE ]] || { echo "record-doi: refusing malformed concept DOI '$CONCEPT'" >&2; exit 2; }

python3 - "$DOI" "$CONCEPT" <<'PY'
import json, sys, pathlib
doi, concept = sys.argv[1], sys.argv[2]

p = pathlib.Path("ops/RELEASE.json"); r = json.loads(p.read_text())
r["concept_doi"] = concept
r["mint_mode"] = "newversion"
r["concept_doi_note"] = ("Concept DOI now recorded. Every subsequent release MUST use "
                         "`misty newversion` against it. Publishing again would split the lineage.")
p.write_text(json.dumps(r, indent=2, ensure_ascii=False) + "\n")

p = pathlib.Path("metadata/misty.json"); m = json.loads(p.read_text())
m["doi"] = doi
m["concept_doi"] = concept
p.write_text(json.dumps(m, indent=2, ensure_ascii=False) + "\n")

p = pathlib.Path("CITATION.cff"); t = p.read_text()
if "\ndoi:" not in t:
    t = t.replace('version: "0.1.0"', 'version: "0.1.0"\ndoi: "%s"' % doi, 1)
p.write_text(t)
print("recorded:", doi, "concept:", concept)
PY

# --- POSTCONDITION: assert the tree is actually correct now -------------------
rc=0
grep -q "$DOI" metadata/misty.json || { echo "POSTCONDITION FAIL: DOI absent from metadata/misty.json" >&2; rc=1; }
grep -q "$DOI" CITATION.cff        || { echo "POSTCONDITION FAIL: DOI absent from CITATION.cff" >&2; rc=1; }
grep -q "$CONCEPT" ops/RELEASE.json || { echo "POSTCONDITION FAIL: concept DOI absent from ops/RELEASE.json" >&2; rc=1; }
if grep -rqE '10\.5281/zenodo\.([0-9]{0,5})?($|[^0-9])' --include='*.md' --include='*.json' --include='*.cff' . 2>/dev/null; then
  echo "POSTCONDITION FAIL: a truncated DOI remains in the tree" >&2; rc=1
fi
if grep -rqE 'ZENODO-DOI-PENDING|TODO-DOI' --include='*.md' --include='*.json' --include='*.cff' . 2>/dev/null; then
  echo "POSTCONDITION FAIL: a placeholder remains in the tree" >&2; rc=1
fi
[ $rc -eq 0 ] && echo "POSTCONDITION OK"
exit $rc
