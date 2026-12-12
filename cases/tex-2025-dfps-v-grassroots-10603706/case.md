# Texas Department of Family and Protective Services v. Grassroots Leadership, Inc.

- Court: Supreme Court of Texas
- Docket: 23-0192
- Decided: 30 May 2025
- CourtListener cluster: 10603706
- Block: `TxLaw.Rules.CN.BillOfRightsAndProperty` (art. I § 13 and art. II § 1: `justiciable`)

## Facts (from the opinion)

Detained mothers, for themselves and their children, sued to invalidate a
department rule licensing two family detention facilities. The Court had held
in 2022 that they had standing. Long before the challenge reached the court of
appeals, all of the mothers and children had been released. The court of
appeals held the claims moot but, under a "public-interest exception", decided
the merits and held the rule invalid.

## What the court held

Reversed, the judgments below vacated, and the case dismissed for lack of
jurisdiction. The Constitution allows no decision of a moot case.

> "There is no such thing as a public-interest exception to mootness in Texas."

Results checked:

1. The suit is not justiciable once the plaintiffs have been released.
2. The court of appeals' decision of the merits is rejected.

## Formalization notes

- Injury and traceability are taken as true (the 2022 standing holding).
- `disputeStillLive := false` and `judgmentWouldRemedy := false` rest on the
  release of every individual plaintiff: a declaration about the rule could no
  longer affect them. The court also held that the "capable of repetition"
  doctrine does not save the claims; the block does not model that doctrine, so
  this is taken into the two fields.
- What the test shows: `justiciable` has no public-interest exception, which is
  the point the court of appeals got wrong. It does not test mootness itself.
- Not legal advice.
