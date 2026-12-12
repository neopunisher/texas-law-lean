# State v. Gutierrez

- Court: Court of Criminal Appeals of Texas
- Decided: 10 March 2004 (129 S.W.3d 113)
- CourtListener cluster: 1466634
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 44.01(a)(2))

## Facts (from the opinion)

On 5 October 2001 the trial court signed a judgment sentencing the appellee to
two years in a state jail for theft. On 25 June 2002 a visiting judge of the
same court signed an order on the appellee's motion for reconsideration of
punishment that reduced the sentence to 300 days in county jail and a $2,000
fine. The State appealed. The court of appeals dismissed: it understood the
State to be appealing the trial court's jurisdiction to act, not an order that
"modifies a judgment".

## What the court held

Reversed. The State may appeal the order under art. 44.01(a)(2), whatever the
legal ground of its complaint.

> "it authorizes the State to appeal the trial court’s order that modified its previous judgment regardless of the legal grounds for the appeal"

Results checked:

1. The State may appeal the order of 25 June 2002.
2. Rejected: it may not (the court of appeals).

## Formalization notes

- Governing date: the order, 25 June 2002.
- The order reduced a sentence already imposed, so it "modifies a judgment"
  (`modifiesJudgment`). The block has no field for the complaint (that the court
  had lost plenary power), which is the point of the holding: it does not
  matter.
- The notice's date and signer are not given. `appealableOrder` is used, which
  does not ask them for an (a)(2) order; 1 July 2002 stands in for the unused
  filing date.
- Not legal advice.
