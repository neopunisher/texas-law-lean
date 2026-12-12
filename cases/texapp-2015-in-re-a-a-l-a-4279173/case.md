# In the Interest of A.A.L.A., F.K.A., and C.M.A.

- Court: Fourteenth Court of Appeals, Houston
- Docket: 14-15-00265-CV
- Decided: 15 September 2015
- CourtListener cluster: 4279173
- Block: `TxLaw.Rules.CP.CommonClaims` (§ 5, Fam. Code § 161.001)

## Facts (from the opinion)

The Department took the three children in June 2013, when both parents were in
custody. The father, J.A., had been in prison since 2009. On 9 March 2004 his
rights to an older child had been terminated under (E). Since 1997 he had at
least five felony and three misdemeanor convictions, committing crimes before
and after the children were born, the last in February 2009. He knew the mother
used drugs while the children lived with her. The decree of 2 March 2015
terminated under (D), (E) and (M) with best-interest findings.

## What the court decided

Affirmed. The unchallenged (M) finding was enough; the court also reviewed (D)
and (E), because of their later use under (M), and held both supported.

> "On March 9, 2004, appellant’s and Mother’s parental rights were terminated"

Results checked:

1. Ground (M), a prior termination on (D) or (E) grounds, is established; the
   one-year limit of (d-1) does not reach an order rendered in 2015.
2. Ground (E) is established.
3. Termination may be ordered.

## Formalization notes

- Governing date: the Department's suit, June 2013 (it took possession on 23
  June 2013). The order is the decree of 2 March 2015.
- `monthsSinceEarlierConservatorship := 111` runs from the 2004 decree to the
  2013 suit. The opinion does not say when the earlier conservatorship ended.
  The figure matters only for orders rendered from 1 September 2021, so claim 1
  tests that the block leaves this 2015 order alone.
- `acts`: eight convictions (five felonies, three misdemeanors) as eight acts of
  criminal conduct, and leaving the children with a mother he knew used drugs.
- Ground (D) is not claimed: whether the mother's drug use made the surroundings
  endangering is the finding under review, and the block takes it as an input.
- Best interest is the trial court's finding, affirmed, taken as an input.
- The late appointment of counsel is not modelled.
