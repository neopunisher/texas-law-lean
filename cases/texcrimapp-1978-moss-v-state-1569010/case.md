# Moss v. State

- Court: Court of Criminal Appeals of Texas, Panel No. 2
- Docket: 54392
- Decided: 3 May 1978; on rehearing 15 November 1978 (574 S.W.2d 542)
- CourtListener cluster: 1569010
- Block: `TxLaw.Rules.PE.RobberyAndBurglary`

## Facts (from the opinion)

Moss was found at night hiding in an unoccupied Dallas house he had entered
without the owner's consent. He said he went in to hide from police; the jury
could infer intent to commit theft. The house had been rented until two months
before; the water was off, there were no light bulbs, and apart from an old
dresser the only furniture was stored there by another person. He was convicted
of burglary of a habitation.

## What the court held

The house was not then "adapted for the overnight accommodation of persons", so
the conviction could not stand as burglary of a habitation (first degree); the
evidence supported burglary of a building (second degree). On rehearing the
court held it could not keep the sentence, reversed and remanded for trial on
burglary of a building.

> "the evidence is sufficient to sustain a conviction for burglary of a
> building, which is a second degree felony"

Results checked:

1. Burglary of a habitation is first degree.
2. Burglary of this building is second degree.
3. Rejected: first degree on this house.

## Formalization notes

- Governing date: the opinion gives no offense date. It was under the 1974 Penal
  Code and before the May 1978 decision; 1 January 1976 stands in. Any date from
  1 January 1974 to 31 August 1994 gives the same results. Under the current
  text the same facts would be a state jail felony.
- **Whether the house was a habitation is not tested.** `adaptedForOvernight :=
  false` is the court's own conclusion, taken as input. The claims test the grade
  that follows for each kind of premises.
- `intendedForUse := true`: a rental house between tenants is a structure
  intended for some use.
- Intent to commit theft is the jury's inference (the nighttime-entry
  presumption), taken as given.
- Lesser included offense, double jeopardy and remand are not modelled.
