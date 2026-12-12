# State v. Hanson

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0948-17
- Decided: 27 June 2018 (555 S.W.3d 578)
- CourtListener cluster: 4513328
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 44.01(d))

## Facts (from the opinion)

On 15 June 2015 the trial court signed an order granting Hanson shock
probation, with an amended judgment and conditions of probation. On 25 June
2015 it signed an "Amended Order" with a different style and added findings.
The State did not appeal the first order. It filed a notice of appeal from the
amended order on 13 July 2015, eighteen days after it was signed.

## What the court held

The Eighth Court of Appeals dismissed the appeal: only the first order was
appealable. The Court of Criminal Appeals reversed. The amended order modified
a judgment under art. 44.01(a)(2), and the notice was in time.

> "because the State filed a timely notice of appeal regarding that order, the
> court of appeals has jurisdiction to hear the appeal"

## Formalization notes

- Tested: the 20 days of art. 44.01(d), counted from the day the amended order
  was signed.
- Not tested: whether the amended order "modifies a judgment". That was the
  contested question, and the block has no function for it:
  `OrderKind.modifiesJudgment` takes the classification as given (its docstring
  names this case). Claiming `appealableOrder` with that kind would only repeat
  the input.
- The notice's signer is not stated; the default (the prosecuting attorney) is
  not used by the claim.

Not legal advice.
