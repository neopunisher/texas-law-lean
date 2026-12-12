# Davis v. State

- Court: Court of Criminal Appeals of Texas (en banc), No. 1212-89
- Decided: 12 January 1994 (870 S.W.2d 43)
- CourtListener cluster: 1496323
- Block: `TxLaw.Rules.CR.PleasAndWaivers` (art. 44.02 and the bargained appeal)

## Facts (from the opinion)

Davis pleaded nolo contendere to aggravated possession of amphetamine and got the
seven years the prosecutor recommended and she agreed to. The trial court had
permitted her to appeal its ruling on a pretrial suppression motion. She filed
only a "general" notice of appeal. The Fort Worth Court of Appeals held the
suppression point waived but reached sufficiency of the evidence and found the
evidence insufficient.

## What the court decided

The general notice gave no jurisdiction to review sufficiency (a
nonjurisdictional defect) or the suppression ruling. Judgment of the Court of
Appeals reversed, appeal dismissed.

> "failed to confer jurisdiction on the Court of Appeals to review appellant's sufficiency claim"

## Formalization notes

- Governing date: the appeal; the plea and notice days are not given, 1 January
  1989 stands in (the Court of Appeals decided in 1989).
- Sufficiency point: `pretrialWrittenMotion := false` (it was raised by no
  pretrial motion) and `permissionGiven := false` (the permission was for the
  suppression ruling).
- Not formalized: the suppression point. The block would let it be appealed
  (written pretrial motion, permission given); the court dismissed it because the
  notice did not say so (former Tex. R. App. P. 40(b)(1)). The block does not
  model what a notice of appeal must recite, so no claim is made. Nor does it
  model the refusal to allow a late amended notice.
- The claims are reported *stale*: `needsPermission` takes no day. The court
  quotes the then art. 44.02 proviso, whose limit on a bargained appeal is what
  the block computes.
