# Ortiz v. State; Barrett v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1061-19 and PD-1362-18
- Decided: 10 March 2021
- CourtListener cluster: 4863827 (cluster 4863828 is Judge Yeary's concurrence
  and dissent)
- Blocks: `TxLaw.Rules.CR.JuryChargeAndPunishment` (art. 37.09)

## Facts (from the opinions)

Both were charged with family-violence assault by impeding breathing or
circulation (Penal Code § 22.01(b)(2)(B), "occlusion assault") and asked for
bodily-injury assault for a non-impeding injury. Ortiz admitted putting his
hands around his former girlfriend's neck but denied squeezing or choking her;
her neck was bruised. Barrett denied choking his wife but admitted punching her
in the face. Both requests were refused; both were convicted. (The details of
the two incidents are as the Yeary opinion, cluster 4863828, states them.)

## What the court decided

Neither was entitled. Impeding is the statutorily specified injury, so assault
by another injury needs a different fact. Ortiz reversed, Barrett affirmed.

> "We hold that bodily-injury assault is not a lesser-included offense of
> occlusion assault when the disputed element is the injury"

Results checked:

1. Non-impeding bodily-injury assault is not included in occlusion assault.
2. Art. 37.09(2) does not apply either.
3. Ortiz was not entitled to the instruction (rejected: the Fourth Court of
   Appeals).
4. Barrett was not entitled to it.

## Formalization notes

- The offense dates are not stated; the date used is the date of decision.
- The requested lesser offense is assault by an injury other than impeding,
  written as a fact different from "impedes breathing". That follows the two
  statutory descriptions read literally, and it is also the point the majority
  decided over three dissenting views ("bodily injury" as one thing). The case
  therefore tests the element comparison, not the unit-of-prosecution analysis.
- The block's own worked examples are drawn from this case.
- Each account denies impeding and leaves some other injury (the bruise; the
  punches), so the second step is met and the result turns on the first.
