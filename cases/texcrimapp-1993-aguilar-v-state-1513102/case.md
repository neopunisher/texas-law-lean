# Aguilar v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 358-91
- Decided: 20 January 1993 (846 S.W.2d 318)
- CourtListener cluster: 1513102
- Block: `TxLaw.Rules.CR.PleasAndWaivers`

## Facts (from the opinion)

Charged by information in January 1989 with DWI committed about 5 March 1988;
convicted by a jury in December 1989. The complaint under the information was
sworn on 16 January 1988, before the offense date, which made it invalid. No
pretrial motion to quash; first raised on appeal. The Court of Appeals reversed:
the defect was in the complaint, outside art. 1.14, and went to jurisdiction.

## What the court decided

Reversed and remanded. Presentment of the information vested jurisdiction
whatever the defect in the complaint, and complaint defects must be raised
before trial (art. 27.03).

> "Defects in complaints, such as the one here, must now be raised before trial pursuant to Article 27.03"

## Formalization notes

- `presented` 1 January 1989 and trial day 1 December 1989 stand for "January"
  and "December" 1989.
- The information itself accused him of DWI: `accusesPerson` and
  `offenseIdentifiable` are `true`.
- The defect is in the complaint, not on the face of the information, so no
  `ChargeDefect` fits exactly; `.form` is the nearest. From December 1985
  `forfeited` does not depend on the kind. The court put the pretrial
  requirement on art. 27.03 (and art. V, § 12), not on art. 1.14(b), so the
  forfeiture claim matches the result more than the reasoning.
