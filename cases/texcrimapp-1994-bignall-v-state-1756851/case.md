# Bignall v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 473-93
- Decided: 14 September 1994; rehearing denied 16 November 1994 (887 S.W.2d 21)
- CourtListener cluster: 1756851
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment` (art. 37.09)

## Facts (from the opinion)

On 23 July 1992 Davis walked out of a Stop-N-Go with beer; Bignall and Taylor
took cigarettes. The clerk testified that Taylor pulled a gun and pointed it at
him. No gun was found on the men, in the car or at the store, and Connelly,
Taylor and Bignall testified that no one had a gun. Bignall was convicted of
aggravated robbery; a requested instruction on theft was refused. The court of
appeals affirmed, reasoning that his evidence showed he was guilty of no offense.

## What the court held

Theft is a lesser included offense of aggravated robbery, and evidence negating
the gun would let a jury rationally find him guilty only of theft, so the
instruction should have been given. The judgment of the court of appeals was
reversed and the cause remanded for a harm analysis.

> "the trial court's failure to give the proffered instruction was erroneous"

Results checked:

1. Theft is a lesser included offense of aggravated robbery.
2. Bignall was entitled to the theft instruction.
3. Rejected: no entitlement, because his own evidence denied any offense.

## Formalization notes

- Governing date: the offense, 23 July 1992.
- The offenses are entered as their elements (§§ 29.02, 29.03, 31.03).
  Aggravated robbery includes the facts of the theft, as the court says is
  undisputed. Both carry `intentional`, for the intent to deprive.
- The evidence is entered as a version that disputes the deadly weapon, which is
  what the testimony "no one had a gun" says. Whether that entitles him to the
  instruction is left to `defenseEntitled`.
- A second version also disputes the threat, following Judge Miller's concurrence
  on rehearing: without a gun the clerk had nothing to fear.
- The block compares only the two offenses it is given. On the first version,
  with the threat undisputed, robbery would also remain, and the block does not
  ask whether an offense in between is left. The majority did not ask either;
  the State raised it on rehearing.
- Harm was left to the court of appeals, so no claim is made about it
  (`refusedLesserReverses`, which follows the later *Saunders* (1995), would give
  reversal).
- Art. 37.09 and the two-step test are read as the block states them; the block
  dates neither.

## Result

All four claims hold. The checker marks them stale because art. 37.07, another
of the block's primary sections, was amended after 1992; these claims read only
art. 37.09, which is not in that list.

Not legal advice.
