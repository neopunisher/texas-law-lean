# Dallas County Flood Control District v. Benson

- Court: Supreme Court of Texas
- Decided: 23 October 1957 (rehearing overruled 20 November 1957)
- CourtListener cluster: 1528016
- Block: `TxLaw.Rules.CN.BillOfRightsAndProperty` (art. I § 17, `compensableHarm`)

## Facts (from the opinion)

The district sprayed 2,4-D to kill weeds and willows in a floodway between
levees. The spray drifted to the plaintiffs' cotton about three miles away and
damaged it. The plaintiffs gave up their negligence theory and relied on § 17.
The trial court granted summary judgment for the district; the Court of Civil
Appeals reversed and remanded for trial.

## What the court decided

The Court of Civil Appeals was reversed and the summary judgment affirmed,
following *Texas Highway Department v. Weber*:

> "The drifting of the 2,4-D to plaintiffs’ crops was the result of negligence or accident"

and so was no taking for public use.

Results checked: the harm is not compensable under § 17; the Court of Civil
Appeals' contrary view is rejected.

## Formalization notes

- Governing date: the decision, 23 October 1957 (the opinion does not date the
  spraying).
- `knewActWasCausingHarm`, `knewDamageSubstantiallyCertain`: false (negligence
  or accident; no authorization or necessity to damage the cotton).
- `forPublicUse`: set to **true** (clearing the floodway was a governmental
  function), so that the holding is not written into the facts. The result turns
  on the knowledge element.
- Not legal advice.
