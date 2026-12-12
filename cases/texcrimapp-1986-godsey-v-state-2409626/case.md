# Godsey v. State

- Court: Court of Criminal Appeals of Texas, en banc (W. C. Davis, J.; Miller, J., concurring; Clinton and Teague, JJ., dissenting)
- Decided: 1 October 1986 (719 S.W.2d 578)
- CourtListener cluster: 2409626
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment` (art. 37.09 and the second step)

## Facts (from the opinion)

On 12 May 1979 appellant, ordered by police to leave his hands up, drew a pistol
from his waistband, swung it in an arc and leveled it at officers, and was shot
before firing. He testified that he had left the gun in the bedroom, never went
outside, never pointed it, and did not intend to murder anyone. Convicted of
attempted capital murder. The court of appeals reversed for refusing
instructions on aggravated assault and reckless conduct.

## What the court decided

Reversed the court of appeals. Aggravated assault is a lesser included offense
(step one), but appellant's testimony was that he committed no offense, so
nothing showed him guilty only of a lesser one (step two):

> "Aggravated assault and reckless conduct are lesser included offenses of attempted murder and attempted capital murder."

Results checked:

1. Aggravated assault is a lesser included offense of attempted capital murder.
2. No version in evidence made him guilty only of aggravated assault.
3. Rejected: the court of appeals' view that the instruction was required.

## Formalization notes

- Governing date: the offense, 12 May 1979.
- Aggravated assault has the elements the court states: intentionally, knowingly
  or recklessly commits an assault using a deadly weapon.
- The indictment is quoted with an ellipsis. The deadly weapon is assumed to be
  deducible from it; without that, clause (1) would fail on the weapon too.
- Appellant's version denies the weapon (left in the bedroom).
- Sufficiency of the evidence of specific intent to kill is not modelled.

## Analysis (claim 1 fails: suspected block error)

`lesserIncluded` returns `false` whenever the offense charged is an attempt and
the lesser one is not; art. 37.09(1), "established by proof of the same or less
than all the facts required to establish the commission of the offense
charged", has no such limit. See *Teal* (cluster 2430739). Claims 2 and 3 agree,
and claim 3 rests on claim 2, not only on the faulty first step. Art. 37.09 has
not changed since 1974.

## Update: block revised

`lesserIncluded` now tries art. 37.09(1) for a completed offense under a charged attempt, against the facts and injury the attempt averments show were done (`averred`, `injuryAverred`). The weapon is taken as averred, as before. The analysis above of a failing claim no longer applies.
