# Vaughn v. State

- Court: Court of Criminal Appeals of Texas
- Docket: 50463 (530 S.W.2d 558)
- Decided: 10 December 1975
- CourtListener cluster: 2376692
- Blocks: `TxLaw.Rules.PE.AssaultGrading`, `TxLaw.Rules.PE.RobberyAndBurglary`

## Facts (from the opinion)

On 30 June 1974 at 3:15 a.m. an eleven-year-old girl, asleep alone in her
bedroom in an apartment, woke to someone kissing and licking her back. The
apartment door had been kicked in. A psychologist testified that such conduct
could reasonably be expected to cause psychological damage to a girl of her
age. The indictment alleged entry of a habitation "with intent to commit injury
to a child". Vaughn was convicted of burglary; seven years.

## What the court decided

Affirmed. The indictment sufficiently alleged entry with intent to commit a
particular felony, and the evidence showed conduct calculated to cause mental
impairment to a child.

> "we hold this indictment sufficiently alleged entry with intent to commit a
> particular felony."

Two judges dissented: not every injury to a child is a felony, so the
indictment did not allege a felonious intent.

Results checked:

1. Intending mental impairment to an eleven-year-old is intending a § 22.04
   offense, a second degree felony.
2. Under the 1974 text no kind of injury to a child, with any mental state, is
   a misdemeanor (the dissent's point is rejected).
3. The entry is burglary (§ 30.02 of 1974).

## Formalization notes

- Governing date: the offense, 30 June 1974.
- `intended` is the injury the court held the intruder meant to cause:
  `seriousMental` (the statute's "serious ... mental deficiency or
  impairment"), `injuryMens := intentional`. That the conduct was "calculated
  to cause mental impairment" is the court's sufficiency holding, taken as the
  intent; what is tested is the grade and what follows from it, not that
  finding.
- The burglary's `felony` aim is not asserted: it is computed from the grade
  § 22.04 gives the intended injury (`intendedIsFelony`). An intent to assault
  alone counts for burglary only from 1999.
- Premises: an apartment is a habitation (`adaptedForOvernight`); the body went
  inside; no consent.
- The court did not discuss the burglary's grade, so none is claimed.
