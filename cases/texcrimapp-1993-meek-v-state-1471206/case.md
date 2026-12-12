# Meek v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 7 April 1993 (on petition for discretionary review)
- CourtListener cluster: 1471206
- Block: `TxLaw.Rules.CR.PleasAndWaivers`

## Facts (from the opinion)

Felony theft, tried to the court on a plea of not guilty; punished under
Penal Code § 12.44(a). The judgment recites a jury waiver. After a remand to
settle the record, the trial court found that the clerk's file held no written
waiver; the prosecutor had signed the usual form but could not say the
defendant and counsel had; the defendant testified that he did not sign. He
knew he was being tried without a jury and did not object.

## What the court decided

Reversed and remanded to the trial court: the recital was overcome, and the
failure to get a written waiver was not open to harm analysis. The court of
appeals had affirmed on the presumption that the recital was correct.

> "application of a harmless error analysis in the instant context is “perverse and inappropriate”"

## Formalization notes

- Governing date: the trial. Not given (the appeal is numbered 1990); 1 June
  1990 stands in.
- `inWriting := false` is the trial court's finding, which the CCA accepted
  over the judgment's recital. `saidInCourt := false`: the opinion reports no
  statement by the defendant in court giving up a jury.
- `stateAgreed` and the other fields keep their defaults (the prosecutor signed
  the form).
- With no express waiver at all, `waiverReversed` answers from its
  no-express-waiver branch (built from Rios, 2022), not from the branch for
  Meek's rule. The result is the same.
- Salinas (1998) says Cain overruled Meek's no-harm-analysis holding; the block
  dates that change at 18 June 1997.
