# Cooper v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 23 June 1976
- CourtListener cluster: 1778517
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (art. 38.14)

## Facts (from the opinion)

A Corvette was stolen in Austin on the night of 11-12 May 1974. Its remains were
later found buried at the back of Cooper's wrecking yard, an unfenced eight-acre
tract open to anyone. Cox, who testified that he and another took the car and
that Cooper helped strip it, testified as an accomplice. Cooper denied it and
gave an alibi; defense witnesses said he had not known Cox long. He pleaded nolo
contendere to felony theft before the court and was found guilty.

## What the court held

Reversed and remanded: the trial court had to withdraw the plea once the evidence
raised a defensive issue, and the accomplice was not corroborated.

> "the corroborating evidence fails to meet the requirement that it tend to connect the appellant with the offense alleged."

Results checked:

1. Cox is an accomplice as a matter of law, and needs corroboration.
2. The other evidence does not tend to connect Cooper with the offense.
3. Rejected: the conviction may rest on Cox's testimony.

## Formalization notes

- Governing date: the offense, 11 May 1974. Art. 38.14 is unchanged since 1965.
- Cox: took the car himself (`affirmativeAct`, `sharedIntent`), not disputed.
- The other evidence is entered as `offenseOccurred` (the car was stolen and
  destroyed) and `associationOnly` (Cooper knew Cox).
- The judgment call: the buried remains are **not** entered as `fruitsOrWeapon`
  ("The stolen property or the weapon found with him"). They were on his
  premises but in a yard anyone could enter, not in his personal possession. The
  opinion says the unexplained presence of the car in the yard, alone, would be
  insufficient. If the remains were entered as `fruitsOrWeapon`, the block would
  call the accomplice corroborated, against the holding.
- Not modelled: the duty to withdraw the plea (the plea block says so), the value
  finding under § 31.08, and § 31.03(c)(2) (knowledge may rest on the
  accomplice alone).

## Analysis

See `report.md`.

Not legal advice.
