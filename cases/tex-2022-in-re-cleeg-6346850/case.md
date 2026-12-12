# In re C.L.E.E.G.

- Court: Supreme Court of Texas (per curiam), No. 21-0245
- Decided: 4 February 2022
- CourtListener cluster: 6346850
- Block: `TxLaw.Rules.CP.CommonClaims` (§ 5, Family Code § 161.001)

## Facts (from the opinion)

The mother tested positive for methamphetamine when the child was born, and the
Department was appointed temporary managing conservator. When the child was six months old the father returned to
prison after pleading guilty to two counts of possession with intent to
deliver, one count of possession and one of felon in possession of a firearm,
with concurrent seven-year sentences. The Department petitioned to terminate
when the child was thirteen months old; the bench trial was at nineteen months.
The father testified from prison that he expected parole within a year or two.
He also conceded that parole had been denied before and community supervision
revoked, and he had arranged no care for the child. The trial court found
grounds (Q) and (E) and terminated. The court of appeals reversed, holding (Q)
(and (E)) not proved.

## What the court decided

Reversed; the termination order is reinstated on (Q). The trial court could
disbelieve the parole testimony, and requiring the Department to show no chance
of early release raised the burden of proof. The Court did not reach (E).

> "Because Father’s evidence was speculative and
> the record contains ample controverting evidence that Father was
> unlikely to be paroled any time soon, we reverse the court of appeals’
> judgment and reinstate the trial court’s order terminating Father’s
> rights."

Results checked:

1. Ground (Q) is established.
2. It was lettered (Q).
3. Rejected: the court of appeals' result that (Q) was not proved.

## Formalization notes

- Governing date: no dates of the petition or trial are given. The trial was by
  telephone during COVID-19 and the appeal was decided in February 2021, so
  1 January 2020 (filing) and 1 July 2020 (order) stand in.
- `monthsConfinedFromPetition` = 77: a seven-year sentence begun when the child
  was six months old, less the seven months to the petition. It is the unexpired
  sentence on its face. The block takes confinement as the factfinder's finding
  and cannot model parole, which is what the two courts disagreed about. So the
  claim tests the two-year rule counted from filing, not the parole question.
- With confinement of 18 months from filing, as the father's testimony would
  have it, the block gives no ground (checked by the `example` in `Case.lean`).
- `convictedForKnowingCrime`: the guilty pleas.
- No best-interest finding is described in the opinion, so `mayTerminate` is not
  claimed.
- Not legal advice.

## Analysis

All three hold.
