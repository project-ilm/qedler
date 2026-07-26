# Pre-Candor intent records

These files record typed assertions made by `seed_qedler.sh` BEFORE the governance
bundle was installed in this repository. They are honest records of intents that were
actually given at the terminal, but they do not satisfy the Candor receipt schema
(in-toto Statement v1) because the seed script hand-rolled them instead of calling
`candor_receipt`.

They are kept here rather than deleted, and kept OUT of `attest/receipts/` rather than
rewritten, because:

- deleting them would discard a true record of an authorisation that was given;
- rewriting them into conforming receipts would fabricate schema fields that were
  never captured at the time, which is exactly what the contract exists to prevent.

They are exempt from check C4 by declaration, on the same principle by which C3 exempts
commits older than the first receipt: they predate the protocol in this repository.

Every gate from the repair commit onward uses `candor_receipt` and lands in
`attest/receipts/`.

© 1993–2026 Abhishek Choudhary. All rights reserved.
