# Hicks v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0495-11 (372 S.W.3d 649)
- Decided: 27 June 2012
- CourtListener cluster: 2946399
- Blocks: `TxLaw.Rules.CR.JuryChargeAndPunishment` (art. 37.09),
  `TxLaw.Rules.PE.AssaultGrading` (§ 22.02)

## Facts (from the opinion)

On 23 August 2008 Hicks and Angelo Jackson fought over payment for borrowed
shoes. Hicks had a pistol, and in the struggle Jackson was shot in the leg.
Hicks was charged with intentionally or knowingly causing bodily injury with a
deadly weapon. He testified that the gun "accidentally went off". The judge
also instructed on reckless aggravated assault, and the jury convicted of that.

## What the court decided

The Fourteenth Court of Appeals held reckless aggravated assault is not a
lesser included offense of intentional or knowing aggravated assault, partly
because both carry the same punishment. The CCA reversed.

> "The trial judge's inclusion of that instruction was proper under Article
> 37.09 and our prior decision in Rocha . He did not err."

Results checked:

1. Reckless aggravated assault is a lesser included offense of intentional or
   knowing aggravated assault.
2. Rejected: it is not.
3. The instruction was properly given on this evidence.
4. Both are second degree felonies (identical range), which does not matter.

## Formalization notes

- Governing date: the offense, 23 August 2008.
- The charged mental state is "intentionally or knowingly", so `.knowing` (the
  lower of the two) is compared; bodily injury is `1`; the deadly weapon is the
  one other element.
- Appellant's account: an accidental discharge in the struggle, entered as a
  version allowing at most recklessness (`mentalShown := reckless`), as the
  court read it. Claim 3 depends on that reading.
- The trial judge gave the instruction; the court does not say the State asked
  for it. Claim 3 uses `defenseEntitled`'s two steps through `lesserIncluded`
  and `secondStep` rather than a rule about who requested it.
- A gunshot wound to the leg is entered as pain and impairment (bodily injury);
  the pistol as a firearm used.
