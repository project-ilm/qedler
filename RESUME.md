# RESUME — generated state, do not hand-edit

`ops/resume.sh` wrote this from the live tree. Regenerate rather than trust it.
Generated 2026-07-26T03:01:08Z · HEAD `5645130` on `main`

## Read this first

1. `ops/contract.json` — the rules, machine-readable, with a check id each.
2. `bash ops/verify.sh` — tells you whether the repo currently satisfies them.
3. This file — what is actually here.

Do not write a design document for anything below. Retrieve it, then extend it.

## Contract status
```
contract 2.0.0 — 5645130
    ok    C1-manifest-verifies   18 files verify
   FAIL   C2-manifest-complete   18 absent, e.g. AXIOMS.md CITATION.cff LICENSE 
    ok    C3-receipt-per-commit  attested from the first receipt onward (1 older commits predate Candor)
    ok    C4-receipt-schema      0 receipts conform
    ok    C5-proofs-immutable    every archived manifest keeps its .ots
    ok    C6-copyright           line present; affiliation clean

CONTRACT VIOLATED — 1 of 6 checks failing
```

## Declared version
- DOI: null

## What is present (grep census — the antidote to reinventing shipped code)

| capability | marker | present |
|---|---|---|

## Attestation chain

- receipts: 0 (0 stamped)
- newest: 
- archived manifests: 0

## Last five commits
```
5645130 2026-07-26 seed: QEDLER v0.1 — thesis, axioms, status register, predictions, posters
```

## How to change anything here

Source the gate; never hand-roll one:

```sh
. ops/candor.sh
# ... make your edits ...
candor_push "summary line"   # gate -> commit -> receipt -> stamp -> reseal -> verify -> push
```

`candor_push` will refuse to push if `ops/verify.sh` fails. That is deliberate:
the seal cannot be forgotten because the function that pushes is the function that seals.

© 1993–2026 Abhishek Choudhary. All rights reserved. AyeAI.
