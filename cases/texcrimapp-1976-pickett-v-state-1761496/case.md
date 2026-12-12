# Pickett v. State

- Court: Court of Criminal Appeals of Texas
- Docket: 52,631 and 52,632 (consolidated probation revocation appeals)
- Decided: 3 November 1976 (542 S.W.2d 868)
- CourtListener cluster: 1761496
- Blocks: `TxLaw.Rules.CR.JuryChargeAndPunishment` (art. 37.09)

## Facts (from the opinion)

In No. 52,632 Pickett was on probation for assault with intent to rob. The
State moved to revoke, alleging that on 14 February 1974 he committed attempted
burglary. The trial court found that he had committed burglary and revoked.
Officers answering a silent alarm saw him kneeling outside a glass door; he
wore gloves, carried a plastic bag, and fled. No property was missing.

## What the court decided

Burglary was not the violation alleged and is not included in it, so the trial
court should not have revoked on a finding of burglary. The evidence supported
attempted burglary, and the judgment was reformed to say so.

> "Obviously, burglary is not a lesser included offense of attempted burglary."

(No. 52,631 was reversed because its robbery indictment did not allege
ownership; no block models that.)

## Formalization notes

- Governing date: the alleged violation, 14 February 1974.
- Art. 37.09 is applied to a motion to revoke, as the court did by analogy.
- Burglary is stated as § 30.02(a)(1): entry without consent with intent to
  commit a felony or theft. The attempt is the same record with `attempt`.
  The mental state entered for both (`knowing`) does not matter to the result:
  only the `attempt` flag differs.
- Not claimed: that breaking the glass was "more than mere preparation". The
  block `PE.CulpabilityAndParties` has no decided pattern for it, so the only
  way to say it is `.other true`, which would be the court's own finding.
- The checker may mark the claims stale because the jury-charge block has other
  primary sections (art. 36.14) amended after 1974. Art. 37.09 itself is listed
  with no amendment after 1 January 1974.
