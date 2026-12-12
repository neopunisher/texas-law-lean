# Puente v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 20 March 2002
- CourtListener cluster: 1662539
- Block: `TxLaw.Rules.CR.CriminalLimitations`

## Facts (from the opinion)

One district court indictment charged three offenses of 1 March 1998:
possession of cocaine (felony), possession of marihuana and possession of
inhalant paraphernalia (misdemeanors). The district court had no jurisdiction of
the misdemeanors. It severed them out on 25 May 2000.

## What the court decided

The felony conviction stands. In footnote 7 the court applied limitations to the
misdemeanors: the indictment in a court without jurisdiction did not toll, so

> "the statute of limitations ran on them on March 1, 2000"

Results checked:

1. Each misdemeanor takes the two-year period.
2. 1 March 2000 was the day limitations ran out.
3. By the severance of 25 May 2000 a prosecution was too late.

## Formalization notes

- Governing date: the offenses, 1 March 1998. The block reads today's art.
  12.02(a).
- `grade := .classB` for both misdemeanors; the opinion gives no amounts. Every
  misdemeanor grade takes the same two years here.
- No days are excluded: art. 12.05(c) counts pendency only in "a court of
  competent jurisdiction", and it was undisputed that the district court had
  none over the misdemeanors. The block does not decide competence; the caller
  does.
- The limitations point is a footnote explaining the severance, not the holding
  on review (the effect of misjoinder on the plea), which no block computes.
- "Ran on March 1, 2000" is read as: 1 March 2000 was the last day of the
  period. The block's `lastDay` gives that day.
- Not legal advice.
