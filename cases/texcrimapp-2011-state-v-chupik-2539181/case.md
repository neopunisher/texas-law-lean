# State v. Chupik

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0960-10
- Decided: 15 June 2011 (343 S.W.3d 144)
- CourtListener cluster: 2539181
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 44.01). The sample lists
  the case under art. 1.15, which the opinion mentions only as history;
  `PleasAndWaivers` was looked at and dropped.

## Facts (from the opinion)

Chupik was charged by information with DWI (stop on 11 December 2008). The
trial court granted his pretrial motion to suppress his answers after the HGN
test and concluded the evidence was not of substantial importance. The State
appealed under art. 44.01(a)(5), with the Travis County Attorney's
certification that the appeal was not for delay and the evidence was of
substantial importance. The court of appeals held the appeal presented nothing
for review because the record did not show any suppressed evidence.

## What the court held

Reversed. The record need not reflect the suppressed evidence; the
certification is enough.

> "It is sufficient that the prosecuting attorney certifies that the suppressed evidence is of substantial importance in the case."

Results checked:

1. The State may appeal the order.
2. Rejected: it may not, for want of the suppressed evidence in the record (or
   because the trial court found it unimportant).

## Formalization notes

- The dates of the order and of the notice are not given. 1 June 2009 and
  10 June 2009 stand in; timeliness was not in dispute.
- A signed written order is assumed (the trial court made written findings).
  Jeopardy had not attached (pretrial, no plea).
- The block has no field for what the record shows or for the trial court's view
  of importance, which is the rule of this case (its `Notice.certified`
  docstring cites it). The test is that certification is what the answer turns
  on: without it the block says no.
- The court of appeals' holding was that nothing was presented for review;
  the rejected statement is its effect in the block's terms.
- Not legal advice.
