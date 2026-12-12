# Ex parte Reedy

- Court: Court of Criminal Appeals of Texas
- Decided: 29 April 2009
- CourtListener cluster: 1496219
- Block: `TxLaw.Rules.CR.PleasAndWaivers`

## Facts (from the opinion)

On 1 December 2004 the applicant pleaded guilty to capital murder for a life
sentence under an agreement: the State waived death and he waived art. 11.07 and
11.071 remedies. He later applied for habeas corpus, claiming among other things
that the indictment was "fundamentally defective". The indictment purports to be
a grand jury indictment, names him and alleges every element of capital murder;
he did not allege that any defect was raised in the trial court.

## What the court decided

The right to habeas corpus may be waived (art. 1.14(a)). The indictment claim is
not jurisdictional: a defect not raised in the trial court cannot support
post-conviction relief (art. 1.14(b)). All claims but one were waived; that one
was remanded.

> "He therefore fails to plead facts sufficient to remove himself from the statutory requirement that he challenge the indictment in the trial court"

## Formalization notes

- Dates: the plea, 1 December 2004; `presented` taken as 1 June 2004 (some day
  before the plea).
- No defect is identified, so the `ChargeDefect` is arbitrary (`.form`); from
  December 1985 `forfeited` does not depend on it.
- `mayRaiseOnAppeal` is the block's name for art. 1.14(b), which covers "appeal
  or in any other postconviction proceeding".
- The waiver claim is thin: `mayWaive` answers `true` for any right but a jury.
- Not modelled: whether a habeas waiver was knowing and voluntary claim by claim
  (the court's main work, including the involuntary plea and counsel claims).
