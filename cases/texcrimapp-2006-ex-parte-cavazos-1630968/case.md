# Ex parte Cavazos

- Court: Court of Criminal Appeals of Texas
- Docket: AP-75,269
- Decided: 4 October 2006 (203 S.W.3d 333)
- CourtListener cluster: 1630968
- Block: `TxLaw.Rules.PE.RobberyAndBurglary`

## Facts (from the opinion)

On or about 27 September 1992 Cavazos removed a screen and climbed through an
open window into a home. Inside he stole money from one occupant and, in
another room, grabbed the leg of a second occupant as she slept. He was
convicted on two counts of burglary of a habitation from the one entry: count
one with intent to commit theft, count two with intent to commit sexual
assault. Both sentences were 25 years.

## What the court held

The unit of prosecution for burglary is the unlawful entry, not the
complainant, so two convictions for one entry are double jeopardy. The theft
count was kept and the sexual assault count set aside.

> "the allowable unit of prosecution in a burglary is the unlawful entry."

Results checked:

1. Each count, taken alone, is a first degree burglary on 27 September 1992
   (the court treats the two as of the same degree).
2. One conviction for one entry with two victims.
3. Rejected: two convictions, one for each complainant (the State's reading).

## Formalization notes

- Governing date: the offense, 27 September 1992.
- The intent in each count is what the indictment pleaded and the jury found;
  it was not disputed on habeas. The sexual assault aimed at is `assault` and
  `felony`. Only the theft is entered as committed.
- `burglaryConvictions` in the block is written from this very case (it cites
  *Cavazos*), so claims 2 and 3 check the block records the holding; they are
  not independent evidence that the rule is right.
- Not modelled: which of the two convictions is retained (the "most serious"
  offense, here the point on which the court overruled part of *Landers*), and
  enhancement under § 12.42.

Not legal advice.
