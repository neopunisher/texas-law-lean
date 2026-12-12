# City of Houston v. Renault, Inc.

- Court: Supreme Court of Texas
- Docket: B-408 (431 S.W.2d 322)
- Decided: 17 July 1968 (rehearing denied 2 October 1968)
- CourtListener cluster: 1735744
- Block: `TxLaw.Rules.CN.BillOfRightsAndProperty` (art. I § 17)

## Facts (from the opinion)

In June 1960 heavy rain flooded a leased storage lot, damaging 1,620 Renault and
Peugeot vehicles. A road the city maintained, with a culvert too small to carry
the water, impounded it. The jury refused to find the city negligent. The court
found no showing that the city knew the road and culvert were flooding the
premises or were substantially certain to.

## What the court decided

The vehicles were not damaged for public use under § 17: the invasion was
unintentional and, without negligence, a private person would not be liable.
The Court of Civil Appeals' judgment for $862,500 against the city was
reversed.

> "plaintiffs have not shown knowledge on the part of the city that flooding of
> the leased premises was resulting or was substantially certain to result"

Results checked:

1. The damage is not compensable under § 17.
2. The Court of Civil Appeals' contrary result is rejected.

## Formalization notes

- Governing date: the flood, 24-26 June 1960.
- Knowledge fields are `false` on the court's statement quoted above, which is a
  finding about what was shown, not the holding itself.
- `forPublicUse := true`: maintaining a public road. The result turns on
  knowledge alone.
- Not modelled: the common law surface water rule for unintentional invasions
  (negligence), art. 7589a.

Not legal advice.
