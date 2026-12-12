# Rodriguez v. State

- Court: Court of Criminal Appeals of Texas, Nos. PD-0013-19, PD-0014-19, PD-0015-19; Keel, J., for the Court; Keasler, J., concurring (decided with the two companion appeals in one opinion)
- Decided: 29 April 2020
- CourtListener cluster: 4749760
- Companion clusters of the same opinion: 4749765 (Lopez), 4749758 (Senn), 4749760 (Rodriguez); each is formalized on its own appellant's facts.
- Block: `TxLaw.Rules.PE.SexualOffenses`

## Facts (from the opinion)

Rodriguez was married to the victim's mother at the time of the offenses; the
victim was his daughter, fourteen. A jury found him guilty of three counts of
first-degree sexual assault and assessed life on each. The court of appeals held
the evidence of his marriage sufficient.

## What the court held

The State need not prove that the defendant committed bigamy; that he was married
to someone other than the victim at the time is enough for the § 22.011(f)
enhancement. The court of appeals was affirmed.

> "We hold that the State does not have to prove commission of bigamy to trigger the enhancement under Section 22.011(f)."

Results checked:

1. Rodriguez's offense is sexual assault enhanced to a first-degree felony.
2. His argument for a second-degree felony, for want of actual bigamy, is rejected.

## Formalization notes

- Dates: the opinion gives none, but applies the § 22.011(f) in force before the
  2019 amendment and added in 2005. 1 January 2012 stands in.
- `actorMarriedToAnother := true`; `knewVictimMarriedToAnother := false`.
- `kin := .ancestorOrDescendant`. On the governing date kinship does not enhance (*Arteaga*), so
  the first-degree result rests on the marriage.
- `penetratedSexualOrgan := true` takes the underlying conviction; the opinion
  does not describe the acts.
- Not modelled: legal-sufficiency review and the remaining points on remand.

Not legal advice.
