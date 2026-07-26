#!/usr/bin/env bash
# QEDLER repo-specific checks Q1-Q7. Named verify_repo.sh because the central
# bundle owns ops/verify.sh and overwrites it on every install.
# Runs from any directory; operates on the repository root containing this script.
# Exit code reflects the STATE OF THE TREE, not that the script ran.
# © 1993–2026 Abhishek Choudhary. All rights reserved.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

DOI_RE='10\.5281/zenodo\.[0-9]{6,}'
FAIL=0
JSON=0
[ "${1:-}" = "--json" ] && JSON=1
declare -a RESULTS=()

ok()   { RESULTS+=("PASS $1"); [ $JSON -eq 1 ] || printf '  \033[32mPASS\033[0m %s\n' "$1"; }
bad()  { RESULTS+=("FAIL $1 :: $2"); FAIL=1; [ $JSON -eq 1 ] || printf '  \033[31mFAIL\033[0m %s — %s\n' "$1" "$2"; }

# ---- Q1 required files -------------------------------------------------------
missing=""
for f in THESIS.md AXIOMS.md STATUS.md PREDICTIONS.md RELATED.md POSTERS.md README.md \
         LICENSE CITATION.cff metadata/misty.json ops/RELEASE.json doi/DEPOSIT.sha256; do
  [ -f "$f" ] || missing="$missing $f"
done
[ -z "$missing" ] && ok "Q1-required-files" || bad "Q1-required-files" "missing:$missing"

# ---- Q2 copyright line on every markdown ------------------------------------
badcr=""
while IFS= read -r f; do
  grep -qF '1993–2026 Abhishek Choudhary' "$f" || badcr="$badcr $f"
done < <(find . -name '*.md' -not -path './.git/*' -not -name 'RESUME.md')
[ -z "$badcr" ] && ok "Q2-copyright" || bad "Q2-copyright" "no copyright line:$badcr"

# ---- Q3 affiliation and forbidden strings -----------------------------------
if grep -q '"affiliation": "AyeAI"' metadata/misty.json \
   && grep -q '0009-0002-0684-8320' metadata/misty.json; then
  # ops/ carries the bundle's own rule text naming these strings, and attest/
  # carries the hostname candor records in every receipt. Exclude both.
  forb=""
  for s in "Independent Researcher" "kaivalyikagi.org" "ilm01-lin"; do
    if grep -rlF "$s" --include='*.md' --include='*.json' --include='*.cff' . 2>/dev/null \
       | grep -qv -e '^\./ops/' -e '^\./attest/'; then forb="$forb [$s]"; fi
  done
  [ -z "$forb" ] && ok "Q3-affiliation" || bad "Q3-affiliation" "forbidden string present:$forb"
else
  bad "Q3-affiliation" "AyeAI affiliation or ORCID absent from metadata/misty.json"
fi

# ---- Q4 no fabricated or truncated DOI --------------------------------------
# A DOI is either absent (pending) or a full valid Zenodo DOI. Nothing in between.
suspect="$(grep -rhoE '10\.5281/zenodo\.[0-9]*' --include='*.md' --include='*.json' --include='*.cff' . 2>/dev/null \
           | grep -vE "^$DOI_RE$" || true)"
if [ -n "$suspect" ]; then
  bad "Q4-doi-integrity" "truncated or malformed DOI: $(echo "$suspect" | sort -u | tr '\n' ' ')"
elif grep -rqE 'ZENODO-DOI-PENDING|TODO-DOI|XXXX' --include='*.md' --include='*.json' --include='*.cff' . 2>/dev/null; then
  bad "Q4-doi-integrity" "placeholder token present in tree"
else
  ok "Q4-doi-integrity"
fi

# ---- Q5 posters present and match the deposit digest ------------------------
if [ -f doi/DEPOSIT.sha256 ] && [ -s doi/DEPOSIT.sha256 ]; then
  if sha256sum -c doi/DEPOSIT.sha256 >/dev/null 2>&1; then
    n=$(ls -1 posters/*.png 2>/dev/null | wc -l)
    [ "$n" -eq 3 ] && ok "Q5-deposit-integrity" || bad "Q5-deposit-integrity" "expected 3 posters, found $n"
  else
    bad "Q5-deposit-integrity" "a deposit file does not match doi/DEPOSIT.sha256"
  fi
else
  bad "Q5-deposit-integrity" "doi/DEPOSIT.sha256 absent or empty"
fi

# ---- Q6 manifest verifies ---------------------------------------------------
if [ -f MANIFEST.sha256 ]; then
  sha256sum -c MANIFEST.sha256 >/dev/null 2>&1 \
    && ok "Q6-manifest" || bad "Q6-manifest" "MANIFEST.sha256 does not verify"
else
  bad "Q6-manifest" "MANIFEST.sha256 absent"
fi

# ---- Q7 no unlabelled target in the status register -------------------------
# Every table row in STATUS.md under a target section must carry exactly one label.
rows=$(awk -F'|' '/^\| / && NF>=4 && $2 !~ /^ *(Target|#|---)/ && $2 !~ /^ *:?-+/ {print}' STATUS.md \
       | grep -v 'Nearest existing tool' || true)
unlabelled=$(echo "$rows" | awk -F'|' 'NF>=4 { l=$3; gsub(/ /,"",l); if (l!="PROVED" && l!="ARCHITECTURE" && l!="CONJECTURE" && l!="OPEN") print $2 }' || true)
if [ -z "$(echo "$unlabelled" | tr -d '[:space:]')" ]; then
  ok "Q7-status-labelled"
else
  bad "Q7-status-labelled" "unlabelled target(s): $(echo "$unlabelled" | tr '\n' ';')"
fi

if [ $JSON -eq 1 ]; then
  printf '{"repo":"qedler","ok":%s,"checks":[' $([ $FAIL -eq 0 ] && echo true || echo false)
  first=1
  for r in "${RESULTS[@]}"; do
    st="${r%% *}"; rest="${r#* }"; id="${rest%% ::*}"; msg="${rest#*:: }"
    [ "$id" = "$msg" ] && msg=""
    [ $first -eq 1 ] || printf ','
    printf '{"id":"%s","status":"%s","detail":"%s"}' "$id" "$st" "$msg"
    first=0
  done
  printf ']}\n'
else
  [ $FAIL -eq 0 ] && echo "CONTRACT OK" || echo "CONTRACT FAILED"
fi
exit $FAIL
