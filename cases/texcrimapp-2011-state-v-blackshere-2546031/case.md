# State v. Blackshere

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0039-09
- Decided: 22 June 2011 (the opinion's text does not give the reporter citation
  of this case)
- CourtListener cluster: 2546031 (2944840 is the same opinion)
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 44.01(a))

## Facts (from the opinion)

Blackshere was indicted for possessing methamphetamine, which police then lost.
His motion to suppress was carried into the jury trial, which began on
6 February 2007. After six witnesses the court suppressed the evidence and
discharged the jury. A written order dated 6 February, signed and filed on
23 February 2007, granted the motion to suppress, dismissed the case "resulting
in insufficient evidence to sustain a conviction", declared a mistrial and
discharged the jury. The State appealed both the suppression and the end of the
prosecution (as a dismissal of the indictment or as a grant of a new trial). The
court of appeals reversed the suppression and remanded.

## What the court held

Reversed. The suppression came after jeopardy attached, so (a)(5) did not reach
it, and the termination was in substance an acquittal.

> "Because the trial court granted the motion to suppress after jeopardy attached in the present case, Article 44.01(a) did not authorize the State to appeal the ruling which was made thereafter."

> "Therefore, the trial court’s actions were functionally an acquittal for purposes of double jeopardy."

Results checked:

1. The State may not appeal the suppression order.
2. The State may not appeal the termination, read as a dismissal.
3. Nor read as a grant of a new trial.
4. Rejected: the suppression order was appealable (the court of appeals reached
   it).

## Formalization notes

- Governing date: the written order as signed, 23 February 2007.
- One written order did several things; each is put to the block as its own
  `Order`.
- The suppression order is given a certification (the appellee said there was
  none; the court did not decide that), so that jeopardy alone decides claim 1.
- `findsEvidenceInsufficient`: the order and the findings say the State's
  evidence was insufficient to sustain a conviction.
- A bare declaration of mistrial (`declaresMistrial`) is not claimed: the court
  did not decide whether a mistrial alone is appealable
  (`CaseLaw.mistrialAsNewTrial`).
- Not legal advice.
