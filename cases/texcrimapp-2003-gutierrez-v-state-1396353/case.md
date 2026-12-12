# Gutierrez v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: No. 358-02 (108 S.W.3d 304)
- Decided: 18 June 2003
- CourtListener cluster: 1396353
- Block: `TxLaw.Rules.CR.PleasAndWaivers`

## Facts (from the opinion)

In 1991 Gutierrez pleaded guilty to attempted sexual assault and received ten
years, probated. In January 2000 the State moved to revoke. He agreed to plead
"true" in return for the State's recommendation of three years. The trial court
revoked, did not accept the recommendation, and imposed the original ten years.
On appeal he said counsel was ineffective for not asking to withdraw the plea.

## What the court held

The court of appeals held the right to withdraw a plea after a rejected bargain
applied to revocation, and reversed. The CCA disagreed: the art. 26.13 right
belongs to a plea of guilty or nolo contendere in a felony prosecution, not to a
plea of true at a revocation hearing; the court need not admonish under art.
26.13 there, nor allow withdrawal.

> "This statute applies only when a defendant enters a plea of guilty or nolo
> contendere in a felony prosecution."

Results checked:

1. No statutory right to withdraw the plea of true after the rejected
   recommendation.
2. No art. 26.13(a)(2) duty to say whether the court would follow the agreement.

## Formalization notes

- Governing date: January 2000, the revocation hearing (day of month not given;
  15 January stands in).
- Facts given to the block: a felony, an agreement exists, the court rejected it.
  The block has no field for the kind of plea or proceeding, so "plea of true at
  a revocation hearing" cannot be said. It was not encoded as `bargain := false`:
  there was an agreement, and writing it away would put the holding into a fact.
- Ineffective assistance of counsel is not modelled.

## Analysis: both claims fail; the block is short of a scope condition

The court is right on the words. Art. 26.13(a) opens "Prior to accepting a plea
of guilty or a plea of nolo contendere", and art. 27.13 applies it to "a plea of
guilty or a plea of nolo contendere ... in a felony case". A plea of "true" to a
motion to revoke is neither.

The block gets this wrong because `mayWithdrawPlea (bargain courtRejects) d` and
`required (x : PleaContext) d` take no kind of plea or proceeding: they answer
yes on these facts. `mayWithdrawPlea` also takes no `Charge`, so it gives the
(a)(2) right to a misdemeanor defendant too, although `required` and the
docstring of `s2613Applies` (which cites this case) say art. 26.13 does not reach
misdemeanor pleas. Suggested change to the block: give `PleaContext` the plea
(guilty, nolo, true at revocation) and have `mayWithdrawPlea` take the context
and consult `s2613Applies`.

## Block review (later)

The analysis above describes the block before this review. Fixed. `PleaContext.plea` distinguishes a plea of "true", and `mayWithdrawPlea` reads the context (kind of plea and charge). Both claims hold.
