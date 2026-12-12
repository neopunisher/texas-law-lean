# Jennings v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0261-09
- Decided: 27 January 2010 (302 S.W.3d 306)
- CourtListener cluster: 2004052
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment`

## Facts (from the opinion)

Jennings was indicted for burglary of a habitation with intent to commit
aggravated assault. The judge also submitted the lesser included offense of
burglary with intent to commit assault. The verdict form had no "not guilty"
line for the lesser offense. Nobody noticed, and she did not object. The jury
convicted her of the lesser offense. She complained first on appeal.

## What the court decided

The court of appeals held the complaint waived, a verdict form being no part of
the charge. The Court of Criminal Appeals reversed: the form is part of the
charge, so the unobjected error is reviewed under *Almanza* for egregious harm.
Remanded for that review.

> "All jury-charge errors, including errors in the verdict form, are cognizable on appeal under Almanza."

## Formalization notes

- The dates of the offense and trial are not given; 1 January 2007 stands in for
  the trial (the court of appeals decided in 2008). No result turns on the day.
- That the verdict form is part of the charge is **assumed, not tested**: no
  block computes it, and `Review` takes the charge to be erroneous.
- `defendantAskedForIt` and `favorsDefendant` are false (nobody noticed the
  omission, and a missing "not guilty" line cannot help her).
- `contested := true`: she was tried to a jury on guilt. The opinion does not
  describe her defense.
- Not modelled: the harm weighing itself, left to the court of appeals.

Not legal advice.
