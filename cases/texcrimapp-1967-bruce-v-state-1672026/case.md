# Bruce v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 25 October 1967
- CourtListener cluster: 1672026
- Block: `TxLaw.Rules.CR.PleasAndWaivers`

## Facts (from the opinion)

Bruce was indicted for felony theft. On the State's motion the offense was
reduced to misdemeanor theft. With counsel, he pleaded guilty to the court,
waived a jury, and got one year in jail. The judgment recites that he waived a
jury in person and in writing in open court. No transcript of evidence came up
with the record. On appeal he asked whether he had knowingly waived his right
to a jury.

## What the court decided

Affirmed. After the reduction the district court could follow misdemeanor
procedure; art. 1.13 did not have to be complied with, and on a misdemeanor
plea punishment may be assessed with or without evidence.

> "compliance with Art. 1.13 V.A.C.C.P. regarding the waiver of a jury was not required after the offense was reduced to a misdemeanor"

## Formalization notes

- Governing date: the plea. The opinion does not give it; 1 June 1966 stands in
  (no date changes the answer for a misdemeanor guilty plea).
- `charge := .misdemeanor` is the charge after the State's reduction, a fact of
  the record. The other `Waiver` fields keep their defaults: the judgment
  recites in person, in writing and in open court, and nothing is said either
  way about the State's consent or the minutes. So the claim tests only that
  art. 1.13 does not reach the plea (`s113Reaches`), and that no evidence was
  needed (`evidenceSatisfied` with no evidence at all), not a list of defects.
- The constitutional question (knowing and intelligent waiver) is not modelled.
