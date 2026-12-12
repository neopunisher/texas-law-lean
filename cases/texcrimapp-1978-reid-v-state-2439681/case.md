# Reid v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 11 January 1978
- CourtListener cluster: 2439681
- Block: `TxLaw.Rules.PE.RobberyAndBurglary`

## Facts (from the opinion)

Reid pleaded guilty to an indictment alleging robbery under § 29.02(a)(1):
while committing theft of Lawrence Ethridge's money on or about 7 September
1976, causing him bodily injury. The only evidence was Reid's written
confession: in the course of that theft, with intent to obtain and keep the
property, he intentionally and knowingly threatened and placed Ethridge in fear
of imminent bodily injury and death. There was no proof of any injury.

## What the court held

The confession shows robbery under § 29.02(a)(2), which was not alleged, and not
robbery under (a)(1), which was. Reversed and remanded.

> "the evidence was insufficient to sustain a conviction for robbery under V.T.C.A., Penal Code, Sec. 29.02(a)(1), as alleged in the instant indictment."

Results checked:

1. Not robbery by causing bodily injury (§ 29.02(a)(1)).
2. Robbery by threat (§ 29.02(a)(2)).

## Formalization notes

- Governing date: the offense, 7 September 1976.
- `threatened`, `putInFear`, `threatMental := .intentional`: the confession's
  words. `harm := {}`: no proof of injury.
- The block keeps the two subdivisions apart, which is what the case turns on.
  Whether a conviction may rest on an unalleged subdivision is procedure and is
  not computed.
- Not legal advice.
