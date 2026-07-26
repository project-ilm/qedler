# RESUME — generated state, do not hand-edit

`ops/resume.sh` wrote this from the live tree. Regenerate rather than trust it.
Generated 2026-07-26T03:01:35Z · HEAD `e7978c6` on `main`

## Read this first

1. `ops/contract.json` — the rules, machine-readable, with a check id each.
2. `bash ops/verify.sh` — tells you whether the repo currently satisfies them.
3. This file — what is actually here.

Do not write a design document for anything below. Retrieve it, then extend it.

## Contract status
```
contract 2.0.0 — e7978c6
    ok    C1-manifest-verifies   24 files verify
   FAIL   C2-manifest-complete   25 absent, e.g. AXIOMS.md CITATION.cff CONTRACT.md 
    ok    C3-receipt-per-commit  attested from the first receipt onward (1 older commits predate Candor)
    ok    C4-receipt-schema      1 receipts conform
   FAIL   C5-proofs-immutable    proofless archives: 20260726T030132Z-MANIFEST.sha256
    ok    C6-copyright           line present; affiliation clean

CONTRACT VIOLATED — 2 of 6 checks failing
```

## Declared version
- DOI: null

## What is present (grep census — the antidote to reinventing shipped code)

| capability | marker | present |
|---|---|---|

## Attestation chain

- receipts: 1 (1 stamped)
- newest: 20260726T030130Z-PUSH.json
- archived manifests: 1

## Last five commits
```
e7978c6 2026-07-26 attest: Candor receipt + reseal [fcbdffa]
fcbdffa 2026-07-26 contract: executable rules, one-command resume, merged gate and seal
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
