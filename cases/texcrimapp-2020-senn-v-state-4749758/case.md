# Senn v. State

- Court: Court of Criminal Appeals of Texas, No. PD-1265-18; Keel, J., for the Court; Keasler, J., concurring (decided with the two companion appeals in one opinion)
- Decided: 29 April 2020
- CourtListener cluster: 4749758
- Companion clusters of the same opinion: 4749765 (Lopez), 4749758 (Senn), 4749760 (Rodriguez); each is formalized on its own appellant's facts.
- Block: `TxLaw.Rules.PE.SexualOffenses`

## Facts (from the opinion)

Senn was married to the victim's stepmother at the time of the offense; the
victim was his daughter. A jury found the enhancement and assessed life. The
court of appeals reduced the conviction to a second-degree felony because he had
committed no bigamy.

## What the court held

The State need not prove that the defendant committed bigamy; that he was married
to someone other than the victim at the time is enough for the § 22.011(f)
enhancement. The court of appeals was reversed and the case remanded.

> "We hold that the State does not have to prove commission of bigamy to trigger the enhancement under Section 22.011(f)."

Results checked:

1. Senn's offense is sexual assault enhanced to a first-degree felony.
2. The court of appeals' second degree is rejected.

## Formalization notes

- Dates: the opinion gives none, but applies the § 22.011(f) in force before the
  2019 amendment and added in 2005. 1 January 2012 stands in.
- `actorMarriedToAnother := true`; `knewVictimMarriedToAnother := false`.
- `kin := .ancestorOrDescendant`. On the governing date kinship does not enhance (*Arteaga*), so
  the first-degree result rests on the marriage.
- `victimAge := 15` stands in: the opinion does not give her age. It does not
  bear on the enhancement.
- `penetratedSexualOrgan := true` takes the underlying conviction; the opinion
  does not describe the acts.
- Not modelled: legal-sufficiency review and the remaining points on remand.

Not legal advice.
