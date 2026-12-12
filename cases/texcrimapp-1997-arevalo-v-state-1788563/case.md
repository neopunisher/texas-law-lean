# Arevalo v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 0599-96
- Decided: 19 March 1997 (943 S.W.2d 887)
- CourtListener cluster: 1788563
- Blocks: `TxLaw.Rules.CR.JuryChargeAndPunishment` (art. 37.09)

## Facts (from the opinion)

Arevalo was indicted on two counts of aggravated sexual assault. The State
asked for instructions on the lesser included offense of sexual assault; he
objected that the evidence showed him guilty of the aggravated offense or of
nothing. The judge gave them. The jury convicted of sexual assault on count one
and aggravated sexual assault on count two. The court of appeals affirmed,
holding the State need not show evidence that the defendant is guilty only of
the lesser offense.

## What the court decided

The second step applies to the State too. Judgment vacated and remanded.

> "Accordingly, we hold that the second prong applies to the State as well as to
> defendants."

Results checked:

1. Sexual assault is a lesser included offense of aggravated sexual assault.
2. On a decision date of 19 March 1997, the State must meet the second step.
3. Rejected: the court of appeals' view that the State may have the instruction
   with no evidence that the defendant is guilty only of the lesser offense.

## Formalization notes

- The offense date and the trial evidence are not stated. The date used is the
  date of decision, which the rule keys on.
- The aggravating element is not named in the opinion; it is one string.
- Claim 3 tests the court of appeals' legal premise, so it uses an empty list of
  accounts (no evidence of "only the lesser"). Whether there was such evidence
  on count one was left to the court of appeals and is not claimed.
- Weak test: the block's dated rule `stateNeedsSecondStep` was written from this
  decision, so claims 2 and 3 check the block's date and wiring more than an
  independent reading.

## Staleness

Claim 1 is marked *stale* only because the block's heading also names art.
37.07, amended since 1997. Art. 37.09 has not been amended.
