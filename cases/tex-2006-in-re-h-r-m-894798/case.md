# In the Interest of H.R.M.

- Court: Supreme Court of Texas (per curiam)
- Docket: 06-0270
- Decided: 1 December 2006 (209 S.W.3d 105)
- CourtListener cluster: 894798
- Also sampled as cluster 5279861 (another copy of the same opinion)
- Block: `TxLaw.Rules.CP.CommonClaims` (§ 5, Fam. Code § 161.001)

## Facts (from the opinion)

H.R.M. was born on 13 October 2000. The father, Keith, has been in prison since
January 2002 on concurrent sentences for robbery and enticing a child (seven
years on the latter, just under thirteen years left on the robbery sentence).
The parole board had twice refused him. On 6 July 2004 the mother and her new
husband petitioned to terminate Keith's rights under subsection (Q) so the
husband could adopt. No relative of Keith's offered to care for the child. A
jury found for termination.

## What the court decided

The court of appeals held the evidence factually insufficient that Keith would
still be confined two years from the petition. The Supreme Court reversed and
remanded: the jury could discount his hope of parole, and leaving the child
with the other parent did not by itself provide care.

> "merely leaving a child with a non-incarcerated parent does not constitute the ability to provide care"

Results checked:

1. Ground (Q), then lettered Q, is established on these facts.
2. Termination may be ordered; the court of appeals' contrary result is
   rejected.

## Formalization notes

- Governing date: the petition, 6 July 2004. The day of the order is not
  stated; 1 July 2005 stands in and nothing turns on it.
- `convictedForKnowingCrime`: the convictions for robbery and enticing a child.
- `monthsConfinedFromPetition := 150`, from "just under thirteen years left to
  serve" on the robbery sentence. That is the sentence, not a certainty: parole
  could shorten it, which is why the court left the question to the jury. The
  block takes the months as found and compares them with 24.
- The block folds "inability to care" into the same months field, so the holding
  that leaving the child with her mother is not care is not tested.
- Best interest is the jury's verdict, taken as an input; the opinion does not
  review it. A private suit, so `departmentSuit := false`.
- Factual sufficiency and ineffective assistance are not modelled.
