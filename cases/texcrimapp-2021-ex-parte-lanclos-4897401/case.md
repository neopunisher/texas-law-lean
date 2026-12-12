# Ex parte Lanclos

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0243-21
- Decided: 30 June 2021; Yeary, J., dissenting; Slaughter, J., concurring
- CourtListener cluster: 4897401
- Block: `TxLaw.Rules.CR.ReleaseBecauseOfDelay`

## Facts (from the opinion)

Lanclos was arrested on 23 August 2020 for assault on a public servant and held
on bonds totalling $2,250,000, which he could not post. After 90 days without
indictment he sought release under art. 17.151. The habeas court reduced the
bonds to $1,500,000; the court of appeals affirmed for lack of evidence of his
means. The State argued that Executive Order GA-13 had suspended art. 17.151
and that the Sec. 2(4) exception applied.

## What the court decided

Reversed and remanded for bond in an amount he can afford:

> "He was entitled to release under Article 17.151."

GA-13 suspends only release on personal bond; Sec. 2(4) is not invoked.

Results checked:

1. The felony period is 90 days.
2. Release was owed.
3. Reducing bail is an available form of release.

## Formalization notes

- Governing date: the 91st day of detention, 22 November 2020 (the hearing date
  is not given).
- `day := 91`: "more than 90 days". A later day gives the same results.
- `readyOn := none`: no indictment had been returned, and the court applies
  *Kernahan* (the State cannot be ready without one). The block takes readiness
  as given and does not derive it from the indictment.
- Sec. 2: detained on the new assault charge, not for violating a condition of a
  previous release. That community supervision is not a "release" is a reading
  the block's Sec. 2(4) field leaves to the caller; no claim tests it.
- Affordability of the bail is not modelled; neither is the executive order. The
  block lists personal bond too; the court read GA-13 to suspend that form, so
  the claim is only that reduced bail is available.
- Not legal advice.
