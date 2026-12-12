# Jackson v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 9 June 1982
- CourtListener cluster: 1509985
- Block: `TxLaw.Rules.PE.RobberyAndBurglary`

## Facts (from the opinion)

The indictment alleged that appellant entered a habitation owned by the
complainant, without her effective consent, with intent to commit theft. The
jury charge matched it but did not require that the premises were "not then open
to the public". Appellant was convicted of burglary of a habitation; punishment,
enhanced by a prior conviction, was 20 years. Sufficiency was not challenged.

## What the court decided

Affirmed. The charge had all the elements:

> "This Court has held that “not then open to the public” is not a necessary element of the offense of burglary of a habitation."

Results checked:

1. Entry of a habitation without consent with intent to commit theft is burglary.
2. It is still burglary if the habitation had been open to the public: the
   element does not apply to a habitation.

## Formalization notes

- Governing date: the offense date is not stated; it is before the 1982
  decision, and every day from 1 January 1974 to 31 August 1994 reads the same
  version (`v1974`). 1 June 1981 stands in.
- `premises`: a habitation, as charged and found (`adaptedForOvernight := true`).
- `bodyInside := true`: he entered; the opinion gives no manner of entry.
- The second claim sets `openToPublic := true`, which no one found here. It
  tests the holding as a rule: for a habitation the finding cannot matter.
