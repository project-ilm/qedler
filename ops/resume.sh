#!/usr/bin/env bash
# Generate RESUME.md — live state, never hand-edited. Regenerate rather than trust a copy.
# Overwritten by apply_contracts.sh if the central bundle is installed. That is expected.
# © 1993–2026 Abhishek Choudhary. All rights reserved.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

HEAD_SHA=$(git rev-parse --short HEAD 2>/dev/null || echo "not-a-git-tree")
VER=$(python3 -c 'import json;print(json.load(open("ops/RELEASE.json"))["version"])')
DOI=$(python3 -c 'import json;d=json.load(open("metadata/misty.json")).get("doi");print(d or "NOT MINTED")')
CONCEPT=$(python3 -c 'import json;d=json.load(open("ops/RELEASE.json")).get("concept_doi");print(d or "none — first mint uses publish")')
MODE=$(python3 -c 'import json;print(json.load(open("ops/RELEASE.json"))["mint_mode"])')

{
echo "# RESUME — qedler"
echo
echo "GENERATED $(date -u +%Y-%m-%dT%H:%M:%SZ). Do not hand-edit."
echo
echo "| field | value |"
echo "|---|---|"
echo "| HEAD | $HEAD_SHA |"
echo "| declared version | $VER |"
echo "| DOI | $DOI |"
echo "| concept DOI | $CONCEPT |"
echo "| next mint mode | $MODE |"
echo "| contract | $(bash ops/verify.sh >/dev/null 2>&1 && echo OK || echo FAILED) |"
echo
echo "## Status census — does this already exist?"
echo
echo '```'
printf 'PROVED rows        %s\n'       "$(grep -c '| PROVED |'       STATUS.md || true)"
printf 'ARCHITECTURE rows  %s\n'  "$(grep -c '| ARCHITECTURE |' STATUS.md || true)"
printf 'CONJECTURE rows    %s\n'    "$(grep -c '| CONJECTURE |'   STATUS.md || true)"
printf 'OPEN rows          %s\n'          "$(grep -c '| OPEN |'         STATUS.md || true)"
printf 'predictions        %s\n'        "$(grep -c '^| P[0-9]' PREDICTIONS.md || true)"
printf 'posters            %s\n'            "$(ls -1 posters/*.png 2>/dev/null | wc -l)"
echo '```'
echo
echo "## Last five commits"
echo
echo '```'
git log --oneline -5 2>/dev/null || echo "no git history"
echo '```'
echo
echo "© 1993–2026 Abhishek Choudhary. All rights reserved."
} > RESUME.md

echo "RESUME.md regenerated."
