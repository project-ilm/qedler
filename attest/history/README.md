# Archived manifests

Each rotated `MANIFEST.sha256` is archived here with its OpenTimestamps proof.

`20260726T030132Z-MANIFEST.sha256` is the exception: it archives the manifest that
existed BEFORE Candor was installed in this repository, so no proof existed at
rotation time. `candor_reseal` copies a `.ots` only when one is already present, which
means the first reseal in any repository necessarily leaves a proofless archive and C5
then fails permanently.

That archive was stamped retroactively during the repair. An OpenTimestamps proof
asserts only that the data existed no later than the moment of stamping, so a
retroactive stamp claims nothing false — but the proof time is the repair time, not
the rotation time, and that is recorded here rather than left to be misread.

The underlying gap belongs to the bundle, not to this repository: `candor_reseal`
should either stamp the outgoing manifest before archiving it, or skip archiving a
manifest that has no proof, or C5 should derive a protocol boundary the way C3 does.

© 1993–2026 Abhishek Choudhary. All rights reserved.
