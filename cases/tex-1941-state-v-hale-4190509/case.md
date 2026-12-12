# State v. Hale

- Court: Supreme Court of Texas
- Decided: 22 January 1941 (146 S.W.2d 731)
- CourtListener cluster: 4190509
- Block: `TxLaw.Rules.CN.BillOfRightsAndProperty` (art. I § 17)

## Facts (from the opinion)

In July and August 1927 the State Highway Department built a temporary roadbed,
2.5 to 6 feet high with two drainage openings, across the Keechi Creek bottom
next to the Hales' farm. It obstructed flood water that had passed over the old
road, overflowing the land and leaving sand on 500 acres. Nothing had been paid
or offered. The Legislature gave the Hales consent to sue. The opinion states no
finding that the State knew the dump would cause the overflow.

## What the court decided

The State was liable under § 17 for damaging the property for public use,
without regard to negligence or intent to harm; the question was whether it
intentionally did acts, in building the highway, that proximately caused the
damage. The State may damage without paying first, but owes interest. The
award was cut to $13,500 for the 500 acres.

> "is not based upon the ground that the act of taking or damaging such
> property was done negligently or intentionally"

Results checked:

1. The damage is compensable under § 17. **Fails.**
2. The State could proceed without paying or depositing in advance.

## Formalization notes

- Governing date: completion of the temporary road, August 1927.
- `knewActWasCausingHarm` and `knewDamageSubstantiallyCertain` are `false`: the
  opinion states neither, and the court held neither mattered.
- `ownerConsented := false`: the Hales sold the county a strip in 1930, and the
  deed did not settle damage to their other land.
- Not modelled: the measure of damages, interest, the sufficiency of the
  legislative consent to sue.

## Analysis: claim 1

The block requires knowledge (`knewActWasCausingHarm` or
`knewDamageSubstantiallyCertain`), taking that test from *City of Dallas v.
Jennings* (2004). In 1941 the court applied a wider test: intentional public
work that proximately damages property. The words of § 17 state neither test.
The court applied the law of its day, and the formalization follows the facts it
stated; the block has no dated version of the judicial test, so it applies the
2004 one to a 1927 damaging. This is a limit of the block, not shown to be an
error in either the court or the current test.

Not legal advice.
