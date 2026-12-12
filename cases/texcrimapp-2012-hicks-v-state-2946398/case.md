# Hicks v. State

- Court: Court of Criminal Appeals of Texas, No. PD-0495-11
- Decided: 27 June 2012
- CourtListener cluster: 2946398
- Blocks: `TxLaw.Rules.CR.JuryChargeAndPunishment` (art. 37.09),
  `TxLaw.Rules.PE.CulpabilityAndParties` (Penal Code §§ 6.02(d)–(e), 6.03)

## Facts (from the opinion)

Hicks was charged with intentional or knowing aggravated assault (causing bodily
injury with a deadly weapon, a firearm) after a struggle over money for a pair of
shoes ended with Angelo Jackson shot in the leg, on or about 23 August 2008.
Jackson testified that Hicks pulled the trigger. Hicks testified that Jackson
brought the gun and that it accidentally "went off" during the struggle. The
judge added a charge on reckless aggravated assault; the defense objected that
the indictment alleged no reckless mental state. The jury convicted of reckless
aggravated assault.

## What the court held

The Fourteenth Court of Appeals had held that reckless aggravated assault is not
a lesser-included offense of intentional or knowing aggravated assault. The CCA
reversed: under art. 37.09(3) it is, and the instruction was not error.

> "“reckless” is a lower level of culpability than “knowing,” and “knowing” is a lower level of culpability than “intentional.”"

Results checked:

1. Reckless aggravated assault is a lesser-included offense of the charge
   (art. 37.09(3)).
2. The court of appeals' contrary holding is rejected.
3. Reckless is below knowing and intentional; proof of the higher proves the lower.
4. Accident testimony leaves a version in which only the reckless offense is
   committed.

## Formalization notes

- Governing date: the offense, 23 August 2008.
- "Intentionally or knowingly" is entered as `.knowing`, the lowest state
  alleged. The claim is made for an `.intentional` charge as well.
- Both offenses: injury 1 (bodily injury), victim Jackson, one further element
  (uses or exhibits a deadly weapon). Only the mental state differs.
- Result 4: the opinion says the appellant's testimony "raised the lesser
  culpable mental state". The testimony was that the gun went off by accident;
  treating that as a version allowing at most recklessness
  (`mentalShown := some .reckless`) is the court's reading of the testimony, so
  claim 4 checks only that `secondStep` accepts such a version, not that the
  testimony amounts to one. Claims 1–3 are the tests.
- Not modelled: that the indictment need not allege the reckless state (the
  block treats step one as a comparison of offenses, which is the holding), and
  who requested the instruction.
- Not legal advice.
