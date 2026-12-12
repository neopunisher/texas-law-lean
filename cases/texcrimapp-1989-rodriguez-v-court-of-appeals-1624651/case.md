# Rodriguez v. Court of Appeals, Eighth Supreme Judicial District

- Court: Court of Criminal Appeals of Texas (en banc), No. 70000
- Decided: 5 April 1989 (769 S.W.2d 554)
- CourtListener cluster: 1624651
- Block: `TxLaw.Rules.CR.HabeasCorpus`

## Facts (from the opinion)

Rodriguez was convicted of felony theft on 14 January 1987 and given five years
probation and a fine. He perfected an appeal but filed the record late, and the
Eighth Court of Appeals dismissed the appeal on 20 May 1987. The district court
then, on habeas corpus, granted him an out-of-time appeal. The Court of Appeals
refused to proceed, holding that a post-conviction writ had to be returnable to
the Court of Criminal Appeals under art. 11.07, so the district court had no
jurisdiction. Probation had not been revoked.

## What the court decided

Art. 11.07 does not reach a probationer whose probation has not been revoked;
the district court had habeas jurisdiction (Tex. Const. art. V, § 8; arts.
11.05 and 11.09) and mandamus would issue to the Court of Appeals.

> "Thus, applicant in this cause, having been placed on probation which has not been revoked, cannot seek habeas corpus relief from this Court under Art. 11.07, supra."

## Formalization notes

- Governing date: the habeas application in the district court. The day is not
  given (after 20 May 1987, before this decision); 1 January 1988 stands in.
- `disposition := .communitySupervision`; `appealOpen := false` (the appeal had
  been dismissed). `inCustody := false`: probation is restraint (art. 11.22),
  as the opinion says, but not the "confinement" the field asks about. It does
  not change the result: the article is tested first.
- The block answers `art11072`. Art. 11.072 did not exist in 1989 (the block's
  docstring says so); the claim only says the article is not 11.07.
- "District court" is entered as the forum `convictingCourt`.
- Not modelled: the mandamus standard, and arts. 11.05 and 11.09.
- The forum and article claims are reported *stale*: `vehicle` and
  `mayGrantRelief` take no day. They hold under today's text, and the text the
  court applied, art. 11.07, § 3, said the same about the Court of Criminal
  Appeals' exclusive authority over final felony convictions (a probationer's was
  not final).
