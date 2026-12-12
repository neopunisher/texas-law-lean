# Felts v. Harris County

- Court: Supreme Court of Texas
- Decided: 7 March 1996 (915 S.W.2d 482)
- CourtListener cluster: 2469579
- Block: `TxLaw.Rules.CN.BillOfRightsAndProperty` (art. I § 17)

## Facts (from the opinion)

Harris County built North Eldridge Parkway, a four-lane thoroughfare next to the
Feltses' lot, projecting 14,338 cars a day at opening. An expert projected the
noise at the home to rise from about 42 to about 61 decibels. The Feltses sold in
September 1990 for less than their asking price. All the properties along the
road suffer more noise; the Feltses' own evidence of difference "always turned
on the noise level that would affect others' properties". A jury found damage and
the trial court gave judgment for $15,645; the court of appeals rendered for the
county, requiring a physical invasion.

## What the court decided

Affirmed for other reasons: no physical appropriation is needed, but damage
suffered in common with the community is not compensable.

> "Therefore, the damages the Feltses would have incurred from the traffic noise
> are community damages."

Results checked:

1. The noise damage is not compensable under § 17.
2. The trial court's judgment for the owners is rejected.

## Formalization notes

- Governing date: the sale, September 1990 (1 September stands in).
- `knewDamageSubstantiallyCertain := true`: the county projected the traffic.
  With the knowledge element met, the result turns on `sharedByCommunity`.
- `sharedByCommunity := true` on the record fact that the neighbours suffer the
  same noise. Whether traffic noise is community damage was itself the question
  on appeal, so this checks only the exclusion rule the block states from this
  case, not the classification.
- Not modelled: the court of appeals' physical invasion requirement (the block
  has none, which agrees with the court), and the footnoted possibility that
  extreme noise could be compensable.

Not legal advice.
