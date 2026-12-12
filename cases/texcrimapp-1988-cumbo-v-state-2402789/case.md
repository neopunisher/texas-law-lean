# Cumbo v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 69652
- Decided: 27 September 1988 (760 S.W.2d 251)
- CourtListener cluster: 2402789
- Block: `TxLaw.Rules.CR.JurySizeAndPeremptoryChallenges`

## Facts (from the opinion)

Capital murder on or about 12 September 1985 (robbery and stabbing), one
defendant, who pleaded guilty before the jury; the court imposed death. The
defendant used all fifteen peremptory challenges, asked for two more and was
refused.

## What the court held

Error on the challenges for cause was preserved: the defendant had used all the
challenges the statute gave him and had to accept objectionable jurors. The
judgment was reversed.

> "The record reflects that appellant exhausted his fifteen (15) peremptory challenges allotted him pursuant to Article 35.15(a), V.A.C.C.P."

Results checked:

1. The statute allotted the defendant fifteen peremptory challenges.

## Formalization notes

- Governing date: the offense, 12 September 1985 (the trial date is not used).
- `deathSought := true`: the death penalty was imposed.
- The number of challenges was not disputed: it is the premise of the court's
  preservation holding, and this test checks only that premise. The holding on
  the challenges for cause (art. 35.16) is not modelled.
- Alternates are mentioned only loosely; none is set (art. 35.15(d) challenges
  do not count toward the main jury).

## Analysis

The block gives fifteen. The report marks the claim stale only for the 2007
amendment of art. 33.011 (alternates), which the claim does not use. Art.
35.15(a) was amended by Acts 1991, ch. 652 (adding "in which the State seeks
the death penalty"), which the report does not list; it does not change this
result, since death was sought.
