# Parker v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 24 July 1968
- CourtListener cluster: 2375174
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment`

## Facts (from the opinion)

Parker was convicted of murder of a woman whose body was found in the San
Jacinto River on 24 August 1966. He complained that the charge did not define
murder without malice or apply that law to the facts. He did not object to the
charge or request one.

## What the court decided

Affirmed. The evidence did not raise a killing in the heat of passion, and in
any case there was no objection and no requested charge.

> "no objection to the charge and no requested charge. The ground of error is overruled."

## Formalization notes

- The omitted matter is a lesser offense: `subject := .lesserIncluded`,
  `requested := false`.
- `raisedByEvidence := true` (the default) is deliberately the assumption against
  the court. The court's first ground (the evidence raised nothing) is a
  factual judgment the block does not compute, so the claims rest only on the
  second: no request and no objection.
- Trial date: not stated; arrest was 1 February 1967, so 1967 stands in.
- The checker marks claims *stale* here because of later amendments to arts.
  37.07 and 37.09 (and, for `isError`, because it takes no date). None of those
  amendments touches the preservation rule these claims rest on; art. 36.19's
  harm standard is as it was.

Not legal advice.
